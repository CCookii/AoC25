#!/bin/bash

set -u -o pipefail #-o noclobber

tmp=("$(mktemp)" "$(mktemp)")
trap 'rm "${tmp[@]}"' EXIT INT TERM

i=0
while IFS= read -r line; do
    if [[ $line =~ [*+] ]]; then
        line=$( echo "$line" | perl -pe 's/([*+])(\s*)\s\s/$1 x (length($2) + 1) . "  "/gei' )
        line="${line::-1}"
    fi
    echo "$line" | fold -w1 | paste -d' ' "${tmp[$i]}" - | tr -d ' ' > "${tmp[$(( 1 - i ))]}"
    (( i = 1 - i ))
done < "input.txt"
answer=$(sed -E 's/^$/)+(/' "${tmp[$i]}")
echo "($answer)" | paste -sd' ' | bc

# PART 1
# read -r -a ops <<< "$( tail -n1 input.txt )"

# exec 3< "input.txt"

# read -r -a vals 0<&3

# while read -r -a line 0<&3; do
#     if [[ ${line[0]} =~ [*+] ]]; then break; fi
#     for (( i = 0; i < ${#vals[@]}; i++ )); do
#         vals[i]=$( echo "${vals[$i]}${ops[$i]}${line[$i]}" | bc )
#     done
# done
# IFS='+'
# echo "${vals[*]}" | bc