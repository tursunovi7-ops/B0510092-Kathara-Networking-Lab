#!/bin/bash
set -euo pipefail
SQL=/shared/radius-sql/sql
value() { sed -n "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p" "$SQL" | head -1; }
server=$(value server)
login=$(value login)
password=$(value password)
database=$(value radius_db)
mysql --protocol=tcp --ssl=0 -h "$server" -u "$login" -p"$password" "$database" \
    --batch --skip-column-names -e 'SELECT username,attribute,op FROM radcheck ORDER BY username,attribute;'
