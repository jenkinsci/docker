#!/usr/bin/env bats

# bats file_tags=test-suite:updatecli

load 'test_helper/bats-support/load'
load 'test_helper/bats-assert/load'
load test_helpers

SUT_DESCRIPTION="updatecli"

@test "[${SUT_DESCRIPTION}] rhel-latest-tag.sh returns the tag of the image tagged 'latest'" {
  # Replace curl to return an image with a higher tag which isn't the latest one
  curl() {
    echo '{"data": [
      {"repositories": [{"tags": [{"name": "9.9"}, {"name": "9.9-300"}]}]},
      {"repositories": [{"tags": [{"name": "latest"}, {"name": "9.9"}, {"name": "9.9-200"}]}]}
    ]}'
  }
  export -f curl

  run "${BATS_TEST_DIRNAME}/../updatecli/scripts/rhel-latest-tag.sh" ubi9
  assert_success
  assert_output '9.9-200'
}
