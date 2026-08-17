# Running Airsonic on Azure Database for MySQL

This directory contains the configuration needed to run Airsonic against
[Azure Database for MySQL](https://azure.microsoft.com/en-us/products/mysql)
(Flexible Server) instead of a local MariaDB/HSQLDB database.

## Quick start

1. Provision an Azure Database for MySQL flexible server and create an empty
   database for Airsonic:

   ```sql
   CREATE DATABASE airsonic CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```

2. Copy `airsonic.properties.template` to `<AIRSONIC_HOME>/airsonic.properties`
   (default `AIRSONIC_HOME` is `/var/airsonic`) and fill in the server name,
   database, username and password.

3. Start Airsonic. Liquibase runs the full schema changelog against the empty
   database on first boot; no manual schema setup is required.

## Azure-specific behavior handled by the configuration

| Azure default | Impact on Airsonic | Mitigation |
|---|---|---|
| `require_secure_transport=ON` | Plain TCP connections are rejected | `sslMode=REQUIRED` in the JDBC URL |
| `sql_generate_invisible_primary_key=ON` (GIPK) | Liquibase `addPrimaryKey` fails with error 1068 ("Multiple primary key defined") because MySQL already added an invisible key | `sessionVariables=sql_generate_invisible_primary_key=OFF` in the JDBC URL, or turn the server parameter off in the Azure portal |
| Gateway idle-connection teardown | Pooled connections can go stale and throw on first use | The embedded connection pool validates connections on borrow and evicts idle ones (see `DatabaseConfiguration`); JNDI deployments must configure equivalent validation on the container-managed pool |
| `user` table name | Airsonic's schema has a `user` table which must be quoted in MySQL DDL | `DatabaseUsertableQuote=\`` |

## Resetting the database

`clear_database.sh` drops and recreates the Airsonic database (schema and all
data) so the application can be booted from a clean slate:

```bash
./clear_database.sh <server_fqdn> <username> <database>
```
