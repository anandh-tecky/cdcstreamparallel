# POC 0: Build compatibility research

Reviewed 2026-12-03. Versions below are stable releases selected for the foundation; the complete combination must still pass actual build and CI verification.

| Component | Selected version | Official evidence and rationale |
|---|---|---|
| Maven | 3.9.11 | [Apache release notes](https://maven.apache.org/docs/3.9.11/release-notes.html); available locally and starts under the installed Java 25. |
| Maven Wrapper | 3.3.4 | [Wrapper plugin requirements](https://maven.apache.org/tools/wrapper/maven-wrapper-plugin/plugin-info.html) list Maven 3.6.3 and Java 8 minimum; [wrapper documentation](https://maven.apache.org/tools/wrapper/) describes OS scripts, Maven version pinning, and distribution SHA-256 verification. The distribution's SHA-512 was compared to the [Apache archive checksum](https://archive.apache.org/dist/maven/maven-3/3.9.11/binaries/apache-maven-3.9.11-bin.zip.sha512) before deriving the configured SHA-256. |
| Enforcer | 3.7.0 | [Plugin requirements](https://maven.apache.org/enforcer/maven-enforcer-plugin/plugin-info.html) list Maven 3.6.3 and Java 8 minimum; [Java rule](https://maven.apache.org/enforcer/enforcer-rules/requireJavaVersion.html) supports a version range and failure message. |
| Compiler | 3.16.0 | [Plugin requirements](https://maven.apache.org/plugins/maven-compiler-plugin/plugin-info.html) list Maven 3.6.3 and Java 8 minimum; the [Java target guide](https://maven.apache.org/guides/mini/guide-java-target.html) documents `maven.compiler.release`. |
| Surefire | 3.6.1 | [Plugin requirements](https://maven.apache.org/surefire/maven-surefire-plugin/plugin-info.html) list Maven 3.6.3 and Java 8 minimum; [JUnit Platform guidance](https://maven.apache.org/surefire/maven-surefire-plugin/examples/junit-platform.html) documents Jupiter execution. |
| JUnit Jupiter | 5.13.4 | [Release notes](https://docs.junit.org/5.13.4/release-notes/index.html) identify a stable release; the [user guide](https://docs.junit.org/5.13.4/user-guide/index.html#overview-java-versions) requires Java 8 or later. |
| Clean / Resources / Jar | 3.5.0 / 3.5.0 / 3.5.1 | Apache plugin requirements: [Clean](https://maven.apache.org/plugins/maven-clean-plugin/plugin-info.html), [Resources](https://maven.apache.org/plugins/maven-resources-plugin/plugin-info.html), [Jar](https://maven.apache.org/plugins/maven-jar-plugin/plugin-info.html); each supports Maven 3.6.3+ and Java 8+. |
| GitHub Actions | checkout v6; setup-java v4 | GitHub's [Maven workflow guide](https://docs.github.com/en/actions/tutorials/build-and-test-code/java-with-maven) uses these action versions; [setup-java documentation](https://github.com/actions/setup-java/blob/v4/README.md) accepts a major Java version and Temurin distribution. Actions are pinned to the commits resolved from those tags. Actual CI execution remains required. |

These sources describe minimum tool requirements and configuration, not proof that every selected component works together on Java 25. The clean build, test discovery, negative Java-version check, and CI run are the necessary validation.
