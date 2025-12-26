#!/bin/bash


CSV="concatenadoInicial.csv"


unset MYSQL_USER MYSQL_PASS MYSQL_DB


if [ ! -f .env ]; then
  echo "Erro: .env não encontrado"
  exit 1
fi

source .env


: "${MYSQL_USER:?MYSQL_USER não definido no .env}"
: "${MYSQL_PASS:?MYSQL_PASS não definido no .env}"
: "${MYSQL_DB:?MYSQL_DB não definido no .env}"

awk -F',' '
NR > 1 {
first=$1
    middle=$2
    last=$3

    phonetic_first=$4
    phonetic_middle=$5
    phonetic_last=$6
    # As colunas estão entre essas não possuiam registros
    organization=$11

    nome=first
    if (middle != "") nome=nome " " middle
    if (last != "") nome=nome " " last
    if (phonetic_first != "") nome=nome " " phonetic_first
    if (phonetic_middle != "") nome=nome " " phonetic_middle
    if (phonetic_last != "") nome=nome " " phonetic_last

    gsub(/"/, "", nome)
    gsub(/"/, "", organization)

    print "INSERT INTO clientesStaging (nome_desformatado, organizacao_nome_desformatado) VALUES (\"" nome "\", \"" organization "\");"
}
' "$CSV" | mysql -u"$MYSQL_USER" -p"$MYSQL_PASS" "$MYSQL_DB"

