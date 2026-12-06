# Projeto-TSA
Repositorio do projeto da UC de TSA

## Autores 
- Afonso SIlva
- Cristiano Silva

## Ideia do Projeto 

A ideia deste trabalho é criar um script em Bash com um menu no terminal para gerir os registos dos alunos de uma turma. Os dados ficam guardados num ficheiro de texto e o utilizador pode gerir a lista escolhendo as opções no menu.

## Funcionalidades previstas

1. Adicionar aluno: pedir os dados (como nome e número de aluno), validar o formato com expressões regulares e guardar no ficheiro.
2. Listar e pesquisar: ver todos os alunos registados ou procurar um aluno específico.
3. Sortear grupos: criar grupos aleatórios de dois alunos a partir da lista guardada.
4. Exportar dados: gerar um ficheiro em CSV ou HTML com a lista da turma.
5. Sair do programa.

## O que pretendo usar no script

- Ciclo `while` e condições `if/elif` para o menu
- `read` para pedir os dados ao utilizador
- Expressões regulares (`=~`) para validar os dados inseridos
- `grep`, `shuf` e `paste` para pesquisar e criar os grupos
- Redirecionamento (`>` e `>>`) para trabalhar com os ficheiros

## Ambiente de desenvolvimento 
