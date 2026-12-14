#!/bin/bash

comprimento=${1:-16}

if [[ ! "$comprimento" =~ ^[1-9][0-9]{0,2}$ ]]; then
    echo "Indica um número inteiro entre 8 e 128." >&2
    exit 1
fi

if [ "$comprimento" -lt 8 ] || [ "$comprimento" -gt 128 ]; then
    echo "O comprimento tem de estar entre 8 e 128." >&2
    exit 1
fi

tipos=${2:-mMn}

if [ "$#" -gt 2 ] || [[ ! "$tipos" =~ ^[mMns]+$ ]]; then
    echo "Uso: bash script1.sh [comprimento] [tipos]" >&2
    echo "m=minúsculas, M=maiúsculas, n=números, s=símbolos" >&2
    exit 1
fi

alfabeto=''
[[ "$tipos" =~ m ]] && alfabeto="${alfabeto}abcdefghijklmnopqrstuvwxyz"
[[ "$tipos" =~ M ]] && alfabeto="${alfabeto}ABCDEFGHIJKLMNOPQRSTUVWXYZ"
[[ "$tipos" =~ n ]] && alfabeto="${alfabeto}0123456789"
[[ "$tipos" =~ s ]] && alfabeto="$alfabeto"'@#$%&*+=?_'

password=''

while [ "${#password}" -lt "$comprimento" ]; do
    posicao=$(shuf -i 1-"${#alfabeto}" -n 1) || exit 1
    caractere=$(echo "$posicao $alfabeto" | awk '{print substr($2, $1, 1)}') || exit 1

    if [ -z "$caractere" ]; then
        echo "Não foi possível gerar a password."
        exit 1
    fi

    password="$password$caractere"
done

echo "$password"