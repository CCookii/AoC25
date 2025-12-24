#!/bin/bash

set -u -o pipefail

atoi() {
    echo "ibase=2;$1" | bc
}

settile() {
    local i=${#tiles[@]}
    for row in "${tile[@]}"; do
        tiles[i]+="$( atoi "$row" ) "
    done
}

ror() {
    for c in {0..2}; do
        tile[c]=""
    done
    for row; do
        for c in {0..2}; do
            tile[c]="${row:c:1}${tile[$c]:-""}"
        done
    done
    return 0
}

parseTile() {
    ror "${tile[@]}" && settile
    ror "${tile[@]}" && settile
    ror "${tile[@]}" && settile
    ror "${tile[@]}" && settile
    for r in {0..2}; do
        tile[r]="$( echo "${tile[$r]}" | rev )"
    done
    ror "${tile[@]}" && settile
    ror "${tile[@]}" && settile
    ror "${tile[@]}" && settile
    ror "${tile[@]}" && settile
}

exec 3< test.txt
tiles=()
for i in {0..5}; do
    read -r _ 0<&3
    tile=()
    for _ in {0..2}; do
        IFS=' ' read -r line 0<&3
        tile+=( "$(echo "$line" | tr '#.' '10')" )
    done
    parseTile
    read -r _ 0<&3
done

canplace() {
    local n="$1" x="$2" y="$3"
    for row in ${tiles[$n]}; do
        (( ( grid[y++] & ( row << x ) ) == 0 )) || return 1
    done
    return 0
}

placetile() {
    local n="$1" x="$2" y="$3"
    for row in ${tiles[$n]}; do
        (( grid[y++] ^= ( row << x ) ))
    done
    return 0
}

zeros="0000000000000000000000000000000000000000000000000000000000000000"

drawgrid() {
    echo "x: $x; y: $y" >> visual.txt
    for row in "${grid[@]}"; do
        line="$zeros$( echo "obase=2;$row" | bc )"
        echo "${line:(-w)}" >> visual.txt
    done
    echo "" >> visual.txt
}

excludes=( "$(( 8*2 + 2 ))" "$(( 8*2 + 3 ))" "$(( 8*2 + 4 ))" "$(( 8*2 + 5 ))" "$(( 8*2 + 6 ))" "$(( 8*2 + 7 ))" "$(( 8*3 + 4 ))" "$(( 8*3 + 5 ))" "$(( 8*3 + 6 ))" "$(( 8*3 + 7 ))" "$(( 8*4 + 4 ))" "$(( 8*4 + 5 ))" "$(( 8*4 + 6 ))" "$(( 8*4 + 7 ))" "$(( 8*5 + 2 ))" "$(( 8*5 + 3 ))" "$(( 8*5 + 4 ))" "$(( 8*5 + 5 ))" "$(( 8*5 + 6 ))" "$(( 8*5 + 7 ))" )

findtiling() {
    local x="$1" y="$2"
    local t=0 st=0
    [[ "${target[*]}" =~ [1-9] ]] || return 0
    (( y < h - 2 )) || return 1
    for (( t=0; t <= 5; t++ )); do
        (( target[t] != 0 )) || continue
        for st in {0..7}; do
            grep -Eq "\<$(( 8 * t + st ))\>" <<< "${excludes[*]}" && continue
            canplace $(( 8 * t + st )) "$x" "$y" || continue
            (( target[t]-- ))
            placetile $(( 8 * t + st )) "$x" "$y"
            # echo "tile $t:$st" >> visual.txt
            # drawgrid "$x" "$y"
            findtiling $(( (x + 1) % ( w - 2 ) )) $(( y + ( ( x + 1 ) / ( w - 2 ) ) )) && return 0
            placetile $(( 8 * t + st )) "$x" "$y"
            (( target[t]++ ))
        done
    done
    findtiling $(( (x + 1) % ( w - 2 ) )) $(( y + ( ( x + 1 ) / ( w - 2 ) ) )) && return 0
    return 1
}

echo -n "" > visual.txt

total=0
while IFS=': ' read -r size amt 0<&3; do
    IFS='x' read -r w h <<< "$size"
    grid=()
    for (( i=0; i < h; i++ )); do grid+=("0"); done
    IFS=' ' read -r -a target <<< "$amt"
    findtiling 0 0 && echo "found tiling" && (( total++ )) 
done

echo "$total"
