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

# 3) Separar prefixo e sufixo 
prefixo=$(echo "$hash" | cut -c1-5)
sufixo=$(echo "$hash" | cut -c6-)

# 4) Consultar a API 
resposta=$(curl -s --max-time 15 "https://api.pwnedpasswords.com/range/$prefixo")
if [ -z "$resposta" ]; then
    echo "ERRO: Não foi possível consultar a API." >&2
    exit 2
fi
