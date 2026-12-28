#!/bin/bash

# caminhos e config
SCRIPT1="./script1.sh"
SCRIPT2="./script2.sh"
UTILIZADORES_DIR="./.utilizadores"
MAX_UTILIZADORES=4

mkdir -p "$UTILIZADORES_DIR"

# menu do comprimento
escolher_comprimento() {
    echo >&2
    echo "Escolhe o comprimento:" >&2
    echo "  1) 8 caracteres" >&2
    echo "  2) 12 caracteres" >&2
    echo "  3) 16 caracteres (recomendado)" >&2
    echo "  4) 24 caracteres" >&2
    echo "  5) Outro (escrever)" >&2
    read -p "Opcao: " opcao

    case "$opcao" in
        1) echo 8 ;;
        2) echo 12 ;;
        3) echo 16 ;;
        4) echo 24 ;;
        5)
            read -p "Comprimento (8-128): " c
            if [[ ! "$c" =~ ^[0-9]+$ ]]; then
                echo "ERRO: o comprimento tem de ser um numero." >&2
                echo 16
            elif [ "$c" -lt 8 ] || [ "$c" -gt 128 ]; then
                echo "ERRO: o comprimento tem de estar entre 8 e 128." >&2
                echo 16
            else
                echo "$c"
            fi
            ;;
        *) echo 16 ;;
    esac
}

# menu dos tipos
escolher_tipos() {
    echo >&2
    echo "Escolhe os tipos de caracteres:" >&2
    echo "  1) So minusculas (a-z)" >&2
    echo "  2) So numeros (0-9)" >&2
    echo "  3) Letras + numeros (mMn)" >&2
    echo "  4) Tudo: letras + numeros + simbolos (mMns)" >&2
    read -p "Opcao: " opcao

    case "$opcao" in
        1) echo "m" ;;
        2) echo "n" ;;
        3) echo "mMn" ;;
        4) echo "mMns" ;;
        *) echo "mMn" ;;
    esac
}

# guardar no historico (encriptado)
registar_historico() {
    local user="$1"
    local comprimento="$2"
    local resultado="$3"
    local descricao="$4"
    local mestre="$5"
    local password="$6"

    local hist="$UTILIZADORES_DIR/$user.historico.enc"
    local tmp="$UTILIZADORES_DIR/.historico.tmp"
    local momento linha

    momento=$(date '+%F %T')
    linha="$momento | comprimento=$comprimento | resultado=$resultado | descricao=$descricao | password=$password"

    if [ -f "$hist" ]; then
        openssl enc -aes-256-cbc -d -in "$hist" -out "$tmp" -pass pass:"$mestre" 2>/dev/null
        echo "$linha" >> "$tmp"
        openssl enc -aes-256-cbc -salt -in "$tmp" -out "$hist" -pass pass:"$mestre" 2>/dev/null
        rm "$tmp"
    else
        echo "$linha" > "$tmp"
        openssl enc -aes-256-cbc -salt -in "$tmp" -out "$hist" -pass pass:"$mestre" 2>/dev/null
        rm "$tmp"
    fi
}

# ver historico
ver_historico() {
    local user="$1"
    local mestre="$2"
    local hist="$UTILIZADORES_DIR/$user.historico.enc"

    if [ ! -f "$hist" ]; then
        echo "Nao ha historico para mostrar."
        return
    fi

    echo
    echo "===== HISTORICO (ofuscado) ====="
    cat "$hist"
    echo
    echo "================================"

    read -p "Desencriptar? (s/n): " resposta

    if [ "$resposta" = "s" ]; then
        read -sp "Password mestre: " mestre2
        echo
        if openssl enc -aes-256-cbc -d -in "$hist" -out /dev/null -pass pass:"$mestre2" 2>/dev/null; then
            echo
            echo "===== HISTORICO (desencriptado) ====="
            openssl enc -aes-256-cbc -d -in "$hist" -pass pass:"$mestre2" 2>/dev/null
            echo
        else
            echo "ERRO: password mestre incorreta."
        fi
    fi
}

