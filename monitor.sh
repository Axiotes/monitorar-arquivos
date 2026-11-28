#!/bin/bash

DIRETORIOS=("$@")

if [[ ${#DIRETORIOS[@]} -eq 0 ]]; then
    echo "Erro: informe pelo menos um diretorio."
    echo "Uso: $0 <diretorio1> <diretorio2> ... <diretorioN>"
    exit 1
fi

for i in "${!DIRETORIOS[@]}"; do

    if [[ ! -d "${DIRETORIOS[$i]}" ]]; then
        echo "Erro: o diretorio informado nao existe: ${DIRETORIOS[$i]}"
        exit 2
    fi

    DIRETORIOS[$i]=$(realpath "${DIRETORIOS[$i]}")

done

declare -A ESTADO_ANTERIOR

for DIRETORIO in "${DIRETORIOS[@]}"; do

    while IFS= read -r -d '' ARQUIVO; do
        DATA=$(stat -c '%Y' "$ARQUIVO")
        ESTADO_ANTERIOR["$ARQUIVO"]="$DATA"
    done < <(find "$DIRETORIO" -mindepth 1 -print0)

done

echo "Monitoramento iniciado:"
for DIRETORIO in "${DIRETORIOS[@]}"; do
    echo "- $DIRETORIO"
done

echo "Pressione Ctrl + C para encerrar."
echo "----------------------------------------"

USUARIO=$(whoami)

ID_USUARIO=$(curl -sG \
    --data-urlencode "nm_usuario=$USUARIO" \
    http://localhost:8000/api/v1/usuarios/id | jq -r '.id')

if [[ -z "$ID_USUARIO" ]]; then
    echo "Erro: nao foi possivel obter o ID do usuario."
    exit 3
fi

enviar_notificacao() {

    curl -s -X POST \
        http://localhost:8000/api/v1/notificacoes \
        -H "Content-Type: application/json" \
        -d "{\"id_usuario\": $ID_USUARIO}"

}

while true; do

    sleep 2

    declare -A ESTADO_ATUAL

    ALTERACAO=false

    for DIRETORIO in "${DIRETORIOS[@]}"; do

        while IFS= read -r -d '' ARQUIVO; do
            DATA=$(stat -c '%Y' "$ARQUIVO" 2>/dev/null) || continue
            ESTADO_ATUAL["$ARQUIVO"]="$DATA"
        done < <(find "$DIRETORIO" -mindepth 1 -print0)

    done

    for ARQUIVO in "${!ESTADO_ATUAL[@]}"; do

        if [[ ! -v ESTADO_ANTERIOR["$ARQUIVO"] ]]; then
            echo "[CRIACAO] Novo arquivo ou diretorio: $ARQUIVO"
            ALTERACAO=true

        elif [[ "${ESTADO_ATUAL[$ARQUIVO]}" != "${ESTADO_ANTERIOR[$ARQUIVO]}" ]]; then
            echo "[MODIFICACAO] Arquivo ou diretorio alterado: $ARQUIVO"
            ALTERACAO=true
        fi

    done

    for ARQUIVO in "${!ESTADO_ANTERIOR[@]}"; do

        if [[ ! -v ESTADO_ATUAL["$ARQUIVO"] ]]; then
            echo "[REMOCAO] Arquivo ou diretorio removido: $ARQUIVO"
            ALTERACAO=true
        fi

    done

    if [[ "$ALTERACAO" == true ]]; then
        enviar_notificacao
    fi

    ESTADO_ANTERIOR=()

    for ARQUIVO in "${!ESTADO_ATUAL[@]}"; do
        ESTADO_ANTERIOR["$ARQUIVO"]="${ESTADO_ATUAL[$ARQUIVO]}"
    done

done
