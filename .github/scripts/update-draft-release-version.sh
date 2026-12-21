#!/usr/bin/env bash
set -euxo pipefail

die() {
	echo "ERROR: $*" >&2
	exit 1
}

for command in gh jq; do
	command -v "${command}" >/dev/null 2>&1 || die "Required command not found: ${command}"
done

repository="${GITHUB_REPOSITORY:-jenkinsci/docker}"

draft="$(gh release list \
	--repo "${repository}" \
	--json isDraft,tagName \
	--jq '[.[] | select(.isDraft)][0]')"

[[ "${draft}" != "null" ]] || die "No draft release found"

draft_tag="$(jq -r '.tagName' <<<"${draft}")"

# Jenkins Core version without a revision
core_version="${draft_tag%-*}"
[[ "${core_version}" =~ ^[0-9]+\.[0-9]+$ ]] || die "Invalid weekly Jenkins core version: ${core_version}"

releases="$(gh release list \
  --repo "${repository}" \
  --exclude-drafts \
  --exclude-pre-releases \
  --limit 1000 \
  --json tagName)"

# Find the latest published revision for this exact Core version
latest_revision="$(jq --arg version "${core_version}" '
  [
    .[].tagName
    | select(test("^" + $version + "-[0-9]+$"))
    | capture("-(?<revision>[0-9]+)$").revision
    | tonumber
  ]
  | max // 0' <<< "${releases}")"

next_revision=$((latest_revision + 1))
next_tag="${core_version}-${next_revision}"

if [[ "${draft_tag}" == "${next_tag}" ]]; then
	echo "Draft release already has the correct version: ${next_tag}"
	exit 0
fi

echo "Updating draft release:"
echo "  Previous: ${draft_tag}"
echo "  Next:     ${next_tag}"

gh release edit "${draft_tag}" \
	--repo "${repository}" \
	--tag "${next_tag}" \
	--title "${next_tag}"

echo "Draft release updated to ${next_tag}"
