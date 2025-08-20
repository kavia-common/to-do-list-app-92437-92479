-- PostgreSQL schema for To-Do List application
-- This file creates required extensions, types, tables, constraints, indexes, and triggers.

-- 1) Extensions
-- Enable pgcrypto for gen_random_uuid() to generate UUIDs
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Enable citext for case-insensitive text (used for email)
CREATE EXTENSION IF NOT EXISTS "citext";

-- 2) Enumerated types
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'user_role') THEN
        CREATE TYPE user_role AS ENUM ('user', 'admin');
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'task_status') THEN
        CREATE TYPE task_status AS ENUM ('pending', 'in_progress', 'completed', 'archived');
    END IF;
END
$$;

-- 3) Utility function + trigger to auto-maintain updated_at
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 4) Tables
-- Users table
CREATE TABLE IF NOT EXISTS public.users (
    id              uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    email           citext NOT NULL,
    password_hash   text NOT NULL,
    first_name      text,
    last_name       text,
    role            user_role NOT NULL DEFAULT 'user',
    is_active       boolean NOT NULL DEFAULT true,
    created_at      timestamptz NOT NULL DEFAULT now(),
    updated_at      timestamptz NOT NULL DEFAULT now(),
    -- Ensure reasonable email format at DB layer (basic check)
    CONSTRAINT users_email_format_chk CHECK (position('@' in email) > 1)
);

-- Unique (case-insensitive via citext) index on email
CREATE UNIQUE INDEX IF NOT EXISTS idx_users_email_unique ON public.users (email);

-- Trigger for updated_at
DROP TRIGGER IF EXISTS trg_users_set_updated_at ON public.users;
CREATE TRIGGER trg_users_set_updated_at
BEFORE UPDATE ON public.users
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- Tasks table
CREATE TABLE IF NOT EXISTS public.tasks (
    id              bigserial PRIMARY KEY,
    user_id         uuid NOT NULL REFERENCES public.users(id) ON DELETE CASCADE,
    title           text NOT NULL,
    description     text,
    status          task_status NOT NULL DEFAULT 'pending',
    priority        smallint NOT NULL DEFAULT 3,
    due_date        timestamptz,
    is_deleted      boolean NOT NULL DEFAULT false,
    created_at      timestamptz NOT NULL DEFAULT now(),
    updated_at      timestamptz NOT NULL DEFAULT now(),
    CONSTRAINT tasks_priority_chk CHECK (priority BETWEEN 1 AND 5)
);

-- Trigger for updated_at
DROP TRIGGER IF EXISTS trg_tasks_set_updated_at ON public.tasks;
CREATE TRIGGER trg_tasks_set_updated_at
BEFORE UPDATE ON public.tasks
FOR EACH ROW
EXECUTE FUNCTION set_updated_at();

-- 5) Indexes
-- Foreign key lookup
CREATE INDEX IF NOT EXISTS idx_tasks_user_id ON public.tasks (user_id);

-- Filtered index to speed up queries on active (not soft-deleted) tasks for a given user
CREATE INDEX IF NOT EXISTS idx_tasks_user_active ON public.tasks (user_id) WHERE is_deleted = false;

-- Status filtering
CREATE INDEX IF NOT EXISTS idx_tasks_status ON public.tasks (status);

-- Due date queries (e.g., overdue tasks)
CREATE INDEX IF NOT EXISTS idx_tasks_due_date ON public.tasks (due_date);

-- 6) Optional: basic text search helpers (simple btree on lower(title))
CREATE INDEX IF NOT EXISTS idx_tasks_title_lower ON public.tasks ((lower(title)));
