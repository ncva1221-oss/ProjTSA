#!/bin/bash

SCRIPT1="./script1.sh"
SCRIPT2="./script2.sh"

escolher_comprimento() {
    echo
    echo "Escolhe o comprimento:"
    echo "  1) 8 caracteres"
    echo "  2) 12 caracteres"
    echo "  3) 16 caracteres (recomendado)"
    echo "  4) 24 caracteres"
    echo "  5) Outro (escrever)"
    read -p "Opção: " opcao

    case "$opcao" in
        1) echo 8 ;;
        2) echo 12 ;;
        3) echo 16 ;;
        4) echo 24 ;;
        5)
            read -p "Comprimento (8-128): " c
            echo "$c"
            ;;
        *) echo 16 ;;
    esac
}

escolher_tipos() {
    echo
    echo "Escolhe os tipos de caracteres:"
    echo "  1) Só minúsculas (a-z)"
    echo "  2) Só números (0-9)"
    echo "  3) Letras + números (mMn)"
    echo "  4) Tudo: letras + números + símbolos (mMns)"
    read -p "Opção: " opcao

    case "$opcao" in
        1) echo "m" ;;
        2) echo "n" ;;
        3) echo "mMn" ;;
        4) echo "mMns" ;;
        *) echo "mMn" ;;
    esac
}

gerar_e_verificar() {
    comprimento=$(escolher_comprimento)
    tipos=$(escolher_tipos)

    password=$(bash "$SCRIPT1" "$comprimento" "$tipos")
    if [ -z "$password" ]; then
        echo "ERRO: Nao foi possivel gerar a password."
        return 1
    fi

    printf '%s\n' "$password" | bash "$SCRIPT2"
    codigo=$?

    echo
    if [ "$codigo" -eq 0 ]; then
        echo "Password: $password"
        echo "Comprimento: ${#password}"
    fi
}

while true; do
    echo
    echo "===== GERADOR DE PASSWORDS SEGURAS ====="
    echo "1) Gerar password"
    echo "2) Sair"
    read -p "Opcao: " opcao

    case "$opcao" in
        1) gerar_e_verificar ;;
        2) echo "Ate logo!"; break ;;
        *) echo "Opcao invalida." ;;
    esac
done
