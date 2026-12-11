#!/bin/bash
set -euo pipefail
SQL=/shared/radius-sql/sql
WPA=/shared/wpa_supplicant-wired.conf
value() { sed -n "s/^[[:space:]]*$1[[:space:]]*=[[:space:]]*\"\\([^\"]*\\)\".*/\\1/p" "$SQL" | head -1; }
server=$(value server)
login=$(value login)
db_password=$(value password)
database=$(value radius_db)
user=$(sed -n 's/^[[:space:]]*identity="\([^"]*\)".*/\1/p' "$WPA" | head -1)
user_password=$(sed -n 's/^[[:space:]]*password="\([^"]*\)".*/\1/p' "$WPA" | head -1)
test -n "$user" && test -n "$user_password"
user_hex=$(printf '%s' "$user" | od -An -tx1 | tr -d ' \n')
password_hex=$(printf '%s' "$user_password" | od -An -tx1 | tr -d ' \n')
mysql --protocol=tcp --ssl=0 -h "$server" -u "$login" -p"$db_password" "$database" \
    -e "DELETE FROM radcheck WHERE username=UNHEX('$user_hex') AND attribute='Cleartext-Password'; INSERT INTO radcheck (username,attribute,op,value) VALUES (UNHEX('$user_hex'),'Cleartext-Password',':=',UNHEX('$password_hex'));"
echo "Provisioned SQL/PAP user: $user"
