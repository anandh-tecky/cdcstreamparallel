# CDCStreamParallel Constitution

**Version:** 1.0.0

## I. Project Mission

CDCStreamParallel is a lightweight, embeddable, distributed Change Data Capture framework for Java applications.

Its purpose is reliable database change capture and horizontally scalable, ordered event consumption without mandatory external messaging infrastructure.

## II. Technology Standards

- Java 25 LTS is the minimum supported Java version.
- Maven multi-module architecture is mandatory.
- Spring Boot integration must be provided through a dedicated starter.
- Embedded Debezium must be reused for PostgreSQL CDC.
- AWS RDS PostgreSQL is the primary production database.
- Dependencies must use verified, compatible, stable releases.
- Preview Java features must not be used without explicit approval.
- The project must use Apache License 2.0.

## III. Modular Architecture

- Core contracts must remain independent of Spring Boot, Debezium, PostgreSQL and AWS SDKs.
- Source and transport implementations must be replaceable through SPI contracts.
- Runtime orchestration must depend on abstractions rather than concrete infrastructure implementations.
- Circular module dependencies are prohibited.
- Public APIs must not expose Debezium or Kafka Connect implementation types.
- Unnecessary abstractions and dependencies must be avoided.

## IV. Reliability and Data Integrity

- At-least-once consumption is mandatory.
- Silent event loss is prohibited.
- Events must be durably persisted before corresponding source offsets advance.
- Event identity must support deterministic replay deduplication within the documented replay window.
- Unacknowledged events must remain recoverable after application failure.
- Replication slot loss or invalidation must never trigger silent offset resets.
- Database transactions must not remain open during application listener execution.
- Exactly-once external processing must not be claimed.

## V. Ordering and Concurrency

- Ordering must be configurable using composite business keys.
- Events sharing an ordering key within a stream must preserve source order.
- Independent ordering keys may execute concurrently.
- V1 must permit only one unacknowledged event per ordering key.
- Cross-table ordering within a logical stream must be supported.
- Missing or mutable ordering keys must not be silently accepted.
- Thread concurrency, queues and memory consumption must be bounded.
- Java virtual threads should be preferred for blocking workloads where appropriate.

## VI. Distributed Coordination

- PostgreSQL must provide durable coordination in V1.
- Only one active capture leader is permitted per configured replication slot.
- Leadership and partition ownership must use leases and fencing tokens.
- Stale acknowledgements and stale ownership writes must be rejected.
- Application instances must automatically adapt to membership changes.
- Failed ordering keys must remain isolated from independent keys.
- Graceful shutdown and unexpected termination must be supported.

## VII. AWS RDS Compatibility

- All database features must be compatible with supported AWS RDS PostgreSQL versions.
- Native PostgreSQL superuser privileges must not be required at runtime.
- Database server filesystem and operating system access are prohibited.
- Runtime credentials must follow least-privilege principles.
- TLS certificate verification must be supported.
- Replication slot and publication provisioning must be configurable.
- RDS-specific compatibility claims require supporting documentation and appropriate validation.

## VIII. Infrastructure Independence

- Kubernetes is the primary production execution environment.
- The framework must not manage Kubernetes infrastructure.
- Kubernetes API access and RBAC permissions must not be required.
- Application instances must remain stateless with respect to durable CDC state.
- The framework must tolerate instance scaling, rolling restarts and termination.
- Kafka, Redis, ZooKeeper and AWS messaging services must not be mandatory runtime dependencies.

## IX. Test-Driven Development — Non-Negotiable

All functional changes must follow RED-GREEN-REFACTOR.

1. Write a test expressing the required behavior.
2. Execute the test and verify that it fails for the expected reason.
3. Implement the minimum code required to satisfy the test.
4. Execute the test and verify that it passes.
5. Refactor while preserving behavior.
6. Execute the relevant regression tests.

Tests must not be weakened, deleted, disabled or bypassed merely to make a build pass.

Bug fixes must include regression tests.

Concurrency and reliability guarantees must be verified using appropriate integration and failure-injection tests.

Mock-based tests alone are insufficient for validating PostgreSQL behavior.

## X. Testing Infrastructure

- JUnit must be used for automated Java testing.
- Testcontainers must provide real PostgreSQL integration environments.
- AWS Emulator from [https://github.com/aws/aws-emulator](https://github.com/aws/aws-emulator) must be used where AWS service emulation is required.
- LocalStack must not be introduced.
- Toxiproxy may be used for network failure simulation.
- Kubernetes compatibility must be tested independently of infrastructure management.
- Routine CI tests must not require a paid AWS account.
- Emulator results must not be presented as proof of actual RDS failover or performance behavior.

## XI. Performance and Observability

- Capture and consumption throughput must be measured independently.
- Database access must use bounded batches and short-lived transactions.
- Backpressure must prevent unbounded memory growth.
- WAL retention and durable queue depth must be observable.
- Metrics must avoid high-cardinality business-key labels.
- Performance claims must be supported by reproducible benchmarks.
- Correctness must not be sacrificed for throughput.

V1 performance targets:

- Sustained throughput: 20,000 events per second.
- Peak throughput: 50,000 events per second.
- One million events processed within 60 seconds.
- Normal-load P99 latency below 500 milliseconds.
- Backlog capacity of 10 million events.

These targets remain provisional until validated.

## XII. Security and Code Quality

- Secrets must never be committed to source control.
- SQL must use parameterized queries.
- Database migrations must be version controlled.
- Sensitive event payloads must not be logged by default.
- Public APIs must be documented.
- Exceptions must not be silently swallowed.
- Builds must be reproducible.
- Code must favor simplicity, maintainability and explicit behavior.

## XIII. Scope Control

CDCStreamParallel owns capture, buffering, coordination, ordered consumption, acknowledgements and infrastructure-level recovery.

Application developers own business processing, business retries, idempotency and downstream delivery.

V1 must not introduce:

- Downstream delivery adapters.
- Business retry engines.
- Dead-letter queues.
- Event coalescing.
- Independent consumer groups within a stream.
- Kubernetes infrastructure management.
- Exactly-once external processing guarantees.

## XIV. AI Agent Governance

GitHub Copilot must:

- Read the constitution and approved specifications before implementation.
- Follow the approved implementation plan and task sequence.
- Verify official documentation before selecting dependencies or APIs.
- Stop and request clarification when requirements conflict.
- Avoid implementing unapproved features.
- Never fabricate test results or benchmark measurements.
- Report failed tests and unresolved technical risks.
- Preserve existing public contracts unless changes are approved.
- Update documentation alongside implementation.
- Obtain human approval before progressing to the next milestone.

## XV. Governance and Amendments

The constitution takes precedence over feature plans and implementation decisions.

Constitution changes require explicit human approval, a documented rationale and an updated version.

No milestone may be declared complete without passing its approved acceptance criteria and receiving human approval.
