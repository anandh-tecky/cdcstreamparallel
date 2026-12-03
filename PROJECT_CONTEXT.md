# CDCStreamParallel — Project Context

## Purpose

CDCStreamParallel is an embeddable Java framework for capturing PostgreSQL changes and distributing their processing across application replicas without requiring a separate message broker. It buffers events durably in PostgreSQL, coordinates capture leadership and worker ownership, and processes events in parallel while preserving order for each configured business key.

This document summarizes the supplied architecture specification as implementation context. It describes a design baseline, not a claim that the project, APIs, performance targets, or dependency matrix have already been implemented or validated.

## Project identity and status

- **Repository name:** `cdc-stream-parallel`
- **GitHub repository:** https://github.com/anandh-tecky/cdcstreamparallel
- **Java package namespace:** `io.cdcstreamparallel`
- **License target:** Apache 2.0
- **Runtime target:** Java 25
- **Status:** Approved design baseline; implementation and validation pending
- **Current milestone:** POC 0 — project foundation and constitution; CDC functionality is explicitly out of scope
- **Initial source and transport:** PostgreSQL
- **Primary production platform:** Amazon RDS for PostgreSQL
- **Primary runtime environment:** Kubernetes (compatible, not required)
- **Primary integration:** Embedded Debezium with Spring Boot auto-configuration

The specification refers to Spring Boot 4.2.0 as a candidate and calls out full dependency compatibility as unverified. Confirm release status and compile/test compatibility before pinning it.

GitHub Spec Kit is initialized for GitHub Copilot in this workspace. Its generated workflows, PowerShell scripts, and Copilot skills are under `.specify/` and `.github/skills/`. Constitution version 1.0.0 is recorded in `.specify/memory/constitution.md`. The user approved the POC 0 specification, plan, and tasks in `specs/001-project-foundation/` for implementation on 2026-12-03. The architecture baseline is recorded in `docs/architecture/SPEC-001-CDCStreamParallel.md`; milestone completion requires separate human approval.

## Goals

- Capture PostgreSQL changes from a logical replication slot through embedded Debezium.
- Persist captured events and coordination state in PostgreSQL.
- Elect one active capture leader and distribute stream partitions among workers.
- Process independent business keys concurrently while serializing each key's events.
- Provide single-event and batch listener APIs with automatic or manual acknowledgements.
- Offer at-least-once delivery, replay-safe deduplication, bounded memory, backpressure, observability, graceful shutdown, and recovery.
- Keep application business processing and downstream delivery under the application's control.
- Define source and transport extension points for future adapters.
- Make Amazon RDS for PostgreSQL compatibility a mandatory V1 release gate, while retaining self-managed PostgreSQL support.
- Require least-privilege runtime credentials, verified TLS, endpoint reconnection after failover, replication-slot validation, WAL-retention monitoring, and configurable connection budgets.
- Discover participating instances through PostgreSQL-backed coordination, adapt to membership changes, and recover work after unexpected termination or rolling deployments.
- Remain stateless at the application-instance level and run consistently on Kubernetes, Docker, EC2, and standalone JVMs without Kubernetes APIs or RBAC.
- Expose metrics and health indicators for external monitoring.

## Non-goals for V1

V1 does not provide exactly-once external side effects, global event ordering, built-in downstream delivery, business retry policies, dead-letter queues, event coalescing, parallel capture from one replication slot, or mandatory Kafka/Redis/ZooKeeper/MSK/SQS/Kinesis infrastructure. The framework does not manage Kubernetes: operators, Helm charts, autoscaling controllers, deployment manifests, Pod Disruption Budgets, Kubernetes service discovery, resource allocation, and infrastructure provisioning are out of scope. The application must not require database superuser access, database server filesystem or operating-system access, custom server extensions, or PostgreSQL source modifications.

MySQL/MongoDB sources, Kafka transport, independent consumer groups, dynamic partition counts, mutable ordering keys, multiple in-flight events per key, a dashboard, reactive APIs, and filtering/transformation extensions are future possibilities, not V1 commitments.

## POC 0 — Project foundation and constitution

