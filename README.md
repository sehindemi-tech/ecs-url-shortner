# ecs-url-shortener

URL shortener with click tracking, running on ECS Fargate. All the infrastructure is in Terraform.

There are three services. `api` (Python/FastAPI) creates short links and handles redirects. `worker` (Go) reads click events off SQS and writes them to Postgres. `dashboard` (Go) is a read-only API over the click data.

## Contents

- [Architecture](#architecture)
- [Services](#services)
- [Repository layout](#repository-layout)
- [Prerequisites](#prerequisites)
- [Running locally](#running-locally)
- [Configuration](#configuration)
- [Security](#security)
- [Observability](#observability)
- [Design decisions](#design-decisions)
- [Known limitations](#known-limitations)
- [Troubleshooting](#troubleshooting)
- [Teardown](#teardown)

## Architecture

```mermaid
flowchart LR
    client([Client]) --> waf[WAF]
    waf --> alb[Application Load Balancer]

    subgraph private[Private subnets]
        api[api]
        dashboard[dashboard]
        worker[worker]
        rds[(RDS PostgreSQL)]
        redis[(ElastiCache Redis)]
    end

    alb --> api
    alb --> dashboard
    api --> redis
    api --> rds
    api -- click event --> sqs[[SQS queue]]
    sqs --> worker
    sqs -. repeated failures .-> dlq[[Dead-letter queue]]
    worker --> rds
    dashboard --> rds
```


1. `POST /shorten` stores the URL in PostgreSQL and returns a short code.
2. `GET /{short_id}` looks up the code, increments its click counter, publishes a click event to SQS and redirects the client.
3. The worker polls SQS, records each click and updates the hourly totals.
4. The dashboard reads PostgreSQL. It never writes, and it has no access to the queue.

The analytics path is asynchronous. If the worker is down, links still resolve and events wait in the queue.

## Services

| Service | Language | Port | Load balanced | Purpose |
| --- | --- | --- | --- | --- |
| `api` | Python, FastAPI | 8080 | Yes | Creates and resolves short links |
| `dashboard` | Go | 8081 | Yes | Read-only analytics API |
| `worker` | Go | 8090, health only | No | Consumes click events from SQS |

### Endpoints

| Service | Method and path | Description |
| --- | --- | --- |
| `api` | `POST /shorten` | Body `{"url": "..."}`. Returns `short`, `url` and `short_url` |
| `api` | `GET /{short_id}` | Redirects to the original URL, or 404 |
| `api` | `GET /stats/{short_id}` | Click count for one link |
| `dashboard` | `GET /summary` | Total URLs, total clicks, clicks today |
| `dashboard` | `GET /top` | Ten most clicked links |
| `dashboard` | `GET /recent` | Last 50 click events |
| `dashboard` | `GET /url/{code}` | One link, with an hourly breakdown for the last 24 hours |
| all | `GET /healthz` | Health check |

### Environment variables

| Variable | Used by | Description |
| --- | --- | --- |
| `DATABASE_URL` | all | PostgreSQL connection string |
| `SQS_QUEUE_URL` | `api`, `worker` | Click event queue. If unset, `api` logs events and does not publish them |
| `REDIS_URL` | `api` | Redis connection string |
| `BASE_URL` | `api` | Prefix for `short_url`. If unset, only the code is returned |
| `PORT` | `api`, `dashboard` | Listening port |
| `HEALTH_PORT` | `worker` | Health check port, default `8090` |

## Repository layout

```
.
├── app/                    api service
├── services/
│   ├── dashboard/
│   └── worker/
├── docker-compose.yml
└── infra/terraform/
    ├── env/
    │   └── dev/            root module, run Terraform from here
    └── modules/
        ├── alb/            load balancer, listeners, target groups, log bucket
        ├── dns/            Route 53 records and ACM certificates
        ├── ecs/            cluster, services, task definitions, IAM roles
        ├── elasticache/    Redis
        ├── monitoring/     CloudWatch alarms
        ├── networking/     VPC, subnets, routing
        ├── rds/            PostgreSQL
        ├── security/       security groups
        ├── sqs/            click event queue and dead-letter queue
        └── waf/            web ACL, ALB association, WAF logging
```

## Prerequisites

- Terraform 1.15.2. The version is pinned exactly, so other versions are rejected.
- AWS CLI v2, with credentials for the target account
- Docker with Compose
- `jq`
- A Route 53 hosted zone for the domain
- An ECR repository for each service

With tfenv:

```bash
tfenv install 1.15.2
tfenv use 1.15.2
```

## Running locally

```bash
docker compose up --build
```

The API listens on `localhost:8080` and the dashboard on `localhost:8081`.

```bash
curl -s -X POST localhost:8080/shorten \
  -H 'Content-Type: application/json' \
  -d '{"url": "https://example.com"}'

curl -i localhost:8080/<short>
curl -s localhost:8080/stats/<short>
curl -s localhost:8081/summary
```

Click processing needs a queue. The worker expects LocalStack at `http://localstack:4566` with a queue named `click-events`, and `SQS_QUEUE_URL` must also be set on `api`. Without them, links still work but hourly analytics stay empty.

## Configuration

Environment values live in `infra/terraform/env/dev/terraform.tfvars`.

| Variable | Description |
| --- | --- |
| `project_settings` | Project name and AWS region, used for naming and log prefixes |
| `services` | Map of services, keyed by name |
| `colors` | Target group colours, default `["blue", "green"]` |
| `alb_settings` | Toggles for access, connection and health check logs |
| `s3_access_logs_setting` | Encryption, lifecycle and deletion behaviour of the ALB log bucket |

```hcl
s3_access_logs_setting = {
  s3_bucket      = { force_destroy = false }
  sse_encryption = { sse_algorithm = "AES256" }
  lifecycle = {
    id                                     = "expire-access-logs"
    transition_default_minimum_object_size = "all_storage_classes_128K"
    status                                 = "Enabled"
    expiration_days                        = 7
    abort_incomplete_multipart_upload_days = 7
  }
}
```

Keep secrets out of `terraform.tfvars`.

### Deployment strategy

| Service | Strategy | Failure handling |
| --- | --- | --- |
| `api`, `dashboard` | ECS native linear, 10% of traffic per step, 1 minute between steps, 5 minute final bake | CloudWatch alarms trigger a rollback |
| `worker` | Rolling update, 100% minimum healthy, 200% maximum | Deployment circuit breaker with rollback |

Each load balanced service has a blue and a green target group. ECS starts the new revision in the idle group and moves traffic across in steps. The old revision keeps running until the final bake ends, so a rollback does not wait for tasks to start. Traffic shifting and baking take about 14 minutes, plus task startup.

Both versions serve traffic during a release, so database changes must be backward compatible. Add columns before the code that uses them, and remove them in a later release.

### Manual rollback

Rerun the `update-service` command with the previous task definition ARN:

```bash
aws ecs list-task-definitions --family-prefix <family> --sort DESC --max-items 5
```

## Security

- **Network:** only the load balancer is public. Tasks, PostgreSQL and Redis run in private subnets without public IPs.
- **TLS:** terminates at the load balancer with an ACM certificate. Traffic from the load balancer to the tasks is HTTP inside the VPC.
- **WAF:** a regional web ACL is associated with the load balancer.
- **IAM:** each service has its own roles. `api` can send to the queue, `worker` can receive and delete, and `dashboard` has no queue access.
- **Log delivery:** the bucket policy allows only the ELB log delivery service, limited by `aws:SourceArn` to load balancers in this account and region.

## Observability

| Signal | Location |
| --- | --- |
| Application logs | CloudWatch Logs, one log group per service |
| WAF logs | CloudWatch Logs, in a group prefixed `aws-waf-logs-` |
| ALB access logs | S3, `<project_name>-access-logs/` |
| ALB connection logs | S3, `<project_name>-connection-logs/` |
| ALB health check logs | S3, `<project_name>-health-check-logs/` |
| Deployment alarms | CloudWatch alarms, `monitoring` module |

When analytics look stale, check the age of the oldest message in the queue and the depth of the dead-letter queue first.

## Design decisions

**PostgreSQL instead of DynamoDB.** The dashboard needs rankings, totals and hourly ranges. These are simple SQL queries, but in DynamoDB they would need extra indexes or precomputed aggregates.

**SQS between the API and analytics.** Redirects do not wait for analytics writes, and a worker outage delays reporting without affecting users.

**ECS native deployments instead of CodeDeploy.** ECS handles traffic shifting, baking and alarm rollback itself, which leaves fewer resources and roles to maintain.

**Rolling updates for the worker.** It receives no load balancer traffic, so there is nothing to shift.

## Known limitations

- **The API and dashboard have no authentication.** Anyone who can reach the API can create links, including to malicious sites. The dashboard's `/recent` endpoint exposes visitor IP addresses, which are personal data under UK GDPR. Restrict access before real use.
- **Short codes can collide.** A code is the first 8 hex characters of the URL's SHA-256 hash. A collision silently replaces the existing link.
- **There are two click counters.** The API increments `urls.clicks` on each redirect, and the worker builds `click_stats_hourly` from the queue. The totals differ while the worker is behind.
- **Clicks can be counted twice.** Standard SQS queues deliver at least once, so a redelivered message is counted again unless the worker deduplicates it.

## Troubleshooting

| Symptom | Likely cause |
| --- | --- |
| `Resource ... must be in ARN format or "*"` | An ECR repository URL was used in an IAM policy. Use the repository ARN |
| `CapacityUnitsLimitExceeded` | `minimum_load_balancer_capacity` is set, but the account quota for reserved capacity is 0 |
| `"name_prefix" cannot be longer than 6 characters` | Use `name`, which allows 32 characters |
| ALB logging fails with access denied | The bucket policy path does not match `<prefix>/AWSLogs/<account-id>/*`, or the bucket does not use SSE-S3 |
| ACM validation never completes | The certificate domain is not inside the hosted zone. Check the spelling of both |
| Tasks start, then stop repeatedly | `/healthz` is failing, or the health check grace period is shorter than the startup time |
| `CannotPullContainerError` | The image tag is missing, the execution role lacks access, or the subnet has no route to ECR and S3 |

## Teardown

1. Back up any data you need from PostgreSQL.
2. Set the three ALB log toggles in `alb_settings` to `false` and apply.
3. Empty the log bucket. `force_destroy` is `false`, so Terraform will not delete a bucket that has objects in it.
4. Destroy the environment:

```bash
cd infra/terraform/env/dev
terraform destroy
```
