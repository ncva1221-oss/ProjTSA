#!/bin/bash

# ler a password da entrada
read -r password
if [ -z "$password" ]; then
    echo "ERRO: O verificador precisa de receber uma password." >&2
    exit 2
fi

# calcular sha1 em maiusculas
hash=$(printf '%s' "$password" | sha1sum | awk '{print toupper($1)}')
if [ -z "$hash" ]; then
    echo "ERRO: Nao foi possivel calcular o hash." >&2
    exit 2
fi

# separar em prefixo (5) e sufixo (resto)
prefixo=$(echo "$hash" | cut -c1-5)
sufixo=$(echo "$hash" | cut -c6-)

# consultar a api (k-anonymity, so o prefixo sai)
resposta=$(curl -s --max-time 15 "https://api.pwnedpasswords.com/range/$prefixo")
if [ -z "$resposta" ]; then
    echo "ERRO: Nao foi possivel consultar a API." >&2
    exit 2
fi

# procurar o sufixo na resposta
linha=$(printf '%s\n' "$resposta" | grep -i "^${sufixo}:")

if [ -n "$linha" ]; then
    # extrair a contagem
    contagem=$(echo "$linha" | cut -d':' -f2 | sed 's/\r$//')
    echo "ATENCAO: esta password apareceu $contagem vezes em fugas de dados."
    echo "NAO a uses. Gera outra."
    exit 1
else
    echo "Esta password NAO foi encontrada em fugas de dados conhecidas."
    exit 0
fi
