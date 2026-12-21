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

# Ciclo pra trocar de turma
while true; do

    echo ""

# 2. Pedir e validar a turma
while true; do
    read -p "Turma (ex: 10A): " turma
    if [[ $turma =~ ^[0-9]{1,2}[A-Z]$ ]]; then
        break
    else
        echo "ERRO: Formato invalido! Usa por exemplo: 10A ou 12B."
    fi
done

# 3. Preparar a pasta da turma e os ficheiros base com cabecalho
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
    echo "4. Marcar / atualizar presencas"
    echo "5. Ver total de presencas"
    echo "T. Trocar de turma"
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

elif [ "$opcao" = "2" ]; then
    total=$(tail -n +2 "$ficheiro_alunos" | wc -l)

    if [ "$total" -eq 0 ]; then
        echo "Ainda nao existem alunos registados nesta turma."
        continue
    fi

    echo ""
    printf "%-15s | %s\n" "NUMERO" "NOME COMPLETO"
    echo "----------------------------------------"
    tail -n +2 "$ficheiro_alunos" | awk -F";" '{ printf "%-15s | %s\n", $1, $2 }'
    echo "----------------------------------------"
    echo "Total de alunos: $total"

elif [ "$opcao" = "3" ]; then
    read -p "Pesquisar por nome ou numero: " termo

     if [ -z "$termo" ]; then
        echo "ERRO: Introduz algo para pesquisar."
        continue
    fi

    resultados=$(tail -n +2 "$ficheiro_alunos" | grep -i "$termo")

    if [ -z "$resultados" ]; then
        echo "Nenhum aluno encontrado para '$termo'."
    else
        echo ""
        printf "%-15s | %s\n" "NUMERO" "NOME COMPLETO"
        echo "----------------------------------------"
        echo "$resultados" | awk -F";" '{ printf "%-15s | %s\n", $1, $2 }'
    fi

elif [ "$opcao" = "4" ]; then
    total=$(tail -n +2 "$ficheiro_alunos" | wc -l)

    if [ "$total" -eq 0 ]; then
        echo "Ainda nao existem alunos registados nesta turma."
        continue
    fi

    hoje=$(date +%Y-%m-%d)
    read -p "Data da aula (AAAA-MM-DD) [Enter para hoje: $hoje]: " data_aula

    if [ -z "$data_aula" ]; then
        data_aula="$hoje"
    fi

    if [[ ! $data_aula =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}$ ]]; then
        echo "ERRO: Data invalida! Usa o formato AAAA-MM-DD."
        continue
    fi

    ficheiro_dia="$pasta_turma/presencas/$data_aula.txt"

    if [ -f "$ficheiro_dia" ]; then
        echo "Aviso: Ja existem presencas para $data_aula. A atualizar esse dia..."
    fi

    > "$ficheiro_dia"

    while IFS=";" read -r num nome <&3 || [ -n "$num" ]; do
        if [ -z "$num" ]; then
        continue
        fi

        while true; do
            read -p "$nome ($num) presente? (s/n): " resp
            if [[ $resp =~ ^[sS]$ ]]; then
                echo "$num;$nome" >> "$ficheiro_dia"
                break
            elif [[ $resp =~ ^[nN]$ ]]; then
                break
            else
                echo "Responde apenas 's' ou 'n'."
            fi
        done
    done 3< <(tail -n +2 "$ficheiro_alunos" | tr -d '\r')

    echo "Presencas de $data_aula guardadas com sucesso!"

elif [ "$opcao" = "5" ]; then
    total_aulas=$(ls "$pasta_turma/presencas"/*.txt 2>/dev/null | wc -l)

    if [ "$total_aulas" -eq 0 ]; then
        echo "Ainda nao existem aulas registadas."
        continue
    fi

    echo ""
    echo "=== RESUMO DE PRESENCAS ($total_aulas aula(s) registada(s)) ==="
    resumo=$(cat "$pasta_turma/presencas"/*.txt | sed 's/;/ - /' | sort | uniq -c)

    if [ -z "$resumo" ]; then
    echo "Nenhum aluno teve presenca marcada nas aulas registadas."
    else
    echo "$resumo"
    fi
elif [[ "$opcao" =~ ^[tT]$ ]]; then
        echo "A sair da turma $turma..."
        break
elif [ "$opcao" = "0" ]; then
    echo "A sair..."
    exit 0
    else
        echo "Opcao invalida!"
    fi
    done
done