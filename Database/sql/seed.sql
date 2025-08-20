-- Optional seed data for development.
-- IMPORTANT: Do not store real credentials or secrets here. This is a placeholder.
-- To use: uncomment and adjust as needed, then run startup.sh which will auto-apply this file if present.

-- Example: insert a demo user (password_hash should be a properly hashed value from your backend)
-- INSERT INTO public.users (email, password_hash, first_name, last_name, role)
-- VALUES ('demo@example.com', '<bcrypt-or-argon2-hash>', 'Demo', 'User', 'user');

-- Example: insert a few tasks for the demo user (replace USER_UUID with the actual user's id)
-- INSERT INTO public.tasks (user_id, title, description, status, priority, due_date)
-- VALUES
--   ('USER_UUID', 'Buy groceries', 'Milk, eggs, bread', 'pending', 3, now() + interval '1 day'),
--   ('USER_UUID', 'Finish report', 'Complete the monthly report', 'in_progress', 2, now() + interval '2 days');
