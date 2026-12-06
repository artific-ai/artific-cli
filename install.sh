#!/usr/bin/env bash
# Install one released `artific` for this runner: the archive cli-release.yml named for its
# target, downloaded from the public release without any credential, checked against the
# release's SHA256SUMS before it is unpacked, and its directory put on the PATH of the steps after
# this one. Reads ARTIFIC_VERSION, ARTIFIC_RELEASES and the runner's own RUNNER_OS, RUNNER_ARCH,
# RUNNER_TEMP and GITHUB_PATH.
set -euo pipefail

fail() {
  echo "artific: $*" >&2
  exit 1
}

version="${ARTIFIC_VERSION:-}"
[[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]] ||
  fail "version must be an exact release such as 0.1.0, not '${version}'."

case "${RUNNER_OS}/${RUNNER_ARCH}" in
  Linux/X64) target=x86_64-unknown-linux-musl ;;
  Linux/ARM64) target=aarch64-unknown-linux-musl ;;
  macOS/X64) target=x86_64-apple-darwin ;;
  macOS/ARM64) target=aarch64-apple-darwin ;;
  *) fail "no release is built for a ${RUNNER_OS} ${RUNNER_ARCH} runner." ;;
esac

archive="artific-${version}-${target}.tar.gz"
release="https://github.com/${ARTIFIC_RELEASES}/releases/download/v${version}"
dir="${RUNNER_TEMP}/artific-${version}-${target}"
rm -rf "$dir"
mkdir -p "$dir"
for name in "$archive" SHA256SUMS; do
  curl --fail --silent --show-error --location --proto '=https' --tlsv1.2 --retry 3 \
    -o "$dir/$name" "$release/$name" ||
    fail "could not download ${name} of v${version} from ${ARTIFIC_RELEASES}."
done

expected="$(awk -v name="$archive" '$2 == name { print $1 }' "$dir/SHA256SUMS")"
if command -v sha256sum >/dev/null; then
  actual="$(sha256sum "$dir/$archive" | awk '{ print $1 }')"
else
  actual="$(shasum -a 256 "$dir/$archive" | awk '{ print $1 }')"
fi
if [ -z "$expected" ] || [ "$actual" != "$expected" ]; then
  fail "${archive} has sha256 ${actual}, and SHA256SUMS of v${version} says '${expected}'."
fi

tar -xzf "$dir/$archive" -C "$dir" artific
echo "installed $("$dir/artific" --version) for ${target}"
echo "$dir" >> "$GITHUB_PATH"
