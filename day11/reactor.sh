#!/bin/bash

set -u -o noclobber -o pipefail

declare -A cons=()
while IFS=': ' read -r from to; do
    cons[$from]="$to"
done < "input.txt"

declare -A revs=()
for from in "${!cons[@]}"; do
    for to in ${cons[$from]}; do
        revs[$to]+="$from "
    done
done

findpaths() {
    local from="${1:-"you"}" to="${2:-"out"}" excludes="${3:-"out"}"
    local paths=0
    local devs=(${cons[$from]})
    while [[ "${devs[*]}" ]]; do
        dev=${devs[-1]}
        unset "devs[-1]"
        if [[ "$dev" == "$to" ]]; then
            (( paths++ ))
            continue
        fi
        [[ "$excludes" =~ $dev ]] && continue
        # echo "$dev" > "/dev/stdin"
        devs+=(${cons[$dev]})
    done
    echo "$paths"
}

dfs() {
    local from="${1:-"you"}" to="${2:-"out"}" excludes="${3:-"out"}"
    if [[ "$from" == "$to" ]]; then
        (( paths++ ))
        return
    fi
    [[ "$excludes" =~ $from ]] && return
    for dev in ${cons[$from]}; do
        dfs "$dev" "$to" "$excludes"
    done
}

paths=0
dfs "svr" "fft" "ysm eiz qmi qia coc out"
s2f=$paths
echo -en "1\r"
paths=0
dfs "fft" "dac" "you qve iix out"
f2d=$paths
echo -en "2\r"
paths=0
dfs "dac" "out"
d2o=$paths
echo -en "3\r"


echo $(( s2f * f2d * d2o ))
