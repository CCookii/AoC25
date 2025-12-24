#!/bin/bash

set -u -o pipefail -o noclobber

declare -a ranges=()
exec 3<<< "$(grep -E '-' "input.txt" | sort -k1,1n -k2,2n -d -- '-')"
IFS='-' read -r -a cur 0<&3
totalfresh=0
while IFS= read -r line; do
    IFS='-' read -r -a range <<< "$line"
    if (( cur[1] + 1 >= range[0] )); then
        if (( range[1] > cur[1] )); then
            cur[1]=${range[1]}
        fi
    else
        ranges+=("${cur[0]}" "${cur[1]}")
        (( totalfresh += cur[1] - cur[0] + 1 ))
        cur=(${range[@]})
    fi
done 0<&3
ranges+=("${cur[0]}" "${cur[1]}")
(( totalfresh += cur[1] - cur[0] + 1 ))

exec 4<<< "$(grep -E '^[0-9]+$' "input.txt" | sort -n )"
fresh=0
i=0
while (( 2 * i < ${#ranges[@]} )) && IFS= read -r id; do
    while (( 2 * i < ${#ranges[@]} && id > ranges[2 * i + 1] )); do 
        (( i++ ))
    done
    if (( 2 * i < ${#ranges[@]} && ranges[2 * i] <= id )); then
        (( fresh++ ))
    fi
done 0<&4

echo "fresh by id: $fresh"
echo "fresh by ranges: $totalfresh"
