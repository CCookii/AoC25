#!/bin/bash
tiles=()
xs=() ys=()
while IFS=',' read -r x y; do
    xs+=("$x") ys+=("$y")
    tiles+=("$x,$y")
done < "input.txt"

IFS=' ' read -r -a xs <<< "$( echo "${xs[*]}" | tr ' ' '\n' | sort -nu | paste -sd ' ' )"
IFS=' ' read -r -a ys <<< "$( echo "${ys[*]}" | tr ' ' '\n' | sort -nu | paste -sd ' ' )"

compress() {
    local x="${1%,*}" y="${1#*,}"
    local i=0 j=0
    while (( i < ${#xs[@]} && xs[i] < x )); do (( i++ )); done
    while (( j < ${#ys[@]} && ys[j] < y )); do (( j++ )); done
    echo -n "$(( ${xs[i]:-"-1"} == x ? 2 * i : 2 * i - 1 ))"
    echo ",$(( ${ys[j]:-"-1"} == y ? 2 * j : 2 * j - 1 ))"
}

declare -A grid=()

sorted() {
    local min=$(( $1 < $2 ? $1 : $2 ))
    seq "$min" "$(( $1 + $2 - min ))"
}

connect() {
    local x1="${1%,*}" y1="${1#*,}"
    local x2="${2%,*}" y2="${2#*,}"
    for nx in $( sorted "$x1" "$x2" ); do
        for ny in $( sorted "$y1" "$y2" ); do
            grid[$nx,$ny]=1
        done
    done
}

draw_tiles() {
    for (( y = 0; y < 2 * ${#ys[@]} - 1; y++ )); do
        for (( x = 0; x < 2 * ${#xs[@]} - 1; x++ )); do
            echo -n "${grid[$x,$y]:-.}"
        done
        echo ""
    done
}

for (( i=${#tiles[@]}-1; i >= 0; i-- )); do
    connect "$(compress "${tiles[$i]}")" "$(compress "${tiles[$((i-1))]}")"
done

for tile in "${tiles[@]}"; do
    grid[$( compress "$tile" )]=2
done


floodfill() {
    declare -A q=( ["$1"]=1 )
    while (( ${#q[@]} )); do
        echo -ne "${#q[@]}\r"
        local p=${!q[@]}
        p=${p%% *}
        unset "q[$p]"
        (( ${grid[$p]:-0} == 0 )) || continue
        grid[$p]=1
        local x="${p%,*}" y="${p#*,}"
        for pn in "$x,$(( y + 1 ))" "$x,$(( y - 1 ))" "$(( x - 1 )),$y" "$(( x + 1 )),$y"; do
            (( 0 <= ${pn%,*} && ${pn%,*} <= 2 * ${#xs[@]} && 0 <= ${pn#*,} && ${pn#*,} <= 2 * ${#ys[@]} )) || continue
            (( ${grid[$pn]:-0} == 0 && ${q[$pn]:-0} == 0 )) || continue
            q[$pn]=1
        done
    done
}


draw_tiles > "visual.txt"

IFS=',' read -r x y <<< "$(compress "${tiles[0]}")"
floodfill "$((x-1)),$((y+1))"

draw_tiles > "visual.txt"

stiles="$( sort -t',' -k1,1n -k2,2n "input.txt" )"
maxsize=0
while IFS=',' read -r x1 y1; do
    pc="$( compress "$x1,$y1" )"
    while IFS=',' read -r x2 y2; do
        (( x1 <= x2 )) || break
        b=$(( x2 - x1 ))
        h=$(( y2 - y1 ))
        size=$(( ( b + 1 ) * ( ${h#-} + 1 ) ))
        if (( size > maxsize )); then
            qc="$( compress "$x2,$y2" )"
            pcx=${pc%,*} qcx=${qc%,*}
            pcy=${pc#*,} qcy=${qc#*,}
            for (( x=pcx; x <= qcx; x++ )); do
                (( ${grid[$x,$pcy]:-0} != 0 && ${grid[$x,$qcy]:-0} != 0 )) || continue 2
            done
            for y in $( sorted "$pcy" "$qcy" ); do
                (( ${grid[$pcx,$y]:-0} != 0 && ${grid[$qcx,$y]:-0} != 0 )) || continue 2
            done
            maxsize=$size
        fi
    done <<< "$( tac <<< "$stiles" )"
done <<< "$stiles"

echo "$maxsize"
