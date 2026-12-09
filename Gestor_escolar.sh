#!/usr/bin/bash

echo "=== SISTEMA DE GESTAO ESCOLAR ==="

# Pedir e validar o ano escolar 

while true; do
    read -p "Ano escolar (ex: 2026-2027): " ano
    if [[ $ano =~ ^[0-9]{4}-[0-9]{4}$ ]]; then
        break
    else
        echo "ERRO: Formato invalido. Usa (ex: 2026-2027)."
    fi
done

# Pedir e validar a turma Turma
while true; do
    read -p "Turma (ex: 10A): " turma
    if [[ $turma =~ ^[0-9]{1,2}[A-Z]$ ]]; then
    break
else
    echo "Formato invalido! Usa por exemplo: 10A ou 12B."
fi
done

# Preparar a pasta da turma e os ficheiros base
pasta_turma="escola/$ano/$turma"
ficheiro_alunos="$pasta_turma/alunos.csv"
ficheiro_notas="$pasta_turma/notas.csv"

mkdir -p "$pasta_turma/presencas"
touch "$ficheiro_alunos" "$ficheiro_notas"

echo "A trabalhar na turma $turma ($ano)."


echo "A trabalhar na turma $turma ($ano)."

# Menu Principal

while true; do
    echo ""
    echo "--- MENU ($ano | $turma) ---"
    echo "1. Adicionar aluno"
    echo "2. Listar alunos"
    echo "3. Pesquisar aluno"
    echo "0. Sair"
    read -p "Escolha uma opcao: " opcao
done