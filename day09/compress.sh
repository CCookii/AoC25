#!/bin/bash

set -u -o pipefail

hsorted="$( sort -t',' -k1,1n -k2,2n "test.txt" )"
vsorted="$( sort -t',' -k2,2n -k1,1n "test.txt" )"

declare -A yranges=()
declare -A xranges=()
xq=() yq=()

xs=( $( echo "$hsorted" | cut -d',' -f1 | uniq ) )
ys=( $( echo "$vsorted" | cut -d',' -f2 | uniq ) )

compress() {
    local x="${1%,*}" y="${1#*,}"
    local i=0 j=0
    while (( i < ${#xs[@]} && x > xs[i] )); do (( i++ )); done
    echo -n "$(( i < ${#xs[@]} && x == xs[i] ? 2 * i : 2 * i - 1 ))"
    while (( j < ${#ys[@]} && y > ys[j] )); do (( j++ )); done
    echo ",$(( j < ${#ys[@]} && y == ys[j] ? 2 * j : 2 * j - 1 ))"
}

redtiles=()
while IFS= read -r p; do
    redtiles+=("$(compress "$p")")
done < "test.txt"

grid=()
for (( y = 0; y < 2 * ${#ys[@]} - 1; y++ )); do
    grid+=( "$( printf "%0$(( 2 * ${#xs[@]} - 1 ))d" 0 )" )
done

for (( i = ${#redtiles[@]} - 1; i >= 0; i-- )); do
    tile1="${redtiles[$i]}"
    tile2="${redtiles[$((i-1))]}"
    x1="${tile1%,*}" y1="${tile1#*,}"
    x2="${tile2%,*}" y2="${tile2#*,}"
    minx=$(( x1 < x2 ? x1 : x2 )) maxx=$(( x1 + x2 - minx ))
    miny=$(( y1 < y2 ? y1 : y2 )) maxy=$(( y1 + y2 - miny ))
    for (( y = miny; y <= maxy; y++ )); do
        row=${grid[y]}
        for (( x = minx; x <= maxx; x++ )); do
            row="${row::x}1${row:$((x+1))}"
        done
        grid[y]="$row"
    done
done

for (( y = 0; y < 2 * ${#ys[@]} - 1; y++ )); do
    row=${grid[y]}
    nrow="$(echo "$row" | perl -pe 's/(^|0)(10*1)(0|$)/$1 . "1" x length($2) . $3/ge' )"
    [[ row != nrow ]] && changed=1
    grid[y]="$nrow"
done

for row in "${grid[@]}"; do
    echo "$row"
done

exit 0

addpointy() {
    local px="${1%,*}" py="${1#*,}"
    local range=${xranges[$py]:-"$px,$px"}
    local min=${range%,*} max=${range#*,}

    min=$(( px < min ? px : min ))
    max=$(( px > max ? px : max ))
    if [[ ${xranges[$py]:-""} != "$min,$max" ]] && ! grep -Eq "\<$py\>" <<< "${yq[*]}"; then
        yq=("$py" "${yq[@]}")
    fi
    xranges[$py]="$min,$max"
}

addpointx() {
    local px="${1%,*}" py="${1#*,}"
    local range=${yranges[$px]:-"$py,$py"}
    local min=${range%,*} max=${range#*,}

    min=$(( py < min ? py : min ))
    max=$(( py > max ? py : max ))
    if [[ ${yranges[$px]:-""} != "$min,$max" ]] && ! grep -Eq "\<$px\>" <<< "${xq[*]}" ; then
        xq=("$px" "${xq[@]}")
    fi
    yranges[$px]="$min,$max"
}

for p in "${redtiles[@]}"; do
    addpointx "$p" 
    addpointy "$p" 
done

print_ranges() {
    for y in "${!xranges[@]}"; do
        echo "$y: ${xranges[$y]}"
    done
    echo "========"
}

inside() {
    local px="${1%,*}" py="${1#*,}"
    local range=${xranges[$py]:-"1,0"}
    local min=${range%,*} max=${range#*,}
    return $(( min <= px && px <= max ? 0 : 1 ))
}

draw_tiles() {
    for (( y = -1; y <= ${#ys[@]}; y++ )); do
        for (( x = -1; x <= ${#xs[@]}; x++ )); do
            if grep -Eq "\<$x,$y\>" <<< "${redtiles[*]}"; then
                echo -n "#"
            elif inside "$x,$y"; then
                echo -n "X"
            else
                echo -n "."
            fi
        done
        echo ""
    done
}

while (( ${#xq[@]} || ${#yq[@]} )); do
    while (( ${#xq[@]} )); do
        x="${xq[-1]}"
        unset 'xq[-1]'
        min=${yranges[$x]%,*} max=${yranges[$x]#*,}
        for y in $( seq "$min" "$max" ); do
            addpointy "$x,$y"
        done
    done
    while (( ${#yq[@]} )); do
        y="${yq[-1]}"
        unset 'yq[-1]'
        min=${xranges[$y]%,*} max=${xranges[$y]#*,}
        for x in $( seq "$min" "$max" ); do
            addpointx "$x,$y"
        done
    done
done

draw_tiles # > "visual.txt"


maxsize=0
while IFS=',' read -r x1 y1; do
    while IFS=',' read -r x2 y2; do
        (( x1 > x2 )) && break
        b=$(( x1 - x2 ))
        h=$(( y1 - y2 ))
        size=$(( (${b#-} + 1) * (${h#-} + 1) ))
        size=${size#-}
        (( size < 0 )) && echo "failure"
        if (( size > maxsize )) && inside "$(compress "$x1,$y2")" && inside "$(compress "$x2,$y1")"; then
            (( maxsize = size ))
            echo "updating maxsize to $maxsize with $x1,$y1 $x2,$y2" 
        fi
    done <<< "$(tac <<< "$hsorted")"
done <<< "$hsorted"

echo "$maxsize"