#!/bin/bash

# 1) Ler a password da entrada padrão
read -r password
if [ -z "$password" ]; then
    echo "ERRO: O verificador precisa de receber uma password." >&2
    exit 2
fi
