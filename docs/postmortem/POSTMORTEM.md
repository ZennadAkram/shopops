# ShopOps — Project Postmortem

## 1. Project Overview

ShopOps is a cloud-native retail application deployed on
Amazon EKS, with monitoring, automated incident reporting,
and Kubernetes workload autoscaling.

## 2. Architecture

- AWS infrastructure and EKS
- Kubernetes retail application
- Prometheus metrics collection
- Grafana monitoring dashboards
- CloudWatch EC2 CPU alarms
- SNS notifications
- Python Lambda incident processor
- DynamoDB incident records
- S3 JSON incident reports
- Kubernetes Metrics Server
- Horizontal Pod Autoscaler

## 3. Step 5 — Monitoring

Implemented:
- Prometheus deployment
- Grafana dashboards
- Persistent storage
- Kubernetes monitoring
- CrashLoopBackOff alert rule

Verification:
- Monitoring namespace created
- Prometheus and Grafana storage configured
- Monitoring rule loaded

## 4. Step 6 — Incident Management

Implemented:
- Two EC2 CPU alarms
- SNS incident notification topic
- ShopOpsIncidentHandler Lambda
- DynamoDB incident table
- S3 incident report storage

Incident processing flow:

CloudWatch → SNS → Lambda → DynamoDB + S3

Verification:
- Lambda reached Active state
- SNS subscription confirmed
- Test incident recorded in DynamoDB
- JSON incident report stored in S3
- Lambda execution logs verified

## 5. Step 7 — Autoscaling and Resilience

Implemented:
- Kubernetes Metrics Server
- UI Horizontal Pod Autoscaler
- CPU target: 50%
- Minimum replicas: 2
- Maximum replicas: 5
- Rolling update test
- Deployment rollback test

Verification:
- Metrics API became available
- Two UI replicas became Ready
- 20/20 HTTP load-test requests succeeded
- Rolling update completed successfully
- Rollback completed successfully
- Final deployment: 2/2 Ready
- Final HPA CPU reading: 1% / 50%

## 6. Problems Encountered and Resolutions

### Metrics API unavailable
Metrics Server was initially missing.

Resolution:
Installed Metrics Server and verified node and pod metrics.

### HPA reported unknown CPU metrics
The HPA initially could not retrieve CPU utilization.

Resolution:
Waited for Metrics Server and metrics collection.
The HPA subsequently reported valid CPU metrics.

### HPA did not scale beyond two replicas
The workload CPU utilization remained low.

Observation:
The HPA correctly maintained its minimum of two replicas.
The HTTP test demonstrated application availability,
not necessarily CPU-triggered scale-out.

### Deployment rollout and rollback
A temporary environment variable triggered a new rollout.

Resolution:
Verified successful rollout, performed rollback,
and confirmed two healthy replicas.

## 7. Final Project Status

The monitoring, incident-processing, and autoscaling
components were implemented and individually verified.

The UI deployment finished with two healthy replicas.

The test incident was successfully persisted in
DynamoDB and reported to S3.

## 8. Evidence

Detailed operational evidence is retained separately in a private CloudShell archive. Sensitive logs, account metadata, and credentials are intentionally excluded from this repository.

## 9. Future Improvements

- Test CPU-triggered HPA scale-out under controlled load.
- Verify CloudWatch alarm transitions and SNS delivery.
- Add richer incident metadata and dashboards.
- Document recovery objectives and operational procedures.
- Review monitoring persistence and alert delivery.

