#!/bin/bash

# 1) Ler a password da entrada padrão
read -r password
if [ -z "$password" ]; then
    echo "ERRO: O verificador precisa de receber uma password." >&2
    exit 2
fi

# 2) Calcular o SHA-1
hash=$(printf '%s' "$password" | sha1sum | awk '{print toupper($1)}')
if [ -z "$hash" ]; then
    echo "ERRO: Não foi possível calcular o hash." >&2
    exit 2
fi
