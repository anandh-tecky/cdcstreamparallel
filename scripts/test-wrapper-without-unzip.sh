#!/bin/sh
set -eu

root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
: "${JAVA_HOME:?Set JAVA_HOME to a JDK before running this test}"
work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT HUP INT TERM
mkdir -p "$work/bin" "$work/project/.mvn/wrapper"
cp "$root/mvnw" "$work/project/mvnw"
cp "$root/.mvn/wrapper/maven-wrapper.properties" "$work/project/.mvn/wrapper/"

for tool in basename cat chmod curl dirname expr grep gzip head id ls mkdir mktemp mv readlink rm sed sh sha256sum shasum sleep sort tail tar tr uname wget which xargs; do
  if path=$(command -v "$tool"); then
    ln -s "$path" "$work/bin/$tool"
  fi
done

if ! PATH="$work/bin" MAVEN_USER_HOME="$work/good-cache" sh "$work/project/mvnw" --version >"$work/good.log" 2>&1; then
  cat "$work/good.log"
  echo "Wrapper failed without unzip" >&2
  exit 1
fi
grep -q 'Apache Maven' "$work/good.log"

cp "$work/project/.mvn/wrapper/maven-wrapper.properties" "$work/original-properties"
sed '/^distributionSha256SumTarGz=/d' "$work/original-properties" >"$work/project/.mvn/wrapper/maven-wrapper.properties"
if PATH="$work/bin" MAVEN_USER_HOME="$work/missing-cache" sh "$work/project/mvnw" --version >"$work/missing.log" 2>&1; then
  echo "Wrapper accepted a missing tarball checksum" >&2
  exit 1
fi
if ! grep -q 'A tar.gz checksum is required' "$work/missing.log"; then
  cat "$work/missing.log"
  echo "Wrapper failed for an unexpected reason" >&2
  exit 1
fi
sed 's/^\(distributionSha256Sum[^=]*=\).*/\10000000000000000000000000000000000000000000000000000000000000000/' \
  "$work/original-properties" >"$work/properties"
mv "$work/properties" "$work/project/.mvn/wrapper/maven-wrapper.properties"
if PATH="$work/bin" MAVEN_USER_HOME="$work/bad-cache" sh "$work/project/mvnw" --version >"$work/bad.log" 2>&1; then
  echo "Wrapper accepted an incorrect distribution checksum" >&2
  exit 1
fi
if ! grep -q 'Failed to validate Maven distribution SHA-256' "$work/bad.log"; then
  cat "$work/bad.log"
  echo "Wrapper failed for an unexpected reason" >&2
  exit 1
fi
echo "Wrapper without unzip, missing checksum, and checksum rejection: PASS"