POC 0 establishes engineering rules, Spec-Driven Development/TDD workflow, repository structure, and automated quality gates. It must not implement CDC behavior. The intended workflow is Constitution → Specify → Clarify → Plan → Tasks → Analyze → RED → GREEN → REFACTOR → Review and human approval. Copilot must not proceed to the next milestone until the current milestone's acceptance criteria pass and a human approves progression.

The Spec Kit Copilot integration has been scaffolded and its constitution has been replaced with the project-provided version 1.0.0. The approved POC 0 build foundation is in progress. Windows Java 25 wrapper verification and the JDK 17 rejection check passed; GitHub Actions and a clean Git checkout remain unverified. A local Git repository has been initialized but no commit or push is authorized yet. Inspect all generated files before committing, and obtain human approval before milestone completion or progression.

## Architecture at a glance

The intended modules are:

- **`cdc-core`:** shared event types, contracts, and source/transport SPIs.
- **`cdc-runtime`:** leader/worker coordination, partition assignment, scheduling, and lifecycle.
- **`cdc-source-postgres`:** embedded Debezium PostgreSQL capture and offset integration.
- **`cdc-transport-postgres`:** durable queue, coordination persistence, and PostgreSQL migrations.
- **`cdc-spring-boot-starter`:** configuration binding, auto-configuration, and listener registration.
- **`cdc-integration-tests` / `cdc-benchmarks`:** failure/correctness validation and performance measurement.
- **Examples and documentation:** consumer examples, framework configuration, and operational guidance; application deployment assets are owned by application/infrastructure teams.

An application replica may participate as capture leader, consumption worker, or both. Instances discover each other through PostgreSQL-backed worker registration and heartbeats; no Kubernetes API or service discovery integration is required. The source database supplies WAL changes; PostgreSQL transport storage durably buffers events and coordinates leadership, worker heartbeats, stream configuration, partition ownership, offsets, and acknowledgements. Instances keep no authoritative local coordination state.

## Core event flow

1. Debezium reads source changes and presents events to the capture layer.
2. The capture layer normalizes events, resolves a canonical business ordering key, and maps the key to a stable logical partition.
3. The transport validates capture leadership and durably inserts events, deduplicating replay attempts.
4. Only after durable queue persistence may source offsets advance.
5. Workers claim eligible events from their owned partitions in short transactions, then invoke application listeners outside the transaction.
6. Successful acknowledgements complete events. A failed event blocks its ordering key until explicitly resumed; other keys remain eligible.

At-least-once delivery means listener code can execute more than once, including after a worker crash or stale execution. Applications must make external side effects replay-safe.

## Correctness invariants

- **Durability before source progress:** never advance a source offset beyond changes durably persisted to the event queue.
- **Replay safety:** event identity must remain deterministic across supported replays; duplicate queue inserts must not create duplicate logical events.
- **Per-key order:** an event is claimable only when it is the earliest unfinished event for its ordering key in that stream.
- **Fenced ownership:** leader and partition ownership must be validated and protected by epochs/leases; stale workers and acknowledgements must not affect current ownership.
- **Short claims, external work outside transactions:** claim and transition to in-flight atomically; do not hold queue/ownership locks while application code runs.
- **Stable routing:** canonical key encoding, hash algorithm, and partition count must stay compatible while queued work exists.
- **Bounded operation:** queue backlog thresholds pause/resume capture with hysteresis; retained source WAL and database storage must also be monitored.

## Data model concepts

The proposed PostgreSQL schema uses a `cdc` schema and includes:

- `source_state`: source leadership, lease, epoch, status, and error state.
- `worker_registry`: worker identity and heartbeat.
- `stream_state`: source/group association, partition count, and configuration hash.
- `partition_state`: owner, lease, and epoch per stream partition.
- `source_offset`: complete Debezium offset key/value representation.
- `event_queue`: event identity, source/stream/partition, ordering key, source metadata, payload, status, claim fencing data, acknowledgement, and errors.

Proposed queue states are `PENDING`, `IN_FLIGHT`, `BLOCKED`, and `ACKED`. The schema and indexes are an initial design, not a validated migration. Queue retention must not remove deduplication evidence before a safe replay watermark is established.

## Ordering and partitioning

