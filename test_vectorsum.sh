#!/bin/bash

PROJECT_NAME="vectorsum"
TECH="cuda"

input_sizes=(100000000 150000000 200000000 80000000 100000000 150000000 200000000 80000000 100000000 150000000 200000000 80000000)


check_file() {
    local file_path="$1"
    local expected_hash="$2"

    if [[ ! -f "$file_path" ]]; then
        echo "File not found: $file_path"
        return 1
    fi

    local file_hash
    file_hash=$(sha256sum "$file_path" | awk '{print $1}')

    if [[ "$file_hash" != "$expected_hash" ]]; then
        echo "Hash mismatch for $file_path"
        echo "Expected: $expected_hash"
        echo "Got:      $file_hash"
        return 1
    fi

    echo "Verified $file_path: OK"
    return 0
}

# set pipe fail option
set -o pipefail

# Verify Makefile (Hash injected by generator)
check_file "Makefile" "e97eee5d539838480a3ebf8ede1b309ad9579d51474cc9c74d50682fcb8e0b94" || { echo "Makefile verification failed."; exit 1; }
check_file "vectorsum-cuda.cu" "48ce05b0482af9f4c28af254b075cc3530c53db51d9c16a740f660bb5bb54507"

total_tests=${#input_sizes[@]}
passed_tests=0
times_items=""
any_fail=0

# Loop over the index of all entries inside input_files
for i in "${!input_sizes[@]}"; do
    IN_SIZE="${input_sizes[$i]}"
    
    echo "Processing Index $i: Size $IN_SIZE..."
    
    OUTPUT=$(./${PROJECT_NAME}-${TECH}.out $IN_SIZE)

    if [[ "$OUTPUT" == *"Result is correct ($IN_SIZE elements)." ]]; then
        passed_tests=$((passed_tests+1))
    else
        echo "Test failed for input size $IN_SIZE"
        any_fail=1
    fi

    time_ms=$(printf "%s\n" "$OUTPUT" | awk 'match($0,/Execution Time:[[:space:]]*([0-9.]+)[[:space:]]*milliseconds/,a){ms=a[1]} END{if (ms!="") print ms}')
    if [[ -z "$time_ms" ]]; then
        echo "Failed to parse execution time for input size $IN_SIZE"
        time_ms_json="null"
    else
        time_ms_json="$time_ms"
        echo "Execution time (ms) for size $IN_SIZE: $time_ms"
    fi

    if [[ -z "$times_items" ]]; then
        times_items="$time_ms_json"
    else
        times_items="$times_items, $time_ms_json"
    fi
done

echo "Passed tests: $passed_tests"
echo "Total tests: $total_tests"
echo "Execution times (ms): ${times_items}"
echo "Test script completed successfully."

printf '%s\n' "{""passed"":$passed_tests,""total"":$total_tests,""times"":[$times_items]}"

if [[ $any_fail -ne 0 ]]; then
    exit 1
fi