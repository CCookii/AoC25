#!/bin/bash

set -u -o noclobber -o pipefail

answer=0
while IFS= read -r line; do
    inds=('-1')
    for i in {1..12}; do
        maxi=$(( ${inds[-1]} + 1 ))
        for (( j=maxi; j < ${#line} - 12 + i; j++ )); do
            if (( ${line:maxi:1} < ${line:j:1} )); then maxi=$j; fi
        done
        inds+=("$maxi")
    done
    max=''
    for i in {1..12}; do
        max="$max${line:${inds[i]}:1}"
    done
    (( answer += max ))
done < "input.txt"

echo "$answer"
