#!/usr/bin/bash

echo "=== SISTEMA DE GESTAO ESCOLAR ==="

# 1. Pedir e validar o ano escolar
while true; do
    read -p "Ano escolar (ex: 2026-2027): " ano
    if [[ $ano =~ ^[0-9]{4}-[0-9]{4}$ ]]; then
        break
    else
        echo "ERRO: Formato invalido. Usa (ex: 2026-2027)."
    fi
done

# 2. Pedir e validar a turma
while true; do
    read -p "Turma (ex: 10A): " turma
    if [[ $turma =~ ^[0-9]{1,2}[A-Z]$ ]]; then
        break
    else
        echo "ERRO: Formato invalido! Usa por exemplo: 10A ou 12B."
    fi
done

# 3. Preparar a pasta da turma e os ficheiros base
pasta_turma="escola/$ano/$turma"
ficheiro_alunos="$pasta_turma/alunos.csv"
ficheiro_notas="$pasta_turma/notas.csv"

mkdir -p "$pasta_turma/presencas"
if [ ! -f "$ficheiro_alunos" ]; then
    printf '\xEF\xBB\xBFNumero de Aluno;Nome Completo\n' > "$ficheiro_alunos"
fi

if [ ! -f "$ficheiro_notas" ]; then
    printf '\xEF\xBB\xBFNumero de Aluno;Avaliacao;Nota\n' > "$ficheiro_notas"
fi

echo "A trabalhar na turma $turma ($ano)."

# 4. Menu Principal
while true; do
    echo ""
    echo "--- MENU ($ano | $turma) ---"
    echo "1. Adicionar aluno"
    echo "2. Listar alunos"
    echo "3. Pesquisar aluno"
    echo "0. Sair"
    read -p "Escolha uma opcao: " opcao

    if [ "$opcao" = "1" ]; then
        read -p "Numero de aluno (9 digitos): " num_aluno

        if [[ ! $num_aluno =~ ^[0-9]{9}$ ]]; then
            echo "ERRO: O numero de aluno tem de ter exatamente 9 digitos."
            continue
        fi

        if grep -q "^$num_aluno;" "$ficheiro_alunos"; then
            echo "ERRO: Ja existe um aluno com o numero $num_aluno."
            continue
        fi

        read -p "Nome completo do aluno: " nome

        if [ -z "$nome" ]; then
            echo "ERRO: O nome nao pode ficar vazio."
            continue
        fi

        echo "$num_aluno;$nome" >> "$ficheiro_alunos"
        echo "Aluno $nome adicionado com sucesso!"
    fi
done 
