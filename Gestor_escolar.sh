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

pasta_ano="escola/$ano"
mkdir -p "$pasta_ano"

# Ciclo principal do ano (quando carregas em T na turma, voltas aqui)
while true; do

    turma=""

    # 2. Menu de Gestao de Turmas
    while [ -z "$turma" ]; do
        turmas=$(ls -1 -d "$pasta_ano"/*/ 2>/dev/null | sed 's|/$||; s|.*/||' | sort)
        total_turmas=$(echo "$turmas" | grep -v '^$' | wc -l)

        echo ""
        echo "=== GESTAO DE TURMAS ($ano) ==="
        echo "1. Entrar numa turma"
        echo "2. Criar nova turma"
        echo "3. Listar turmas existentes"
        echo "4. Pesquisar aluno no ano"
        echo "5. Apagar turma"
        echo "0. Sair"
        read -p "Escolha uma opcao: " opcao_ano

        if [ "$opcao_ano" = "1" ]; then
            if [ "$total_turmas" -eq 0 ]; then
                echo "Ainda nao existem turmas neste ano. Cria uma primeiro (opcao 2)."
                continue
            fi

            echo ""
            echo "=== ESCOLHER TURMA ==="
            echo "$turmas" | awk '{ printf "%2d) %s\n", NR, $0 }'
            echo " 0) Voltar"
            echo ""
            read -p "Seleciona a turma (1 a $total_turmas) ou 0 para voltar: " escolha

            if [ "$escolha" = "0" ]; then
                continue
            fi

            if [[ ! $escolha =~ ^[0-9]+$ ]] || [ "$escolha" -lt 1 ] || [ "$escolha" -gt "$total_turmas" ]; then
                echo "ERRO: Escolha invalida!"
                continue
            fi

            turma=$(echo "$turmas" | sed -n "${escolha}p")

        elif [ "$opcao_ano" = "2" ]; then
            read -p "Nome da nova turma (ex: 10A): " nova_turma

            if [[ ! $nova_turma =~ ^[0-9]{1,2}[A-Z]$ ]]; then
                echo "ERRO: Formato invalido! Usa por exemplo: 10A ou 12B."
                continue
            fi

            if [ -d "$pasta_ano/$nova_turma" ]; then
                echo "ERRO: A turma $nova_turma ja existe neste ano."
                continue
            fi

            mkdir -p "$pasta_ano/$nova_turma/presencas"
            printf '\xEF\xBB\xBFNumero de Aluno;Nome Completo\n' > "$pasta_ano/$nova_turma/alunos.csv"
            printf '\xEF\xBB\xBFNumero de Aluno;Avaliacao;Nota\n' > "$pasta_ano/$nova_turma/notas.csv"
            echo "Turma $nova_turma criada com sucesso!"

            read -p "Queres entrar ja na turma $nova_turma? (s/n): " entrar
            if [[ $entrar =~ ^[sS]$ ]]; then
                turma="$nova_turma"
            fi

        elif [ "$opcao_ano" = "3" ]; then
            if [ "$total_turmas" -eq 0 ]; then
                echo "Ainda nao existem turmas criadas neste ano."
                continue
            fi

            echo ""
            printf "%-8s | %-10s | %s\n" "TURMA" "ALUNOS" "AULAS REGISTADAS"
            echo "----------------------------------------"
            while read -r t; do
                n_alunos=$(tail -n +2 "$pasta_ano/$t/alunos.csv" 2>/dev/null | tr -d '\r' | grep -v '^$' | wc -l)
                n_aulas=$(ls "$pasta_ano/$t/presencas"/*.txt 2>/dev/null | wc -l)
                printf "%-8s | %-10s | %s\n" "$t" "$n_alunos" "$n_aulas"
            done <<< "$turmas"
            echo "----------------------------------------"
            echo "Total de turmas: $total_turmas"

        elif [ "$opcao_ano" = "4" ]; then
            if [ "$total_turmas" -eq 0 ]; then
                echo "Ainda nao existem turmas neste ano."
                continue
            fi

            read -p "Pesquisar por nome ou numero: " termo

            if [ -z "$termo" ]; then
                echo "ERRO: Introduz algo para pesquisar."
                continue
            fi

            encontrou=0
            while read -r t; do
                res=$(tail -n +2 "$pasta_ano/$t/alunos.csv" 2>/dev/null | tr -d '\r' | grep -i "$termo")
                if [ -n "$res" ]; then
                    if [ "$encontrou" -eq 0 ]; then
                        echo ""
                        printf "%-8s | %-15s | %s\n" "TURMA" "NUMERO" "NOME COMPLETO"
                        echo "--------------------------------------------------"
                        encontrou=1
                    fi
                    echo "$res" | awk -F";" -v turma_nome="$t" '{ printf "%-8s | %-15s | %s\n", turma_nome, $1, $2 }'
                fi
            done <<< "$turmas"

            if [ "$encontrou" -eq 0 ]; then
                echo "Nenhum aluno encontrado para '$termo' no ano $ano."
            fi

        elif [ "$opcao_ano" = "5" ]; then
            if [ "$total_turmas" -eq 0 ]; then
                echo "Ainda nao existem turmas para apagar."
                continue
            fi

            echo ""
            echo "=== APAGAR TURMA ==="
            echo "$turmas" | awk '{ printf "%2d) %s\n", NR, $0 }'
            echo " 0) Cancelar"
            echo ""
            read -p "Seleciona a turma a apagar (1 a $total_turmas) ou 0 para cancelar: " escolha

            if [ "$escolha" = "0" ]; then
                continue
            fi

            if [[ ! $escolha =~ ^[0-9]+$ ]] || [ "$escolha" -lt 1 ] || [ "$escolha" -gt "$total_turmas" ]; then
                echo "ERRO: Escolha invalida!"
                continue
            fi

            turma_apagar=$(echo "$turmas" | sed -n "${escolha}p")
            echo "ATENCAO: Vais apagar a turma $turma_apagar e TODOS os seus dados (alunos, notas e presencas)!"
            read -p "Para confirmar, escreve o nome exato da turma ($turma_apagar): " confirmacao

            if [ -n "$turma_apagar" ] && [ "$confirmacao" = "$turma_apagar" ]; then
                rm -rf "$pasta_ano/$turma_apagar"
                echo "Turma $turma_apagar apagada com sucesso."
            else
                echo "Confirmacao incorreta. Operacao cancelada."
            fi

        elif [ "$opcao_ano" = "0" ]; then
            echo "A sair do programa..."
            exit 0
        else
            echo "Opcao invalida!"
        fi
    done

    # 3. Atualizar caminhos para a turma escolhida
    pasta_turma="$pasta_ano/$turma"
    ficheiro_alunos="$pasta_turma/alunos.csv"
    ficheiro_notas="$pasta_turma/notas.csv"

    echo ""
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
    echo "6. Registar nota"
    echo "7. Consultar notas e media"
    echo "8. Sortear grupos de 2"
    echo "9. Exportar relatorio HTML"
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

  read -e -p "Nome completo do aluno: " nome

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
    echo "Nenhum aluno tem presenca marcada nas aulas registadas."
    else
    echo "$resumo"
    fi

elif [ "$opcao" = "6" ]; then
    total=$(tail -n +2 "$ficheiro_alunos" | wc -l)

    if [ "$total" -eq 0 ]; then
        echo "Ainda nao existem alunos registados nesta turma."
        continue
    fi

    read -p "Nome da avaliacao (ex: Teste1, Trabalho): " avaliacao

    if [ -z "$avaliacao" ]; then
        echo "ERRO: O nome da avaliacao nao pode ficar vazio."
        continue
    fi

    if [[ "$avaliacao" == *";"* ]]; then
        echo "ERRO: O nome da avaliacao nao pode conter ponto e virgula (;)."
        continue
    fi

    while true; do
        echo ""
        echo "=== LANCAR NOTAS: $avaliacao ==="
        tail -n +2 "$ficheiro_alunos" | tr -d '\r' | awk -F";" '{ printf "%2d) %-25s (%s)\n", NR, $2, $1 }'
        echo " 0) Terminar e voltar ao menu"
        echo ""

        read -p "Seleciona o aluno (1 a $total) ou 0 para sair: " escolha

        if [ "$escolha" = "0" ]; then
            echo "Lancamento de notas terminado."
            break
        fi

        if [[ ! $escolha =~ ^[0-9]+$ ]] || [ "$escolha" -lt 1 ] || [ "$escolha" -gt "$total" ]; then
            echo "ERRO: Escolha invalida! Introduz um numero entre 1 e $total (ou 0 para sair)."
            continue
        fi

        linha=$(tail -n +2 "$ficheiro_alunos" | tr -d '\r' | sed -n "${escolha}p")
        num_aluno=$(echo "$linha" | awk -F";" '{ print $1 }')
        nome_aluno=$(echo "$linha" | awk -F";" '{ print $2 }')

    while true; do
        read -p "Nota de $nome_aluno (0 a 20) [Enter para cancelar]: " nota

        if [ -z "$nota" ]; then
            echo "Nota cancelada para $nome_aluno."
            break
        fi

        nota="${nota/,/.}"

        if [[ $nota =~ ^(20(\.0{1,2})?|([0-9]|1[0-9])(\.[0-9]{1,2})?)$ ]]; then
            echo "$num_aluno;$avaliacao;$nota" >> "$ficheiro_notas"
            echo "Nota $nota registada para $nome_aluno!"
                break
            else
                echo "ERRO: Nota invalida! Usa um valor entre 0 e 20 (ex: 15 ou 15.5)."
            fi
    done
done

elif [ "$opcao" = "7" ]; then
    total_notas=$(tail -n +2 "$ficheiro_notas" | wc -l)

    if [ "$total_notas" -eq 0 ]; then
        echo "Ainda nao existem notas registadas ."
        continue
    fi

    total=$(tail -n +2 "$ficheiro_alunos" | wc -l)

    echo ""
    echo "=== CONSULTAR NOTAS ==="
    tail -n +2 "$ficheiro_alunos" | tr -d '\r' | awk -F";" '{ printf "%2d) %-25s (%s)\n", NR, $2, $1 }'
    echo " 0) Voltar ao menu"
    echo ""

    read -p "Seleciona o aluno (1 a $total) ou 0 para voltar: " escolha

    if [ "$escolha" = "0" ]; then
        continue
    fi

    if [[ ! $escolha =~ ^[0-9]+$ ]] || [ "$escolha" -lt 1 ] || [ "$escolha" -gt "$total" ]; then
        echo "ERRO: Escolha invalida!"
        continue
    fi

    linha=$(tail -n +2 "$ficheiro_alunos" | tr -d '\r' | sed -n "${escolha}p")
    num_aluno=$(echo "$linha" | awk -F";" '{ print $1 }')
    nome_aluno=$(echo "$linha" | awk -F";" '{ print $2 }')
    notas_aluno=$(tail -n +2 "$ficheiro_notas" | tr -d '\r' | grep "^$num_aluno;")

    if [ -z "$notas_aluno" ]; then
        echo "O aluno $nome_aluno ainda nao tem notas registadas."
        continue
    fi

    echo ""
    echo "=== NOTAS: $nome_aluno ($num_aluno) ==="
    printf "%-25s | %s\n" "AVALIACAO" "NOTA"
    echo "------------------------------------"
    echo "$notas_aluno" | awk -F";" '{ printf "%-25s | %s\n", $2, $3 }'
    echo "------------------------------------"

    media=$(echo "$notas_aluno" | LC_NUMERIC=C awk -F";" '{ soma += $3; cont++ } END { printf "%.2f", soma/cont }')
    echo "Media final: $media / 20"

elif [ "$opcao" = "8" ]; then
    total=$(tail -n +2 "$ficheiro_alunos" | tr -d '\r' | grep -v '^$' | wc -l)

    if [ "$total" -lt 2 ]; then
        echo "Precisas de pelo menos 2 alunos registados para sortear grupos."
        continue
    fi

    grupos=$(tail -n +2 "$ficheiro_alunos" | tr -d '\r' | grep -v '^$' | awk -F";" '{ print $2 }' | shuf | paste -d ";" - - | awk -F";" '{
        if ($2 == "")
            printf "Grupo %2d: %s (sem par)\n", NR, $1
        else
            printf "Grupo %2d: %s  |  %s\n", NR, $1, $2
    }')

    echo ""
    echo "=== GRUPOS SORTEADOS ($turma - $ano) ==="
    echo "$grupos"
    echo "----------------------------------------"

    read -p "Queres guardar estes grupos num ficheiro? (s/n): " guardar
    if [[ $guardar =~ ^[sS]$ ]]; then
        hoje=$(date +%Y-%m-%d)
        ficheiro_grupos="$pasta_turma/grupos_$hoje.txt"
        {
            echo "Grupos sorteados - Turma $turma ($ano) - $hoje"
            echo "----------------------------------------"
            echo "$grupos"
        } > "$ficheiro_grupos"
        echo "Grupos guardados em: $ficheiro_grupos"
    fi
elif [ "$opcao" = "9" ]; then
            total=$(tail -n +2 "$ficheiro_alunos" | tr -d '\r' | grep -v '^$' | wc -l)

            if [ "$total" -eq 0 ]; then
                echo "Ainda nao existem alunos registados nesta turma."
                continue
            fi

            hoje=$(date +%Y-%m-%d)
            ficheiro_html="$pasta_turma/relatorio_$hoje.html"
            total_aulas=$(ls "$pasta_turma/presencas"/*.txt 2>/dev/null | wc -l)

            cat << EOF > "$ficheiro_html"
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>Relatório - Turma $turma ($ano)</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; background-color: #f4f6f8; color: #333; }
        .container { max-width: 800px; margin: auto; background: #fff; padding: 30px; border-radius: 8px; box-shadow: 0 2px 6px rgba(0,0,0,0.1); }
        h1 { color: #2c3e50; margin-bottom: 5px; }
        .info { color: #666; margin-bottom: 20px; font-size: 14px; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { border: 1px solid #ddd; padding: 10px 12px; text-align: left; }
        th { background-color: #2c3e50; color: white; }
        tr:nth-child(even) { background-color: #f9f9f9; }
        .centro { text-align: center; }
        .rodape { margin-top: 20px; font-size: 12px; color: #888; text-align: right; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Relatório da Turma $turma ($ano)</h1>
        <p class="info"><strong>Data:</strong> $hoje &nbsp;|&nbsp; <strong>Total de alunos:</strong> $total &nbsp;|&nbsp; <strong>Aulas registadas:</strong> $total_aulas</p>
        <table>
            <tr>
                <th>Número</th>
                <th>Nome Completo</th>
                <th class="centro">Presenças</th>
                <th class="centro">Média</th>
            </tr>
EOF

            while IFS=";" read -r num nome || [ -n "$num" ]; do
                if [ -z "$num" ]; then
                    continue
                fi

                if [ "$total_aulas" -eq 0 ]; then
                    presencas=0
                else
                    presencas=$(grep -h "^$num;" "$pasta_turma/presencas"/*.txt 2>/dev/null | wc -l)
                fi

                notas_aluno=$(tail -n +2 "$ficheiro_notas" | tr -d '\r' | grep "^$num;")
                if [ -z "$notas_aluno" ]; then
                    media="Sem notas"
                else
                    media_val=$(echo "$notas_aluno" | LC_NUMERIC=C awk -F";" '{ soma += $3; cont++ } END { printf "%.2f", soma/cont }')
                    media="$media_val / 20"
                fi

                echo "            <tr><td>$num</td><td>$nome</td><td class=\"centro\">$presencas / $total_aulas</td><td class=\"centro\">$media</td></tr>" >> "$ficheiro_html"
            done < <(tail -n +2 "$ficheiro_alunos" | tr -d '\r')

            cat << EOF >> "$ficheiro_html"
        </table>
        <p class="rodape">Gerado automaticamente pelo Sistema de Gestão Escolar</p>
    </div>
</body>
</html>
EOF

            echo "Relatorio gerado com sucesso em: $ficheiro_html"

            read -p "Queres abrir o relatorio no navegador? (s/n): " abrir
            if [[ $abrir =~ ^[sS]$ ]]; then
                start "$ficheiro_html" 2>/dev/null || xdg-open "$ficheiro_html" 2>/dev/null || echo "Abre o ficheiro manualmente em: $ficheiro_html"
            fi

elif [ "$opcao" = "9" ]; then
            total=$(tail -n +2 "$ficheiro_alunos" | tr -d '\r' | grep -v '^$' | wc -l)

            if [ "$total" -eq 0 ]; then
                echo "Ainda nao existem alunos registados nesta turma."
                continue
            fi

            hoje=$(date +%Y-%m-%d)
            ficheiro_html="$pasta_turma/relatorio_$hoje.html"
            total_aulas=$(ls "$pasta_turma/presencas"/*.txt 2>/dev/null | wc -l)

            cat << EOF > "$ficheiro_html"
<!DOCTYPE html>
<html lang="pt">
<head>
    <meta charset="UTF-8">
    <title>Relatório - Turma $turma ($ano)</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; background-color: #f4f6f8; color: #333; }
        .container { max-width: 800px; margin: auto; background: #fff; padding: 30px; border-radius: 8px; box-shadow: 0 2px 6px rgba(0,0,0,0.1); }
        h1 { color: #2c3e50; margin-bottom: 5px; }
        .info { color: #666; margin-bottom: 20px; font-size: 14px; }
        table { width: 100%; border-collapse: collapse; margin-top: 10px; }
        th, td { border: 1px solid #ddd; padding: 10px 12px; text-align: left; }
        th { background-color: #2c3e50; color: white; }
        tr:nth-child(even) { background-color: #f9f9f9; }
        .centro { text-align: center; }
        .rodape { margin-top: 20px; font-size: 12px; color: #888; text-align: right; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Relatório da Turma $turma ($ano)</h1>
        <p class="info"><strong>Data:</strong> $hoje &nbsp;|&nbsp; <strong>Total de alunos:</strong> $total &nbsp;|&nbsp; <strong>Aulas registadas:</strong> $total_aulas</p>
        <table>
            <tr>
                <th>Número</th>
                <th>Nome Completo</th>
                <th class="centro">Presenças</th>
                <th class="centro">Média</th>
            </tr>
EOF

            while IFS=";" read -r num nome || [ -n "$num" ]; do
                if [ -z "$num" ]; then
                    continue
                fi

                if [ "$total_aulas" -eq 0 ]; then
                    presencas=0
                else
                    presencas=$(grep -h "^$num;" "$pasta_turma/presencas"/*.txt 2>/dev/null | wc -l)
                fi

                notas_aluno=$(tail -n +2 "$ficheiro_notas" | tr -d '\r' | grep "^$num;")
                if [ -z "$notas_aluno" ]; then
                    media="Sem notas"
                else
                    media_val=$(echo "$notas_aluno" | LC_NUMERIC=C awk -F";" '{ soma += $3; cont++ } END { printf "%.2f", soma/cont }')
                    media="$media_val / 20"
                fi

                echo "            <tr><td>$num</td><td>$nome</td><td class=\"centro\">$presencas / $total_aulas</td><td class=\"centro\">$media</td></tr>" >> "$ficheiro_html"
            done < <(tail -n +2 "$ficheiro_alunos" | tr -d '\r')

            cat << EOF >> "$ficheiro_html"
        </table>
        <p class="rodape">Gerado automaticamente pelo Sistema de Gestão Escolar</p>
    </div>
</body>
</html>
EOF

            echo "Relatorio gerado com sucesso em: $ficheiro_html"

            read -p "Queres abrir o relatorio no navegador? (s/n): " abrir
            if [[ $abrir =~ ^[sS]$ ]]; then
                start "$ficheiro_html" 2>/dev/null || xdg-open "$ficheiro_html" 2>/dev/null || echo "Abre o ficheiro manualmente em: $ficheiro_html"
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