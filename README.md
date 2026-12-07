# Restaurant POS

A restaurant point-of-sale app backed by a MySQL database that runs in Docker.

## Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/)
- [MySQL Workbench](https://www.mysql.com/products/workbench/)
- Python 3.10+ and `pip`
- Node.js (recommend Node 22)

## 1. Start the database

Make sure Docker Desktop is running, then from the repository root:

```bash
docker compose up -d
```

This pulls the MySQL image, starts the container, and stores data in the `mysql-data` volume so it persists between restarts. On the first start, MySQL automatically runs `src/repositories/schema.sql`, which creates the database. Then it populates the database using `src/repositories/seed.sql`.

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

> The root user has no password.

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

## 5. Run Backend

```bash
python src/server.py
```

## 6. Run Frontend

```bash
cd frontend
npm install
npm run dev
```

Open `http://localhost:5173` (or the address Vite shows in terminal). Existing users can be seen in `src\repositories\seed.sql`, all with password: password123.