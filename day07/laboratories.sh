#!/bin/bash

set -u -o pipefail
export BC_LINE_LENGTH=0

exec 3<<< "$(sed -E 's/S/1/g;s/\./0/g;s/\^/1/g' "input.txt")"

IFS= read -r beams 0<&3
zeros=$( tr '1' '0' <<< "$beams")
export zeros
zerovec=($(echo "$zeros" | fold -w1 | paste -sd' '))
timelines=($(echo "$beams" | fold -w1 | paste -sd' '))

band() {
    str1="${zeros::32}$1"
    str2="${zeros::32}$2"
    res=''
    for (( i = -32; i >= -${#str1}; i -= 32 )); do 
        step="$zeros$( echo "obase=2;$(( 2#${str1:i:32} & 2#${str2:i:32} ))" | bc )"
        step=${step: -32}
        res="$step$res"
    done
    echo "${res: -$(( ${#str1} - 32 ))}"
}

bor() {
    str1="${zeros::32}$1"
    str2="${zeros::32}$2"
    res=''
    for (( i = -32; i >= -${#str1}; i -= 32 )); do 
        step="$zeros$( echo "obase=2;$(( 2#${str1:i:32} | 2#${str2:i:32} ))" | bc )"
        step=${step: -32}
        res="$step$res"
    done
    echo "${res: -$(( ${#str1} - 32 ))}"
}

bxor() {
    str1="${zeros::32}$1"
    str2="${zeros::32}$2"
    res=''
    for (( i = -32; i >= -${#str1}; i -= 32 )); do 
        step="$zeros$( echo "obase=2;$(( 2#${str1:i:32} ^ 2#${str2:i:32} ))" | bc )"
        step=${step: -32}
        res="$step$res"
    done
    echo "${res: -$(( ${#str1} - 32 ))}"
}

lshift() {
    res="$zeros$(echo "ibase=2;obase=2;$1 * 2" | bc)"
    echo "${res: -${#zeros}}"
}

rshift() {
    res="$zeros$(echo "ibase=2;obase=2;$1 / 2" | bc)"
    echo "${res: -${#zeros}}"
}

while IFS= read -r line 0<&3; do
    hits=$( echo "$line" | tr -dc '1' | wc -m )
    next=("${zerovec[@]}")
    if ((hits == 0)); then continue; fi
    for (( i = 0; i < ${#line}; i++ )); do
        if (( ${line:i:1} == 0 )); then 
            (( next[i] += timelines[i] ))
            continue
        fi
        if (( i > 0 )); then
            (( next[i-1] += timelines[i] ))
        fi
        if (( i < ${#line} - 1 )); then
            (( next[i+1] += timelines[i] ))
        fi
    done
    timelines=(${next[@]})
done
IFS='+' 
echo "${timelines[*]}" | bc

unset BC_LINE_LENGTH zeros

