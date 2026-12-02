#!/bin/bash

source "/vms/provision/functions.sh"

dbnum=$1
sql=/git/dossier/sql/dossier_$dbnum.sql

if [ -f "$sql" ]; then
    mysql_import_db "dossier_$dbnum" "$sql"
else
    echo "Dump $sql not found. Creating empty DB dossier_$dbnum..."
    create_mysql_db "dossier_$dbnum"
fi
