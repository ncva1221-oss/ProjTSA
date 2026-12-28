#!/bin/bash

# comprimento default 16
comprimento=${1:-16}

# validar se é numero
if [[ ! "$comprimento" =~ ^[1-9][0-9]{0,2}$ ]]; then
    echo "Indica um numero inteiro entre 8 e 128." >&2
    exit 1
fi

# tem de estar entre 8 e 128
if [ "$comprimento" -lt 8 ] || [ "$comprimento" -gt 128 ]; then
    echo "O comprimento tem de estar entre 8 e 128." >&2
    exit 1
fi

# tipos default
tipos=${2:-mMn}

# so pode ter 2 args e tipos m/M/n/s
if [ "$#" -gt 2 ] || [[ ! "$tipos" =~ ^[mMns]+$ ]]; then
    echo "Uso: bash script1.sh [comprimento] [tipos]" >&2
    echo "m=minusculas, M=maiusculas, n=numeros, s=simbolos" >&2
    exit 1
fi

# construir o alfabeto com os tipos escolhidos
alfabeto=''
[[ "$tipos" =~ m ]] && alfabeto="${alfabeto}abcdefghijklmnopqrstuvwxyz"
[[ "$tipos" =~ M ]] && alfabeto="${alfabeto}ABCDEFGHIJKLMNOPQRSTUVWXYZ"
[[ "$tipos" =~ n ]] && alfabeto="${alfabeto}0123456789"
[[ "$tipos" =~ s ]] && alfabeto="$alfabeto"'@#$%&*+=?_'

password=''

# ciclo para gerar ate ter o tamanho pedido
while [ "${#password}" -lt "$comprimento" ]; do
    # sortear posicao no alfabeto
    posicao=$(shuf -i 1-"${#alfabeto}" -n 1) || exit 1
    # ir buscar o caractere
    caractere=$(echo "$posicao $alfabeto" | awk '{print substr($2, $1, 1)}') || exit 1

    if [ -z "$caractere" ]; then
        echo "Nao foi possivel gerar a password."
        exit 1
    fi

    password="$password$caractere"
done

echo "$password"
