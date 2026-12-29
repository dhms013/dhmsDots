#!/bin/bash

# Run one test and record its result for bin/dhms-test.
# Usage: run-one.sh <suite> <test function>   or   run-one.sh lint <file>

suite=$1 name=$2
results="$DHMS_TEST_WORK/results"
mkdir -p "$results"
result="$results/$suite.${name//\//%}"

if [[ $suite == lint ]]; then
  "$DHMSDOTS_PATH/bin/dhms-lint" "$name" >"$result.out" 2>&1
  status=$?
  if grep -q '^No lintable files' "$result.out"; then
    echo none >"$result"
  elif ((status != 0)); then
    echo fail >"$result"
  elif grep -q '^skip' "$result.out"; then
    printf 'skip\t%s\n' "$(sed -n 's/^skip .*(\(.*\))$/\1/p' "$result.out")" >"$result"
  else
    echo pass >"$result"
  fi
  exit 0
fi

# shellcheck disable=SC2016 # expanded by the inner bash
timeout -k 5 "${TEST_TIMEOUT:-120}" bash -c '
  source "$DHMSDOTS_PATH/tests/lib/lib.sh"
  source "$DHMSDOTS_PATH/tests/suites/$1.sh"
  "$2"
' run-one "$suite" "$name" >"$result.out" 2>&1 </dev/null
status=$?

case $status in
0) echo pass >"$result" ;;
77) printf 'skip\t%s\n' "$(sed -n 's/^skip: //p' "$result.out" | tail -n 1)" >"$result" ;;
124 | 137) printf 'fail\ttimed out after %ss\n' "${TEST_TIMEOUT:-120}" >"$result" ;;
*) echo fail >"$result" ;;
esac
exit 0
