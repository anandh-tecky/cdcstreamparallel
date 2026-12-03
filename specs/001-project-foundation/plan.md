# Implementation Plan: POC 0 — Project Foundation

**Planned branch**: `001-project-foundation` (local repository initialized on `main`; no commit yet) | **Date**: 2026-12-03 | **Spec**: [spec.md](spec.md)

**Input**: Approved feature specification at `specs/001-project-foundation/spec.md`

**Status**: Approved for implementation by the user on 2026-12-03.

## Summary

Establish a reproducible Java 25 Maven multi-module skeleton, a minimal JUnit build-verification test, Maven Enforcer checks, wrapper scripts, a GitHub Actions verification workflow, Apache 2.0 license, Copilot instructions, architecture documentation, and contributor guidance. Module POMs are structural only. No CDC, Debezium, database, coordination, listener, or infrastructure-management behavior is introduced.

## Technical Context

- **Language/Version**: Java 25 minimum, no preview features
- **Primary Dependencies**: Maven Wrapper; Maven Enforcer, Compiler, Surefire and Wrapper plugins; JUnit Jupiter (versions and official documentation recorded in [research.md](research.md))
- **Storage**: N/A for POC 0
- **Testing**: JUnit Jupiter via Maven Surefire
- **Target Platform**: Java 25 developer environments; Linux-based GitHub Actions CI; wrapper scripts for Windows and Unix-like shells
- **Project Type**: Embedded Java library, Maven multi-module
- **Performance Goals**: None for the foundation milestone
- **Constraints**: Clean-checkout build; no globally installed Maven; Java below 25 rejected; no AWS account or paid AWS services in routine CI; no CDC functionality
- **Scale/Scope**: Parent build, architecture-aligned module skeletons, a minimal smoke test, CI and project documentation

### Dependency and compatibility research

Before pinning any Maven distribution, plugin, action, or test dependency version:

1. Check the official Apache Maven Wrapper documentation for distribution pinning and wrapper script usage.
2. Check official Maven Enforcer documentation for Java-version enforcement and supported rule configuration.
3. Check official Maven Compiler Plugin documentation for compiling with Java 25 without preview features.
4. Check official Maven Surefire and JUnit documentation for compatible test discovery/execution.
5. Check official GitHub documentation for supported Java 25 setup in Actions.
6. Record the selected stable versions, official source URLs, and compatibility rationale in a research note in this feature directory.

Do not treat a version as compatible based only on a blog, generated answer, or successful resolution from a package repository.

## Constitution Check

- Java 25, Maven multi-module structure, Apache 2.0: required by the constitution.
- Modular dependency direction: `cdc-core` remains free of framework and infrastructure dependencies; module dependency graph has no cycles.
- TDD: testable Java behavior is specified and tested first. Build-configuration acceptance includes positive Java 25 and negative pre-25 checks; no fake failing test is introduced just to simulate RED.
- Platform scope: no Kubernetes API, manifests, operator, AWS SDK, external broker, or AWS account is required.
- Project scope: empty module structure and build checks only; no CDC contracts or behavior.
- Approval: the specification, plan, and tasks were explicitly approved by the user; milestone completion still requires separate human approval.

## Proposed Project Structure

```text
.
├── .github/
│   ├── copilot-instructions.md
│   └── workflows/
│       └── ci.yml
├── .mvn/wrapper/
├── cdc-core/
│   ├── pom.xml
│   └── src/test/java/io/cdcstreamparallel/core/BuildVerificationTest.java
├── cdc-runtime/pom.xml
├── cdc-source-postgres/pom.xml
├── cdc-transport-postgres/pom.xml
├── cdc-spring-boot-starter/pom.xml
├── cdc-integration-tests/pom.xml
├── docs/architecture/SPEC-001-CDCStreamParallel.md
├── specs/001-project-foundation/
│   ├── spec.md
│   ├── plan.md
│   ├── research.md
│   └── tasks.md
├── .mvn/wrapper/maven-wrapper.properties
├── CONTRIBUTING.md
├── LICENSE
├── README.md
├── mvnw
├── mvnw.cmd
└── pom.xml
```

Module POMs establish names, parent relationships, packaging, and dependency constraints only. Implementation dependencies such as Debezium, PostgreSQL drivers, Flyway, Spring Boot runtime modules, and Micrometer are deferred to later approved milestones.

## Implementation Approach

1. **Research first**: check official docs, choose compatible stable versions, and record decisions in `research.md`.
2. **Test and verification intent**: define a smoke test that asserts the runtime Java feature version is at least 25. Use Enforcer's negative test on a pre-25 runtime to verify the build gate.
3. **Build skeleton**: add parent POM, module POMs, wrapper, version properties, compiler release 25, Enforcer rules, and Surefire/JUnit configuration.
4. **Repository quality gates**: add GitHub Actions for pull requests and pushes to the default branch. CI checks out code, provisions Java 25, and runs wrapper `clean verify`; routine CI needs no AWS credentials.
5. **Governance files**: add Apache 2.0 license, Copilot instructions, architecture document, contribution guide, and README build instructions.
6. **Clean-checkout validation**: verify on Java 25 with the wrapper, verify pre-25 rejection, check test reports and module graph, then inspect the final diff and constitution compliance.

Maven Wrapper checksum verification should be configured if supported by the selected official wrapper distribution/configuration; document any limitation instead of silently omitting integrity validation.

## Verification Plan

- Run wrapper clean verification from a fresh checkout under JDK 25.
- Run with a JDK below 25 and confirm Maven Enforcer rejects it for the intended reason.
- Inspect Surefire reports to confirm the build smoke test was discovered and executed.
- Confirm each module is included in the reactor and the dependency graph has no cycles.
- Confirm GitHub Actions invokes the wrapper on pull request and default-branch push events.
- Confirm no runtime project dependency, secret, AWS credential, Docker service, or external broker is required.
- Review the architecture and contribution docs, Copilot instructions, Apache license, and all generated files.

## Risks and Open Questions

- The selected dependency versions have been researched and locally verified; CI and clean-checkout validation are still pending.
- The local Git repository has no commit yet; the existing GitHub repository has separate history. Resolve history integration before publication without rewriting the remote.
- POC 0 acceptance and approval remain pending; generated foundation files must not be committed or pushed without explicit authorization.

## Approval Gate

The user explicitly approved this plan, `spec.md`, and `tasks.md` for implementation on 2026-12-03. Milestone completion and progression still require separate human approval.