An ordering key may combine typed columns from multiple tables, for example `country_code + store_id + sku`. Events from different tables with the same canonical key share one serial lane; independent lanes can run concurrently.

Composite key serialization must be deterministic and unambiguous (typed, length-prefixed components). Partition assignment is conceptually `floorMod(stableHash(canonicalKey), partitionCount)`. Changes to key resolution, encoding, hash, or partition count require a migration/rebalance strategy because they can split or reroute outstanding ordered work.

The V1 design treats mutable ordering keys as unsupported. Missing key columns, replica identity requirements, and `TRUNCATE` handling need explicit validation/behavior before production use.

## Developer-facing API and configuration intent

The target Spring experience includes one listener registration per stream, using a single-event listener or a batch listener. Batch listeners can acknowledge or fail events individually. The intended configuration covers:

- PostgreSQL source connection, replication slot/publication, and snapshot mode.
- PostgreSQL transport connection, schema, and migration behavior.
- Stream tables, ordering columns, and partition count.
- Capture and consumer batch sizes, concurrency, and polling.
- Heartbeat, lease, rebalance, and shutdown timeouts.
- Backpressure watermarks and metrics.

The supplied example uses environment-variable placeholders for credentials. Do not commit credentials; document secret injection through the deployment environment.

## Observability and operations

Planned metrics cover capture/acknowledgement counts, queue depth and age, end-to-end latency, in-flight work, blocked keys, worker/partition distribution, capture leadership, retained WAL, rebalances, and duplicate capture attempts. Do not use individual business keys as metric labels due to cardinality risk.

Operational guidance must cover source WAL retention and disk usage, transport storage exhaustion, queue cleanup, lease timing, snapshot/recovery behavior, and graceful shutdown. Pausing capture does not stop WAL generation, so source disk usage remains a critical signal.

## Runtime portability and responsibility boundaries

CDCStreamParallel is an embedded Java library. It owns CDC capture, distributed consumption, PostgreSQL-backed leader election and partition rebalancing, graceful JVM shutdown, crash recovery of unacknowledged events, metrics, and health indicators.

Kubernetes is the primary production runtime, but it is not a framework dependency. Instance discovery and membership changes flow through PostgreSQL. The framework must tolerate instances joining/leaving, abrupt pod termination, rolling application deployments, and later recovery of unacknowledged work, while preserving the same behavior on Kubernetes, Docker, EC2, and standalone JVMs. It must not call the Kubernetes API or require Kubernetes RBAC.

Application teams own Kubernetes deployment, pod autoscaling, Helm charts, manifests, resource allocation, and delivery/retry behavior. Infrastructure teams own RDS provisioning. The framework exposes the lifecycle and health signals needed by these external systems but does not manage them.

## AWS RDS compatibility and deployment

Amazon RDS for PostgreSQL is the primary production platform, not an optional deployment target. The design is expected to use RDS-supported PostgreSQL features: logical replication through `pgoutput`, replication slots and publications, JSONB, partial indexes, `FOR UPDATE SKIP LOCKED`, database-backed leases, and JDBC offset storage. These capabilities and embedded Debezium operation must be verified against actual RDS versions and configurations; compatibility is not yet demonstrated.

The recommended production topology uses separate source and transport RDS instances. No additional AWS messaging or coordination service is required. Self-managed PostgreSQL remains supported. Aurora PostgreSQL is a future compatibility target and is not included in the proposed V1 scope.

RDS-specific implementation and operations requirements:

- Provision a custom source DB parameter group with `rds.logical_replication=1`; account for the required RDS reboot during infrastructure provisioning, never application startup. `wal_level=logical` is managed through RDS configuration.
- Size `max_replication_slots`, `max_wal_senders`, `max_connections`, and `max_slot_wal_keep_size` for deployment demand and storage safety.
- Separate DBA provisioning from application runtime permissions. A DBA or table owner provisions the replication role, grants the RDS-supported replication role and minimum database/schema/table privileges, and creates the publication and logical replication slot as required. The application runtime must not require `rds_superuser`.
- Ensure ordering-key values are available in DELETE events; validate primary-key coverage or configure appropriate replica identity.
- Require TLS with certificate verification, and support reconnecting through the RDS endpoint after failover.
- Validate the configured replication slot at startup and monitor WAL retention and slot health.

