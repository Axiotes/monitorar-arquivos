#!/bin/bash

DIRETORIO="${1:-}"

if [[ -z "$DIRETORIO" ]]; then
    echo "Erro: informe o diretorio que sera monitorado."
    echo "Uso: $0 <diretorio>"
    exit 1
fi

if [[ ! -d "$DIRETORIO" ]]; then
    echo "Erro: o diretorio informado nao existe."
    exit 2
fi

declare -A ESTADO_ANTERIOR

while IFS= read -r -d '' ARQUIVO; do
    DATA=$(stat -c '%Y' "$ARQUIVO")
    ESTADO_ANTERIOR["$ARQUIVO"]="$DATA"
done < <(find "$DIRETORIO" -mindepth 1 -print0)

echo "Monitoramento iniciado: $DIRETORIO"
echo "Pressione Ctrl + C para encerrar."
echo "----------------------------------------"

while true; do

    sleep 2

    declare -A ESTADO_ATUAL

    while IFS= read -r -d '' ARQUIVO; do
        DATA=$(stat -c '%Y' "$ARQUIVO" 2>/dev/null) || continue
        ESTADO_ATUAL["$ARQUIVO"]="$DATA"
    done < <(find "$DIRETORIO" -mindepth 1 -print0)

    for ARQUIVO in "${!ESTADO_ATUAL[@]}"; do

        if [[ ! -v ESTADO_ANTERIOR["$ARQUIVO"] ]]; then
            echo "[CRIACAO] Novo arquivo ou diretorio: $ARQUIVO"

        elif [[ "${ESTADO_ATUAL[$ARQUIVO]}" != "${ESTADO_ANTERIOR[$ARQUIVO]}" ]]; then
            echo "[MODIFICACAO] Arquivo ou diretorio alterado: $ARQUIVO"
        fi

    done

    for ARQUIVO in "${!ESTADO_ANTERIOR[@]}"; do

        if [[ ! -v ESTADO_ATUAL["$ARQUIVO"] ]]; then
            echo "[REMOCAO] Arquivo ou diretorio removido: $ARQUIVO"
        fi

    done

    ESTADO_ANTERIOR=()
    
    for ARQUIVO in "${!ESTADO_ATUAL[@]}"; do
        ESTADO_ANTERIOR["$ARQUIVO"]="${ESTADO_ATUAL[$ARQUIVO]}"
    done

done
