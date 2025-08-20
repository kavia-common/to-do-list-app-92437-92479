# Database (PostgreSQL) - To-Do List App

This database container provides the PostgreSQL schema and initialization scripts for the To-Do List application.

## Contents

- sql/schema.sql
  - Extensions: pgcrypto (UUID), citext (case-insensitive text)
  - Types:
    - user_role: user | admin
    - task_status: pending | in_progress | completed | archived
  - Tables:
    - users
      - id (uuid, pk, default gen_random_uuid)
      - email (citext, unique, not null)
      - password_hash (text, not null)
      - first_name, last_name (text)
      - role (user_role, default user)
      - is_active (boolean, default true)
      - created_at, updated_at (timestamptz, default now)
    - tasks
      - id (bigserial, pk)
      - user_id (uuid, fk -> users.id on delete cascade)
      - title (text, not null)
      - description (text)
      - status (task_status, default pending)
      - priority (smallint 1..5, default 3)
      - due_date (timestamptz)
      - is_deleted (boolean, default false)
      - created_at, updated_at (timestamptz, default now)
  - Constraints, indexes, and triggers for updated_at on both tables.

- sql/seed.sql (optional)
  - Placeholder for development seed data. Commented examples provided.

## Initialization

The `startup.sh` script:
1. Starts PostgreSQL on port 5000 (default).
2. Creates the database `myapp` and user `appuser` with the password `dbuser123`.
3. Grants required privileges.
4. Applies `sql/schema.sql` if present.
5. Transfers ownership of created objects in `public` schema to the application user.
6. Applies `sql/seed.sql` if present.
7. Writes connection info to `db_connection.txt` and environment variables to `db_visualizer/postgres.env`.

To run:
- Ensure the script has execute permissions:
  - chmod +x startup.sh
- Execute:
  - ./startup.sh

To connect:
- psql -h localhost -U appuser -d myapp -p 5000
- Or use the convenience command in `db_connection.txt`.

## Notes
- Do not store real credentials in seed files.
- The backend should manage secure password hashing (e.g., bcrypt or argon2).
- The database uses citext for case-insensitive email uniqueness.
