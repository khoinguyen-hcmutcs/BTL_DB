# Restaurant POS

A restaurant point-of-sale app backed by a MySQL database that runs in Docker.

## Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- [MySQL Workbench](https://www.mysql.com/products/workbench/)
- Python 3.10+ and `pip`

## 1. Start the database

Make sure Docker Desktop is running, then from the repository root:

```bash
docker compose up -d
```

This pulls the MySQL image, starts the container, and stores data in the `mysql-data` volume so it persists between restarts. On the first start, MySQL automatically runs `src/repositories/schema.sql`, which creates the `restaurant_db` database and all tables.

Check that the container is healthy with:

```bash
docker compose ps
```

Useful commands:

| Command | Purpose |
| --- | --- |
| `docker compose stop` | Stop the database (data is kept) |
| `docker compose down` | Remove the container (data is kept) |
| `docker compose down -v` | Remove the container **and delete all data** |

## 2. Connect with MySQL Workbench

1. Click **+** next to *MySQL Connections* to create a new connection.
2. Use these settings:

   | Field | Value |
   | --- | --- |
   | Hostname | `127.0.0.1` |
   | Port | `3306` |
   | Username | `root` |
   | Password | *(leave empty)* |

3. Click **Test Connection**, then **OK**.
4. Open the connection and confirm that `restaurant_db` appears under *Schemas*.

> The root user has no password. This setup is for local development only.

## 3. Applying schema changes

MySQL only runs `schema.sql` when the data volume is empty (the first start). After pulling changes to the schema, reset the database:

```bash
docker compose down -v
docker compose up -d
```

> This deletes all existing data in the local database.

## 4. Install Python dependencies

A virtual environment is recommended:

```bash
python -m venv .venv
source .venv/bin/activate      # Windows: .venv\Scripts\activate
pip install -r requirements.txt
```