# SPEC-001 — CDCStreamParallel Architecture

**Status:** Approved design baseline; implementation and validation pending.

**Scope:** V1 architecture, not a description of currently implemented behavior.

CDCStreamParallel is an embedded Java CDC library for distributed, at-least-once consumption without a mandatory message broker. Amazon RDS for PostgreSQL is the primary production database; self-managed PostgreSQL remains supported. Kubernetes is the primary deployment environment, but the library requires neither Kubernetes APIs nor RBAC.

## Components

- `cdc-core`: infrastructure-independent contracts and event types.
- `cdc-runtime`: orchestration, coordination, key-aware scheduling, and lifecycle.
- `cdc-source-postgres`: embedded Debezium and PostgreSQL logical replication.
- `cdc-transport-postgres`: durable queue, offsets, and PostgreSQL coordination.
- `cdc-spring-boot-starter`: Spring Boot integration and listener configuration.
- `cdc-integration-tests` and `cdc-benchmarks`: correctness/failure testing and performance measurement.

Dependencies flow from runtime and implementations to core; the starter integrates them. Public APIs must not expose Debezium or Kafka Connect types. POC 0 creates structural build modules only; no CDC functionality is implemented.

## Capture and consumption

One fenced capture leader per replication slot reads PostgreSQL changes through embedded Debezium. It normalizes events, resolves a deterministic typed and length-prefixed composite ordering key, and assigns a stable logical partition. The transport durably persists events before source offsets advance. Replay-stable event identifiers prevent duplicate queue insertion within a defined replay window; retain deduplication evidence until a safe cleanup watermark is established.

Workers discover membership and coordinate partition ownership through PostgreSQL leases and fencing epochs. Only the earliest unfinished event for a stream and key may be claimed. A short transaction validates ownership and claims the event; the application listener runs outside that transaction. At most one event per ordering key remains unacknowledged, while independent keys run concurrently. Failed keys remain blocked until explicit resumption without blocking independent keys. Stale ownership writes and acknowledgements must be rejected.

Delivery is at least once, not exactly once. Applications own idempotency, business retries, processing and downstream delivery. Missing or mutable ordering keys must not be silently accepted; DELETE replica identity and unsupported operations including `TRUNCATE` require explicit validation.

## RDS and operations

PostgreSQL 16 is the minimum, 17+ the recommended production baseline, and 18 a compatibility-test target. Standard RDS Single-AZ and Multi-AZ are V1 targets; Aurora is future scope. DBA-managed provisioning, least-privilege runtime access, verified TLS, endpoint reconnection, bounded database connections, and monitoring of queue depth, retained WAL and storage are required. No native superuser, database server OS/filesystem access, or custom server extension is required.

On missing or invalid replication slots, stop capture, preserve events and offsets, report critical health, and require explicit recovery or resnapshot. Never silently create a replacement slot at the latest WAL position. Actual slot continuity depends on version and topology and requires RDS testing. Capture backpressure must bound resource use while accounting for continued WAL generation.

Application teams manage Kubernetes deployments, scaling and resource allocation; infrastructure teams manage RDS provisioning. The library must support instance joins, departures, rolling deployments, graceful shutdown, and recovery without owning those systems.

## Testing and release gates

Use real PostgreSQL in Testcontainers for replication and WAL tests, AWS Emulator only for supported AWS API emulation, and actual RDS for compatibility, failover and performance validation. Kubernetes lifecycle compatibility also requires testing in Kubernetes. LocalStack is excluded. No emulator result proves actual RDS behavior.

The proposed 20,000 events/sec sustained, 50,000 peak, one million events in 60 seconds, P99 below 500 ms, and 10-million-event backlog targets are not measured results. Before release, validate ordering, recovery, replay, stale fencing, snapshot interruption, skewed keys, storage exhaustion, and failure handling as well as throughput on realistic infrastructure.

## Outstanding design risks

Replay-stable snapshot/WAL identities, safe deduplication cleanup, fenced source offsets, missing and mutable key handling, source failover and slot continuity, database throughput, and full dependency compatibility remain unvalidated. See [project context](../../PROJECT_CONTEXT.md) for additional operational details and the supplied design amendments. The [constitution](../../.specify/memory/constitution.md) is authoritative if documents conflict.
