# Projeto-TSA - Sistema de Gestão Escolar
Repositorio do projeto da UC de TSA

## Autores 
- Afonso SIlva
- Cristiano Silva

## Ideia do Projeto 

A ideia deste trabalho é criar um script em Bash com um menu no terminal para gerir um pequeno sistema escolar. O programa permite organizar os registos por ano escolar e por turma, guardando a lista de alunos, as notas e as presenças de cada dia em ficheiros de texto. 

## Organização das pastas e ficheiros

Para não misturar os dados, o script cria pastas automaticamente para cada ano escolar e para cada turma. A estrutura vai ficar organizada assim:

```text
escola/
└── 2026-2027/
    ├── 10A/
    │   ├── alunos.csv
    │   ├── notas.csv
    │   └── presencas/
    │       ├── 2026-12-09.txt
    │       └── 2026-12-10.txt
    └── 10B/
        ├── alunos.csv
        ├── notas.csv
        └── presencas/
```

Como funciona cada parte:

- Pasta do ano escolar (ex: `2026-2027`): junta todas as turmas daquele ano.
- Pasta da turma (ex: `10A`, `10B`): guarda apenas os ficheiros dessa turma.
- `alunos.csv`: lista com os alunos da turma (número de aluno e nome).
- `notas.csv`: registo das notas de cada aluno por avaliação.
- Pasta `presencas/`: guarda um ficheiro por cada dia de aulas, usando a data no nome do ficheiro. Assim dá para marcar as presenças do dia, voltar atrás para atualizar um dia específico e depois contar quantas aulas cada aluno teve.


## Funcionalidades previstas

1. Criar ou escolher o ano escolar e a turma onde se vai trabalhar.
2. Adicionar alunos à turma (validando os dados com expressões regulares), listar todos os alunos ou pesquisar um aluno.
3. Marcar as presenças do dia ou atualizar as presenças de uma data anterior, e ver o total de presenças de cada aluno.
4. Registar notas dos alunos (validando valores de 0 a 20) e consultar as notas ou a média.
5. Funcianalidade de sortear grupos aleatórios de dois alunos e exportar dados para CSV.
6. Sair do programa.

## Ambiente de desenvolvimento 

## Alteração 
Criação de menu na seleção de turmas 