If a slot is lost or invalid, stop capture, preserve durable events and stored offsets, and report critical health. Require an explicit recovery or resnapshot procedure. Never silently create a replacement slot and resume at the latest WAL position, which could conceal data loss.

RDS monitoring documentation should include CloudWatch alarms for `FreeStorageSpace`, `TransactionLogsDiskUsage`, `OldestReplicationSlotLag`, `CPUUtilization`, `DatabaseConnections`, `WriteIOPS`, `WriteLatency`, `FreeableMemory`, and `DiskQueueDepth`. At 20,000 events/sec and 1 KB per event, raw payload alone is approximately 72 GB/hour before indexes, WAL, and database overhead. Validate storage and throughput on representative RDS instances, not only local containers.

The confirmed support policy is PostgreSQL 16 minimum, PostgreSQL 17 or newer recommended for production due to logical slot synchronization capabilities, and PostgreSQL 18 as a compatibility-test target. The confirmed V1 AWS deployment scope is standard RDS PostgreSQL Single-AZ and Multi-AZ; Aurora is future scope. Validate version support, slot continuity, and Debezium behavior for each supported RDS topology. Application leader failover and RDS database failover are distinct failure modes.

IAM database authentication is optional future consideration until Debezium credential refresh and reconnection behavior are validated.

## Testing architecture

