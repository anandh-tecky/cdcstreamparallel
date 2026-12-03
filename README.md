# CDCStreamParallel

CDCStreamParallel is a planned embedded Java library for distributed, ordered CDC consumption. AWS RDS for PostgreSQL is the primary production database; Kubernetes is a target runtime, not a dependency.

**Status:** POC 0 project foundation. No CDC functionality is implemented.

## Build

Install JDK 25 or newer and set `JAVA_HOME` to its installation directory. The Maven Wrapper downloads the pinned Maven distribution on first use; a system Maven installation is not required.

Windows:

```powershell
.\mvnw.cmd --batch-mode clean verify
```

Linux/macOS:

Install `unzip` before the first wrapper run. Without it, the generated wrapper falls back to a tarball that does not match the configured ZIP checksum.

```sh
sh ./mvnw --batch-mode clean verify
```

The foundation test runs in `cdc-core`; its reports are written under `cdc-core/target/surefire-reports/`. Routine verification does not require AWS credentials or database infrastructure.

## Modules

The reactor contains structural placeholders: `cdc-core`, `cdc-runtime`, `cdc-source-postgres`, `cdc-transport-postgres`, `cdc-spring-boot-starter`, and `cdc-integration-tests`. Their eventual responsibilities are described in [SPEC-001](docs/architecture/SPEC-001-CDCStreamParallel.md). No source, transport, or framework dependencies have been added to these placeholders.

See the [constitution](.specify/memory/constitution.md), [project context](PROJECT_CONTEXT.md), and [contribution guide](CONTRIBUTING.md). Licensed under [Apache License 2.0](LICENSE).
