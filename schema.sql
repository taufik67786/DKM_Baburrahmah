-- Jalankan di Supabase: SQL Editor > New query > Run

create table if not exists prayer_times (
  date date primary key,
  subuh time, dzuhur time, ashar time, maghrib time, isya time,
  note text,
  updated_at timestamptz default now()
);

create table if not exists jumat_schedule (
  date date primary key,
  imam text, khatib text, tema text
);

create table if not exists announcements (
  id bigint generated always as identity primary key,
  title text not null,
  body text,
  published boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists events (
  id bigint generated always as identity primary key,
  title text not null,
  description text,
  event_date date,
  location text,
  category text check (category in ('kajian','event')) default 'kajian',
  published boolean not null default true
);

-- Tabel satu baris (id selalu 1)
create table if not exists masjid_info (
  id int primary key default 1 check (id = 1),
  name text, profile text, address text, phone text, hours text, maps_url text
);

create table if not exists donation_info (
  id int primary key default 1 check (id = 1),
  bank text, account_number text, account_name text, qris_url text
);

-- Keamanan: pengunjung hanya membaca, admin (sudah login) boleh mengubah
do $$
declare t text;
begin
  foreach t in array array['prayer_times','jumat_schedule','masjid_info','donation_info'] loop
    execute format('alter table %I enable row level security', t);
    execute format('drop policy if exists "baca publik" on %I', t);
    execute format('drop policy if exists "admin tulis" on %I', t);
    execute format('create policy "baca publik" on %I for select using (true)', t);
    execute format('create policy "admin tulis" on %I for all to authenticated using (true) with check (true)', t);
  end loop;

  foreach t in array array['announcements','events'] loop
    execute format('alter table %I enable row level security', t);
    execute format('drop policy if exists "baca publik" on %I', t);
    execute format('drop policy if exists "admin tulis" on %I', t);
    execute format('create policy "baca publik" on %I for select using (published)', t);
    execute format('create policy "admin tulis" on %I for all to authenticated using (true) with check (true)', t);
  end loop;
end $$;
