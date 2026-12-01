#!/usr/bin/env bash
set -euo pipefail

: "${JENKINS_VERSION:=2.592}"

all_jenkins_versions="$(curl --disable --fail --silent --show-error --location \
    https://repo.jenkins-ci.org/releases/org/jenkins-ci/main/jenkins-war/maven-metadata.xml \
    | grep '<version>.*</version>')"

latest_lts_version="$(echo "${all_jenkins_versions}" | grep -E -o '[0-9]\.[0-9]+\.[0-9]' | sort -V | tail -n 1)"
latest_weekly_version="$(echo "${all_jenkins_versions}" | grep -E -o '[0-9]\.[0-9]+' | sort -V | tail -n 1)"

if [[ "${JENKINS_VERSION}" == "${latest_weekly_version}" ]]; then
    LATEST_WEEKLY="true"
else
    LATEST_WEEKLY="false"
fi

if [[ "${JENKINS_VERSION}" == "${latest_lts_version}" ]]; then
    LATEST_LTS="true"
else
    LATEST_LTS="false"
fi

echo "LATEST_WEEKLY=${LATEST_WEEKLY}"
echo "LATEST_LTS=${LATEST_LTS}"
