#!/bin/bash
set -e 

SCHEMA="schema.yaml"
OUTPUT_DIR="./output"

DB_USER=""
DB_NAME=""
DB_HOST=""
DB_PASS=""
DB_PORT=""
source .env

_gen() {
    if [ ! -d "$OUTPUT_DIR" ]; then
        mkdir "$OUTPUT_DIR"
    fi

    yq -r '.tables | keys[]' "$SCHEMA" | while read -r TABLE; do
    echo "Generating CRUD for table: $TABLE"

    # SQL 문자열 생성
    SQL=$(yq -r ".tables.$TABLE | to_entries |
        { cols: [.[].key], vals: [.[].key | \":\(.)\"] } |
        \"-- CRUD for table: $TABLE\n\" +
        \"INSERT INTO $TABLE (\(.cols | join(\", \"))) VALUES (\(.vals | join(\", \")));\n\" +
        \"SELECT \(.cols | join(\", \")) FROM $TABLE;\n\" +
        \"UPDATE $TABLE SET \" + ((.cols[1:] | map(. + \" = :\" + .)) | join(\", \")) + \" WHERE id = :id;\n\" +
        \"DELETE FROM $TABLE WHERE id = :id;\" " "$SCHEMA")

    # 파일로 저장
    echo -e "$SQL" > "$OUTPUT_DIR/$TABLE.sql"
    done
}   

_create() {
    QUERY=$(yq -r '
        .tables 
        | to_entries[]
        | "CREATE TABLE \(.key) (\n" + 
            (
                .value
                | to_entries
                | map("  " + .key + " " + .value)
                | join(",\n")       
            )   
        + "\n);\n"
    ' "$SCHEMA")
    psql -U "$DB_USER" -h "$DB_HOST" -d "$DB_NAME" -c "$QUERY"
}

_drop() {
    QUERY=$(yq -r '
        .tables 
        | to_entries[]
        | "DROP TABLE \(.key);\n"
    ' "$SCHEMA")
    psql -U "$DB_USER" -h "$DB_HOST" -d "$DB_NAME" -c "$QUERY"
}

_pass() {
    echo $DB_HOST:$DB_PORT:$DB_NAME:$DB_USER:$DB_PASS > ~/.pgpass
}

case $1 in
    create)_create;;
    drop)_drop;;
    gen)_gen;;
    pass)_pass;;
esac