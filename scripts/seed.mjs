import { spawnSync } from 'node:child_process';

if (!process.env.DATABASE_URL) {
  throw new Error('DATABASE_URL must be set before seeding.');
}

const result = spawnSync('psql', [process.env.DATABASE_URL, '-f', 'supabase/seed.sql'], {
  stdio: 'inherit',
  shell: process.platform === 'win32',
});

if (result.error) throw result.error;
process.exit(result.status ?? 1);
