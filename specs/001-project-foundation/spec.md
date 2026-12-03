# Feature Specification: POC 0 — Project Foundation

**Planned Feature Branch**: `001-project-foundation` (local repository initialized on `main`; no commit yet)

**Created**: 2026-12-03

**Status**: Approved for implementation by the user on 2026-12-03

**Input**: Establish a Java 25 Maven multi-module foundation, engineering rules, and automated quality gates without implementing CDC behavior.

## User Scenarios & Testing

### User Story 1 — Build the project from a clean checkout (Priority: P1)

As a contributor, I can build and test the project using its checked-in Maven Wrapper and a supported JDK, without installing Maven globally.

**Why this priority**: A reproducible build is the foundation for all future implementation and CI.

**Independent Test**: Check out the repository in a clean environment with JDK 25, then run the wrapper's clean verification lifecycle.

**Acceptance Scenarios**:

1. **Given** a clean checkout and JDK 25, **When** the contributor runs the Maven Wrapper verification lifecycle, **Then** all modules build and the unit test suite succeeds without requiring a system Maven installation or AWS account.
2. **Given** a JDK older than 25, **When** the contributor runs the Maven Wrapper verification lifecycle, **Then** Maven Enforcer fails the build with an actionable Java-version message.
3. **Given** the foundation test module, **When** the verification lifecycle runs, **Then** JUnit discovers and executes at least one test and reports its result.

### User Story 2 — Enforce build quality in CI (Priority: P1)

As a maintainer, I want pull requests and pushes to run the same reproducible Maven verification so that build and test failures are visible before merge.

**Why this priority**: A local-only build does not protect the repository from regressions.

**Independent Test**: Inspect a GitHub Actions run for a pull request and verify it checks out the source, provisions JDK 25, and invokes the wrapper's clean verification lifecycle.

**Acceptance Scenarios**:

1. **Given** a pull request or push on a configured branch, **When** GitHub Actions runs, **Then** it executes the Maven Wrapper verification lifecycle on JDK 25.
2. **Given** a build or test failure, **When** CI completes, **Then** the workflow fails and does not report a successful verification.
3. **Given** routine CI execution, **When** the workflow runs, **Then** it requires no AWS account, paid AWS services, LocalStack, or external messaging service.

### User Story 3 — Understand project boundaries and contribution rules (Priority: P1)

As a contributor or coding agent, I can find the authoritative constitution, architecture overview, contribution workflow, and Copilot instructions before changing the project.

**Why this priority**: The foundation must prevent accidental implementation outside the approved architecture and scope.

**Independent Test**: From a clean checkout, locate the required documents and verify that they describe the same module boundaries, TDD process, out-of-scope capabilities, and review gates.

**Acceptance Scenarios**:

1. **Given** a contributor opening the repository, **When** they read the contribution guide, **Then** it explains Java 25, Maven Wrapper usage, TDD, verification, and review requirements.
2. **Given** GitHub Copilot starting a task, **When** required architecture/specification/plan/task documents are missing or unapproved, **Then** it stops and requests clarification instead of implementing.
3. **Given** the architecture document, **When** it is reviewed, **Then** it records the approved architecture without introducing CDC implementation in POC 0.

## Edge Cases

- The machine has no globally installed Maven; the checked-in wrapper must still launch the pinned Maven distribution.
- The Java runtime is older than 25; Enforcer must reject it before the build is treated as valid.
- A JUnit test fails or is not discovered; Maven and CI must fail or clearly report zero tests rather than silently succeeding.
- The wrapper distribution cannot be downloaded; the build must report the wrapper/network failure and must not fall back silently to system Maven.
- The CI workflow has no AWS credentials; routine build verification must still pass.
- Generated Spec Kit files or existing documentation conflict with this draft; preserve user-authored material and stop for review rather than overwriting silently.

## Requirements

### Functional Requirements

- **FR-001**: The repository MUST provide a Maven multi-module parent build targeting Java 25 or newer and use Maven Wrapper scripts for Maven invocation.
- **FR-002**: The parent build MUST define coherent module coordinates and dependency boundaries for `cdc-core`, `cdc-runtime`, `cdc-source-postgres`, `cdc-transport-postgres`, `cdc-spring-boot-starter`, and `cdc-integration-tests`. POC 0 modules are structural only.
- **FR-003**: Maven Enforcer MUST reject unsupported Java runtimes below the Java 25 minimum and provide a clear failure message.
- **FR-004**: The Maven verification lifecycle MUST execute JUnit tests, fail on test failures, and expose test reports.
- **FR-005**: The project MUST include a minimal build-verification test that runs under Java 25; it MUST NOT add CDC behavior.
- **FR-006**: GitHub Actions MUST run the Maven Wrapper verification lifecycle on pull requests and pushes to the configured default branch using Java 25.
- **FR-007**: Routine CI MUST NOT require AWS credentials or paid AWS services.
- **FR-008**: The repository MUST include the Apache License 2.0 text.
- **FR-009**: The repository MUST include GitHub Copilot repository instructions, an architecture document at `docs/architecture/SPEC-001-CDCStreamParallel.md`, and `CONTRIBUTING.md`.
- **FR-010**: Dependency, Maven, wrapper, and plugin versions MUST be selected only after compatibility has been checked against official documentation; exact versions are intentionally undecided in this draft.
- **FR-011**: POC 0 MUST NOT implement CDC capture, Debezium integration, database schemas/migrations, distributed coordination, consumption listeners, downstream delivery, or infrastructure management.
- **FR-012**: The README or contribution guide MUST state the clean-checkout build command and supported Java minimum.
- **FR-013**: Generated files MUST be reviewed and no files committed or pushed without human authorization.

### Key Entities

- **Maven module**: A structural project component with a parent-managed version and dependencies constrained by the approved module graph.
- **Quality gate**: A repeatable local or CI verification that blocks success when Java compatibility, compilation, or automated tests fail.
- **Approved project document**: A constitution, architecture specification, feature specification, plan, or task list reviewed by a human and explicitly approved for implementation.

## Success Criteria

### Measurable Outcomes

- **SC-001**: A clean Linux checkout with JDK 25 and no system Maven completes `mvnw clean verify` with exit code 0.
- **SC-002**: Running the same build with a Java runtime below 25 fails at the Enforcer check with the expected compatibility diagnostic.
- **SC-003**: The build reports at least one executed JUnit test and fails when that test fails.
- **SC-004**: A GitHub Actions run for a pull request invokes the same wrapper verification and reports failure for a deliberately failing build/test.
- **SC-005**: All required project documents are present, mutually consistent, and identify POC 0's CDC exclusions.
- **SC-006**: The module dependency graph is acyclic and `cdc-core` has no compile dependency on Spring Boot, Debezium, PostgreSQL, or AWS SDKs.
- **SC-007**: No CDC runtime behavior, AWS credentials, or mandatory external service is needed to verify the foundation.

## Assumptions

- Java 25 is the minimum runtime; the compatibility policy permits later non-preview Java releases unless the constitution or a later approved spec narrows it.
- The canonical module names are the modules defined by the project architecture.
- POC 0 may create empty structural modules and one build smoke test, but no CDC contracts or runtime behavior.
- Stable tool/dependency versions will be decided in the plan after checking official compatibility documentation.
- A clean-checkout test requires a committed revision; GitHub Actions validation additionally requires publication with human approval.

## Approval Gate

The user explicitly approved this specification, its technical plan, and its task breakdown on 2026-12-03. Milestone completion and progression still require a separate human approval.
