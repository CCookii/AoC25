#!/bin/bash

set -u -o noclobber -o pipefail

parselights() {
    echo "ibase=2;$( echo "$1" | tr '.#[]' '01  '  | rev )" | bc
}

parselights() {
    echo "ibase=2;$( echo "$1" | tr '.#[]' '01  '  | rev )" | bc
}

parsebuttons() {
    declare -i mask=0
    IFS=',' read -r -a bits <<< "${1:1:-1}"
    for bit in "${bits[@]}"; do
        (( mask |= ( 1 << bit ) ))
    done
    echo "$mask"
}

searchleast() {
    local cur="${1:-0}" npressed="${2:-0}" i="${3:-0}"
    #echo "$* $least"
    if (( target == cur )); then
        (( npressed < least )) && (( least = npressed ))
        return
    fi
    (( i < ${#bmasks[@]} && npressed < least )) || return
    searchleast "$(( cur ^ bmasks[i] ))" "$(( npressed + 1 ))" "$(( i + 1 ))"
    searchleast "$cur" "$npressed" "$(( i + 1 ))"
}

declare -i target=0
answer=0
while IFS=' ' read -r dia line; do
    target=$( parselights "$dia" )
    IFS=' ' read -r -a buttons <<< "${line%% {*}"
    bmasks=()
    for button in "${buttons[@]}"; do
        bmasks+=( "$(parsebuttons "$button")" )
    done
    least=$(( ${#dia} - 2 ))
    searchleast 0 0 0
    (( answer += least ))
done < "input.txt"

echo "$answer"
