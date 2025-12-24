#!/bin/bash

IFS= read -r line < "input.txt"
ranges=$( echo "$line" | tr ',' '\n' | sort -t'-' -k1,1n -k2,2n )

half() {
    num="$1"
    len="$2"
    halfI=${num:0:$(( ${#num} / len ))}
    if (( ${#num} % len != 0 )); then
        halfI=$( tr '0-9' '9' <<< "$halfI")
    fi
    halfI=${halfI:-1}
    echo "$halfI"
}

repeat() {
    str="$1"
    amt="$2"
    out=''
    for (( c=0; c < amt; c++ )); do 
        out="$out$str"
    done
    echo "$out"
}

declare -a ids=()
for range in $ranges; do
    min=$( echo "$range" | cut -d'-' -f1 )
    max=$( echo "$range" | cut -d'-' -f2 )
    for (( len=2; len <= ${#max}; len++ )); do
        minI=$(half "$min" "$len") 
        maxI=$(half "$max" "$len")
        if (( $( repeat "$minI" "$len" ) < min )); then (( minI++ )); fi
        if (( $( repeat "$maxI" "$len" ) > max )); then (( maxI-- )); fi
        for (( i=minI; i <= maxI; i++ )); do
            ids+=("$(repeat "$i" "$len")")
        done
    done
done
echo "${ids[*]}" | tr ' ' '\n' | sort -nu | paste -sd'+' | bc

