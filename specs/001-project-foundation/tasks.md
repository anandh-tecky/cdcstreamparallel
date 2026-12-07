# Tasks: POC 0 — Project Foundation

**Input**: Approved design documents in `specs/001-project-foundation/`

**Prerequisites**: `spec.md`, `plan.md`, and `research.md`

**Status**: Approved for implementation on 2026-12-03 and milestone completion on 2026-12-07.

## Phase 0: Approval and compatibility research

**Purpose**: Resolve the approval gate and select only officially verified tooling versions.

- [X] T001 Review and explicitly approve `specs/001-project-foundation/spec.md`, `plan.md`, and `tasks.md`; do not implement before approval.
- [X] T002 [P] Verify Java 25 compatibility and stable-version guidance in official Apache Maven Wrapper documentation; record URLs and decision in `specs/001-project-foundation/research.md`.
- [X] T003 [P] Verify official Maven Enforcer, Compiler, Surefire, and JUnit compatibility for Java 25; record versions, URLs, and rationale in `specs/001-project-foundation/research.md`.
- [X] T004 [P] Verify official GitHub Actions Java 25 setup and wrapper invocation documentation; record action version and rationale in `specs/001-project-foundation/research.md`.

**Checkpoint**: No versions are pinned until T002–T004 are reviewed; no implementation begins until T001 is complete.

## Phase 1: Test-first build foundation (P1)

**Goal**: A clean Java 25 checkout can run the Maven verification lifecycle and execute an observable test without system Maven.

**Independent Test**: On JDK 25, run the checked-in wrapper with clean verification and inspect test reports; on a JDK below 25, verify an Enforcer failure.

### Verification-first task

- [X] T005 Write the minimal `cdc-core/src/test/java/io/cdcstreamparallel/core/BuildVerificationTest.java` smoke test requiring Java feature version 25 or later. Do not add CDC APIs or behavior.

### Build implementation

- [X] T006 Create root `pom.xml` with Maven parent coordinates, Java 25 release, module list, and verified plugin/dependency versions from `research.md`.
- [X] T007 Configure Maven Enforcer in `pom.xml` to reject Java versions below 25 with an actionable diagnostic.
- [X] T008 Configure JUnit Jupiter and Maven Surefire in the `cdc-core` module; ensure test failures and missing test execution are visible to verification.
- [X] T009 Generate and pin `mvnw`, `mvnw.cmd`, and `.mvn/wrapper/maven-wrapper.properties` using the selected verified Maven distribution.
- [X] T010 Create structural-only module POMs for `cdc-core`, `cdc-runtime`, `cdc-source-postgres`, `cdc-transport-postgres`, `cdc-spring-boot-starter`, and `cdc-integration-tests`; keep `cdc-core` independent of infrastructure/framework dependencies and ensure the graph is acyclic.
- [X] T011 Run `mvnw clean verify` on Java 25, confirm the smoke test is discovered, and record actual results.
- [X] T012 Run wrapper verification with a JDK below 25 and confirm Enforcer rejects the build for the expected reason.

## Phase 2: Repository documentation and policy (P1)

**Goal**: Contributors and Copilot can find the rules, project architecture, legal terms, and build workflow.

**Independent Test**: Review each document from a clean checkout and confirm content agrees with Constitution v1.0.0 and the approved POC 0 specification.

- [X] T013 Add the canonical Apache License 2.0 text as root `LICENSE`.
- [X] T014 Add root `README.md` with project purpose, Java minimum, module overview, and wrapper build command.
- [X] T015 Add root `CONTRIBUTING.md` describing Java 25 prerequisites, wrapper use, RED-GREEN-REFACTOR, tests, verification, and human review.
- [X] T016 Add or reconcile `docs/architecture/SPEC-001-CDCStreamParallel.md` with the approved architecture baseline, clearly marking proposed/unvalidated behavior and keeping POC 0 free of CDC implementation.
- [X] T017 Verify `.github/copilot-instructions.md` points to the authoritative constitution, architecture document, and approved active feature specification/plan/tasks; instruct Copilot to stop when any are missing or unapproved.

## Phase 3: Continuous integration (P1)

**Goal**: GitHub Actions enforces the same reproducible Java 25 build on changes.

**Independent Test**: Inspect workflow configuration and validate the same command locally; observe a failed test/build propagate to a failed workflow.

- [X] T018 Add `.github/workflows/ci.yml` for pull requests and pushes to the default branch, using a verified Java 25 setup action and the Maven Wrapper clean verification lifecycle.
- [X] T019 Ensure CI does not require AWS credentials, AWS resources, LocalStack, or external messaging services.
- [X] T020 Validate workflow YAML and, where available, run the workflow on a pull request or equivalent CI environment; record results without claiming an unrun workflow passed.

## Phase 4: Foundation review and acceptance (P1)

