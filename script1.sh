#!/bin/bash

comprimento=16
alfabeto='abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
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