Use [AWS Emulator](https://aws.amazon.com/products/developer-tools/emulator/) and its [GitHub repository](https://github.com/aws/aws-emulator) as the preferred local/CI AWS API emulation tool. Its local AWS API endpoint lets tests run without an AWS account; it is not an RDS PostgreSQL server. LocalStack is explicitly excluded. For this Java project, run the emulator as a separate process or container; do not embed its Rust implementation or add it as a runtime dependency. Pin a verified emulator release for reproducible CI runs and check the [service/API fidelity report](https://docs.aws.amazon.com/emulator/latest/userguide/fidelity.html) before depending on an emulated API.

The upstream README documents a standalone HTTPS endpoint at `127.0.0.1:9297` with a self-signed certificate. Configure test SDK clients for the emulator endpoint and certificate appropriately. Each emulator instance has isolated, in-memory state that is lost when it stops, making separate instances suitable for parallel tests but not durability testing. The emulator supports embedded mode for some consumers, but this project will use the separate process/container approach. Upstream telemetry is on by default; explicitly disable it for CI/local use when desired, for example with `EMULATOR_TELEMETRY=off` or the supported `--telemetry off` option.

AWS API emulation is not a substitute for PostgreSQL or RDS validation. Do not assume it reproduces the RDS APIs your deployment uses, logical replication connections, PostgreSQL permissions, Multi-AZ failover, replication-slot continuity, or storage/throughput behavior. Use real PostgreSQL containers for repeatable logical replication and WAL tests, and actual AWS RDS for mandatory compatibility, failover, and performance gates. The emulator is for development/testing, not production workloads or security testing.

The upstream repository is licensed CC0-1.0, except code under its `vendor/` directory, which is Apache-2.0. This is the emulator's license and does not change CDCStreamParallel's planned Apache-2.0 license.

Proposed test tooling and responsibilities:

- **JUnit:** automated unit and integration test execution.
- **Testcontainers:** lifecycle for PostgreSQL and other test infrastructure.
- **PostgreSQL 16, 17, and 18:** real database and logical replication testing across the support matrix.
- **Toxiproxy:** network disruption and recovery scenarios.
- **AWS Emulator:** AWS API behavior tests that it demonstrably supports.
- **JMH:** Java microbenchmarks.
- **Docker Compose:** local development and multi-service test setup.
- **GitHub Actions:** routine CI without requiring an AWS account; actual RDS gates run in an appropriately provisioned AWS environment.

Organize integration tests around PostgreSQL, distributed behavior, AWS API usage, failover, backpressure, and ordering. Kubernetes may be used as a test environment to validate membership changes, pod termination, rolling deployments, shutdown, scaling, and recovery; Kubernetes is not a production runtime dependency. Framework repository content should provide integration guidance, not Helm charts or application deployment manifests.

## Implementation sequence

1. Maven multi-module foundation and Java 25 compatibility.
2. Core contracts and SPIs.
3. Embedded Debezium integration.
4. PostgreSQL durable transport.
5. Source offset persistence and deduplication.
6. Leader election and partition coordination.
7. Key-aware consumption scheduler.
8. Listener and acknowledgement APIs.
9. Spring Boot starter.
10. Backpressure and observability.
11. Integration and failure testing with PostgreSQL containers, AWS Emulator, and network fault injection.
12. AWS RDS integration/failover and performance testing.
13. Kubernetes runtime compatibility testing for rolling deployment, termination, membership changes, scaling, and recovery.
14. Performance tuning and release gates.

The recommended first milestone is a reliable single-instance capture proof of concept. Validate capture, durable queueing, offset advancement, restart/replay, and deduplication before adding distributed coordination.

## Validation gates and targets

The specification proposes (but does not report as measured results):

- 20,000 events/sec sustained and 50,000 events/sec peak throughput.
- One million events consumed and acknowledged within 60 seconds.
- Normal-load P99 latency below 500 ms.
- A 10-million-event backlog, subject to storage capacity.
- A 24-hour endurance run, zero event loss in supported failures, and zero acknowledged ordering violations.

Test uniform and skewed key distributions, large transactions, interrupted snapshots, database outages, capture-leader and worker failures, stale acknowledgements, duplicate replay, scaling, blocked keys, and storage exhaustion. Include actual AWS RDS integration, source failover/slot continuity, and RDS-sized transport benchmarks. In Kubernetes, test pod termination, graceful JVM shutdown, rolling deployments, instance joins/leaves, and recovery of unacknowledged events; verify no Kubernetes API/RBAC is needed. Measure capture throughput separately from consumption throughput. Treat performance numbers as acceptance targets until reproducibly benchmarked.

## Open risks and decisions

Resolve and test these before production release:

1. **Dependency compatibility:** verify Java 25, Spring Boot, Debezium, PostgreSQL driver, Flyway, and test-library compatibility as a complete matrix.
2. **Replay-stable identity:** establish deterministic identities for both WAL and snapshot events and define the supported replay window.
3. **Offset and queue transaction boundaries:** specify behavior when source and transport databases differ, and verify that no failure sequence can advance offsets before durable queue writes.
4. **Fencing semantics:** define how epochs/claim tokens reject stale workers and acknowledgements after lease loss or reassignment.
5. **Queue cleanup:** define a safe replay watermark and retention policy for events and deduplication records.
6. **Database throughput:** benchmark insert, claim, acknowledge, and cleanup workloads with realistic data and query plans.
7. **Listener side effects:** document duplicate execution and external idempotency requirements.
8. **Source schema edge cases:** define replica identity, missing ordering columns, mutable keys, `TRUNCATE`, and source failover behavior.
9. **Configuration compatibility:** define how `config_hash` is computed and how incompatible replicas are rejected.
10. **RDS compatibility:** prove logical replication, Debezium behavior, slot continuity, permissions, TLS, endpoint reconnection, throughput, and failover on supported RDS PostgreSQL versions and Single-AZ/Multi-AZ topologies.
11. **RDS support matrix:** validate PostgreSQL 16 minimum, PostgreSQL 17+ production recommendation, PostgreSQL 18 compatibility, and slot continuity/Debezium behavior on RDS Single-AZ and Multi-AZ. Aurora remains out of V1 unless scope changes.
12. **Runtime lifecycle:** validate PostgreSQL-based instance discovery and recovery semantics under pod termination, rolling deployments, and membership changes without Kubernetes API access.
13. **Project identity:** verify repository, Maven namespace, and trademark availability before publication.

## Source of this context

Derived from the supplied “SPEC-001 — CDCStreamParallel” architecture proposal and amendments. AWS Emulator product details above were checked against its linked GitHub README and AWS product page; per-service fidelity for this project's use cases and all RDS compatibility claims still require validation. Schema, algorithms, and performance targets remain proposed or unvalidated unless explicitly stated otherwise; this document does not present them as implemented facts.
