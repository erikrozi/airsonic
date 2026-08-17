#!/usr/bin/env bash
# Drops and recreates the Airsonic database on an Azure Database for MySQL
# server. All schema objects and data are removed; Liquibase recreates the
# schema on the next application start.
set -euo pipefail

if [ "$#" -ne 3 ]; then
    echo "Usage: $0 <server_fqdn> <username> <database>" >&2
    echo "Example: $0 myserver.mysql.database.azure.com airsonic airsonic" >&2
    exit 1
fi

HOST="$1"
USER="$2"
DB="$3"

read -r -s -p "Password for ${USER}@${HOST}: " PASSWORD
echo

MYSQL_PWD="$PASSWORD" mysql -h "$HOST" -P 3306 -u "$USER" --ssl-mode=REQUIRED <<EOF
DROP DATABASE IF EXISTS \`$DB\`;
CREATE DATABASE \`$DB\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
EOF

echo "Database '$DB' has been reset."