# gerar + verificar
gerar_e_verificar() {
    local guardar="$1"
    local user="$2"
    local mestre="$3"

    comprimento=$(escolher_comprimento)
    tipos=$(escolher_tipos)

    read -p "Descricao (onde vai usar?): " descricao

    password=$(bash "$SCRIPT1" "$comprimento" "$tipos")
    if [ -z "$password" ]; then
        echo "ERRO: Nao foi possivel gerar a password."
        return 1
    fi

    printf '%s\n' "$password" | bash "$SCRIPT2"
    codigo=$?

    if [ "$codigo" -eq 0 ]; then
        if [ "$guardar" = "sim" ]; then
            registar_historico "$user" "$comprimento" "nao_encontrada" "$descricao" "$mestre" "$password"
        fi
        echo
        echo "Password: $password"
        echo "Comprimento: ${#password}"
        echo "Descricao: $descricao"
    else
        if [ "$guardar" = "sim" ]; then
            registar_historico "$user" "$comprimento" "encontrada" "$descricao" "$mestre" "$password"
        fi
    fi
}

# contar utilizadores
contar_utilizadores() {
    ls "$UTILIZADORES_DIR"/*.hash 2>/dev/null | wc -l
}

# criar utilizador
criar_utilizador() {
    echo
    echo "===== MODO SEGURO ====="
    echo "Nao existe utilizador. Vamos criar um."
    echo

    local total
    total=$(contar_utilizadores)

    if [ "$total" -ge "$MAX_UTILIZADORES" ]; then
        echo "ERRO: limite de $MAX_UTILIZADORES utilizadores atingido."
        return 1
    fi

    read -p "Nome de utilizador: " user
    if [ -z "$user" ]; then
        echo "ERRO: o utilizador nao pode ser vazio."
        return 1
    fi

    if [ -f "$UTILIZADORES_DIR/$user.hash" ]; then
        echo "ERRO: utilizador ja existe."
        return 1
    fi

    read -sp "Password: " pass1
    echo
    read -sp "Confirmar password: " pass2
    echo

    if [ "$pass1" != "$pass2" ]; then
        echo "ERRO: as passwords nao coincidem."
        return 1
    fi

    if [ -z "$pass1" ]; then
        echo "ERRO: a password nao pode ser vazia."
        return 1
    fi

    echo "$pass1" | sha1sum | awk '{print $1}' > "$UTILIZADORES_DIR/$user.hash"

    echo "Utilizador '$user' criado com sucesso!"
    return 0
}

# login
login() {
    echo
    echo "===== MODO SEGURO ====="

    read -p "Nome de utilizador: " user
    read -sp "Password: " pass
    echo

    local hash_guardado
    local hash_introduzido

    if [ ! -f "$UTILIZADORES_DIR/$user.hash" ]; then
        echo "ERRO: utilizador nao existe."
        return 1
    fi

    hash_guardado=$(cat "$UTILIZADORES_DIR/$user.hash")
    hash_introduzido=$(echo "$pass" | sha1sum | awk '{print $1}')

    if [ "$hash_introduzido" = "$hash_guardado" ]; then
        echo "Login com sucesso!"
        USER="$user"
        PASS="$pass"
        return 0
    else
        echo "ERRO: password incorreta."
        return 1
    fi
}

# modo normal (sem historico)
modo_normal() {
    echo
    echo "===== MODO NORMAL (sem historico) ====="
    gerar_e_verificar "nao" "" ""
    echo
    read -p "Enter para voltar ao menu..."
}

# modo seguro (login + historico)
modo_seguro() {
    local total
    total=$(contar_utilizadores)

    if [ "$total" -eq 0 ]; then
        if ! criar_utilizador; then
            return
        fi
    fi

    if ! login; then
        return
    fi

    while true; do
        echo
        echo "===== MODO SEGURO (autenticado como $USER) ====="
        echo "1) Gerar password (guarda no historico)"
        echo "2) Ver historico"
        echo "3) Sair do modo seguro"
        read -p "Opcao: " opcao

        case "$opcao" in
            1) gerar_e_verificar "sim" "$USER" "$PASS" ;;
            2) ver_historico "$USER" "$PASS" ;;
            3) echo "A sair do modo seguro..."; break ;;
            *) echo "Opcao invalida." ;;
        esac
    done
}

# menu principal
while true; do
    echo
    echo "===== GERADOR DE PASSWORDS SEGURAS ====="
    echo "1) Modo Normal (nao guarda historico)"
    echo "2) Modo Seguro (com historico encriptado)"
    echo "3) Sair"
    read -p "Opcao: " opcao

    case "$opcao" in
        1) modo_normal ;;
        2) modo_seguro ;;
        3) echo "Ate logo!"; break ;;
        *) echo "Opcao invalida." ;;
    esac
done