- [X] T021 Perform a clean-checkout verification on Java 25 and capture wrapper command, test count, and exit status.
- [X] T022 Review module dependency boundaries, license, generated files, Copilot instructions, documentation, and constitution compliance.
- [X] T023 Resolve failures and rerun affected checks; do not weaken or disable tests.
- [X] T024 Present actual verification results, remaining risks, and the final diff for human approval. Do not commit, push, or proceed to the next milestone without explicit approval.

## Dependencies and Execution Order

- T001 is a gate for every implementation task; human approval of all three planning documents is required first.
- T002–T004 can proceed in parallel after review begins; T006–T010 depend on the verified decisions in T002–T004.
- T005 precedes test-runner enablement and the positive Java 25 verification in T008/T011.
- T006 precedes T007–T012 and T018.
- T013–T017 and the build work may be parallelized only after approval and only when editing independent files.
- T018–T020 depend on the wrapper and parent POM being ready.
- T021–T024 depend on the preceding build, documentation, and CI tasks.

## Out of Scope

Do not add Debezium runtime configuration, CDC event types or capture behavior, database schemas/migrations, source or transport implementations, leader election, partition assignment, listeners, acknowledgement behavior, downstream delivery, business retries, AWS infrastructure provisioning, Kubernetes manifests/RBAC, Helm charts, or autoscaling.

## Verification results — 2026-12-03

- On Windows with Oracle JDK 25.0.5.0.3, `mvnw.cmd --batch-mode --no-transfer-progress clean verify` succeeded across the parent and six modules; JUnit ran one test with zero failures, errors, or skips.
- The smoke test failed under JDK 17 for its intended Java-version assertion before the build was wired; the wrapper's full `clean verify` on JDK 17 failed at Enforcer with the configured message.
- A deliberately failing extra JUnit test in an isolated session copy produced a Maven build failure; selecting a nonexistent test also produced a failure. No project tests were weakened or disabled.
- The workflow YAML parsed and its triggers, Java 25 configuration, and wrapper command were checked; the Unix wrapper passed `bash -n`. The module POMs have no runtime dependencies or cycles.
- With a fresh wrapper cache and no system Maven on `PATH`, the Windows wrapper downloaded and launched the pinned Maven 3.9.11 on JDK 25; distribution checksum verification was configured.
- Commit `6666714` passed `clean verify` in fresh Windows and Linux clones: all six modules built and one test passed with no failures or skips. Linux used JDK 25, no system Maven, and a temporary `unzip` utility. Without `unzip`, the wrapper failed checksum validation because it switched from the configured ZIP to a tarball.
- GitHub Actions passed the push workflow for commit `f4f8d53` ([run 47120194534](https://github.com/anandh-tecky/cdcstreamparallel/actions/runs/47120194534)). At that point, pull-request failure propagation and the no-`unzip` wrapper failure remained open.
- Maven emits a JDK 25 deprecation warning for Guice's `sun.misc.Unsafe` usage, the compiler reports a missing empty main-classes directory, and structural modules produce empty-JAR warnings. These did not fail the build; the modules intentionally contain no runtime code.
- The staged diff initially failed `git diff --cached --check` on Markdown hard-break whitespace; the affected Markdown was corrected and the check passed. The wrapper is staged executable and `.gitattributes` protects generated-file line endings.

## Verification results — 2026-12-07

- The no-`unzip` regression failed first with the expected checksum error, then passed after adding a separate tarball checksum. It also confirms that a missing or incorrect tarball checksum fails explicitly.
- With JDK 25, no `unzip`, no system Maven on `PATH`, and a fresh wrapper cache, Linux `./mvnw --batch-mode --no-transfer-progress clean verify` passed for all six modules; one test ran with no failures, errors, or skips. This was the working tree, not a clean clone of the changed revision.
- The Unix ZIP path succeeded with `unzip` and a fresh cache. Windows JDK 25 `mvnw.cmd --batch-mode --no-transfer-progress clean verify` also passed with a fresh wrapper cache; one test ran with no failures, errors, or skips.
- The wrapper regression and verification passed on pull request #1 ([run 47743449743](https://github.com/anandh-tecky/cdcstreamparallel/actions/runs/47743449743)). A separately approved temporary failing test caused the PR workflow to fail for its expected assertion ([run 47743483138](https://github.com/anandh-tecky/cdcstreamparallel/actions/runs/47743483138)); after removing the probe the PR passed again ([run 47743585834](https://github.com/anandh-tecky/cdcstreamparallel/actions/runs/47743585834)).
- A fresh Linux clone of commit `8582421`, using JDK 25 with neither system Maven nor `unzip` on `PATH` and a fresh wrapper cache, passed `./mvnw --batch-mode --no-transfer-progress clean verify` with exit 0; one test ran without failures, errors, or skips.
- The final PR revision passed [run 47743748001](https://github.com/anandh-tecky/cdcstreamparallel/actions/runs/47743748001). The user approved POC 0 and the PR on 2026-12-07; PR #1 was merged.
