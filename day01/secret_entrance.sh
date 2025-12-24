#!/bin/bash

ptr=50
pwd=0
while IFS= read -r line; do
    dir="${line::1}"
    amt="${line:1}"
    echo -n "($ptr => "
    case "$dir" in
        R)
            ptr=$(( ptr + amt ))
            ;;
        L)
            if (( ptr == 0 )); then (( pwd -= 1 )); fi
            ptr=$(( ptr - amt ))
            ;;
    esac
    if (( ptr >= 100 )); then
        (( pwd += ptr / 100 ))
        (( ptr %= 100 ))
    elif (( ptr <= 0 )); then
        (( pwd += (-ptr / 100) + 1 ))
        (( ptr = (100 - ( -ptr % 100 )) % 100 ))
    fi
    echo "$ptr): $line; $pwd"
done < "input.txt"
echo "$pwd"
