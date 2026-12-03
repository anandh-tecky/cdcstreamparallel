# Contributing

Read the [constitution](.specify/memory/constitution.md), [architecture](docs/architecture/SPEC-001-CDCStreamParallel.md), and the approved active feature specification, plan, and tasks before implementation. Stop and request clarification when required material is missing or contradictory.

## Development

- Install JDK 25 or newer; set `JAVA_HOME` and ensure its `bin` is on `PATH`.
- Use `.\mvnw.cmd --batch-mode clean verify` on Windows or `sh ./mvnw --batch-mode clean verify` on Linux/macOS. The wrapper downloads the pinned Maven version on first use.
- For functional changes, write a focused test, verify it fails for the expected reason, implement the minimum fix, verify it passes, refactor, and rerun relevant regression tests.
- Preserve module boundaries, document public APIs and behavior changes, and do not commit secrets. Do not disable tests to make a build pass.
- Verify new dependency and API choices against official documentation and record actual results.
- Review generated files and changes before committing. Milestone completion and progression require human approval.

POC 0 provides a build skeleton only. CDC capture, database schemas, distributed coordination, listeners, downstream delivery and infrastructure management are not part of this milestone.
