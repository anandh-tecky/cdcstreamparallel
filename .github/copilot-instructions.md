# GitHub Copilot Instructions

## Project

CDCStreamParallel is an embedded, distributed Java 25 CDC framework targeting AWS RDS PostgreSQL and Kubernetes-hosted applications.

## Mandatory Instructions

Before making changes, read:

1. `.specify/memory/constitution.md`
2. `docs/architecture/SPEC-001-CDCStreamParallel.md`
3. The active feature specification, plan and tasks.

The project constitution is authoritative. If a required document does not exist, stop and request it; do not infer its contents or proceed with implementation.

## Implementation Rules

- Follow strict RED-GREEN-REFACTOR TDD.
- Implement only approved tasks.
- Use Java 25 and Maven.
- Maintain module dependency boundaries.
- Verify dependency compatibility using official documentation.
- Never introduce LocalStack.
- Never introduce mandatory external messaging infrastructure.
- Never implement Kubernetes infrastructure management.
- Never introduce downstream delivery or business retry functionality.
- Do not silently change ordering, acknowledgement or durability semantics.
- Do not disable tests to achieve a successful build.
- Do not commit secrets or sensitive configuration.
- Request clarification when specifications are incomplete or contradictory.

## Verification

Before completing a task:

- Run the relevant tests.
- Run the Maven verification lifecycle.
- Review constitution compliance.
- Update documentation and task status.
- Report actual test results and outstanding risks.

Do not claim that unexecuted tests have passed.

Do not proceed to another milestone without explicit human approval.
