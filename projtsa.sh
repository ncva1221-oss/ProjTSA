SCRIPT1="./script1.sh"
SCRIPT2="./script2.sh"

# Função: gerar e verificar uma password

gerar_e_verificar() {
    # 1) Pedir o comprimento
    read -p "Comprimento (8-128, default 16): " comprimento
    [ -z "$comprimento" ] && comprimento=16

    # 2) Pedir os tipos
    read -p "Tipos (m=minúsculas M=maiúsculas n=números s=símbolos, default mMn): " tipos
    [ -z "$tipos" ] && tipos="mMn"

    # 3) Gerar a password com o script1.sh
    password=$(bash "$SCRIPT1" "$comprimento" "$tipos")
    if [ -z "$password" ]; then
        echo "ERRO: Não foi possível gerar a password."
        return 1
    fi

    # 4) Verificar com o script2.sh
    echo
    echo "A verificar a password..."
    printf '%s\n' "$password" | bash "$SCRIPT2"
    codigo=$?

    # 5) Mostrar o resultado
    echo
    if [ "$codigo" -eq 0 ]; then
        echo "🔐 Password gerada: $password"
        echo "📏 Comprimento: ${#password}"
    fi

    return "$codigo"
}

# Menu principal

while true; do
    echo
    echo "===== GERADOR DE PASSWORDS SEGURAS ====="
    echo "1) Gerar password"
    echo "2) Sair"
    read -p "Opção: " opcao

    case "$opcao" in
        1) gerar_e_verificar ;;
        2) echo "Até logo!"; break ;;
        *) echo "Opção inválida. Tenta outra vez." ;;
    esac
done
