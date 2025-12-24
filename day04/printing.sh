#!/bin/bash

set -u -o pipefail -o noclobber

rows=($(< "input.txt"))

nrows=${#rows[@]}
total=0
gone=1
while (( gone != 0 )); do
    gone=0
    for (( i = 0; i < nrows; i++ )); do
        row="${rows[i]}"
        for (( j = 0; j < ${#row}; j++ )); do
            if [[ ${row:j:1} != '@' ]]; then continue; fi
            rolls=0
            for dr in {-1..1}; do
                if ! (( i + dr >= 0 && i + dr < nrows )); then continue; fi
                drow="${rows[$(( i + dr ))]}"
                for dc in {-1..1}; do
                    if (( j + dc >= 0 && j + dc < ${#drow} )) && [[ ${drow:$(( j + dc )):1} == '@' ]]; then
                        (( rolls++ ))
                    fi
                done
            done
            if (( rolls < 5)); then 
                (( gone++ ))
                row="${row::j}x${row:$((j+1))}"
            fi
        done
        rows[i]="$row"
    done
    (( total += gone ))
done
echo "$total"
