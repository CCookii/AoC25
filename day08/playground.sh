#!/bin/bash

set -u -o pipefail

distsq() {
    IFS=',' read -r -a vec1 <<< "$1"
    IFS=',' read -r -a vec2 <<< "$2"
    echo "$(( (vec1[0] - vec2[0])**2 + (vec1[1] - vec2[1])**2 + (vec1[2] - vec2[2])**2 ))"
}

declare -A circuits=()
next=0
pair=("0" "0")
while ! ( (( ${#circuits[@]} == 1000 )) && echo "${circuits[*]}" | grep -Eq '^([0-9]+)( \1)*$' ) && IFS=';' read -r -a pair; do
    circ=("${circuits[${pair[0]}]:-$next}" "${circuits[${pair[1]}]:-$next}")
    circuits[${pair[0]}]=${circ[0]}
    circuits[${pair[1]}]=${circ[0]}
    (( circ[0] == next )) && (( next++ ))
    (( circ[0] == circ[1] )) && continue
    for key in "${!circuits[@]}"; do
        if (( ${circuits[$key]} == circ[1] )); then
            circuits[$key]=${circ[0]}
        fi
    done
done < "sorted.txt"

echo $(( $( cut -d',' -f1 <<< "${pair[0]}" ) * $( cut -d',' -f1 <<< "${pair[1]}" ) ))



# points=($(< "test.txt"))

# echo -n "" > "tdists.txt"

# for (( i = 0; i < ${#points[@]}; i++ )); do
#     if (( i % 100 == 0)); then echo -n "="; fi
#     for (( j = i + 1; j < ${#points[@]}; j++ )); do
#         echo "${points[$i]};${points[$j]};$( distsq "${points[$i]}" "${points[$j]}" )" >> "tdists.txt"
#     done
# done

# tmp=$(mktemp)
# trap 'rm "$tmp"' EXIT INT TERM

# sort -t';' -k3,3n "tdists.txt" >> "$tmp"
# cp "$tmp" "tsorted.txt"

