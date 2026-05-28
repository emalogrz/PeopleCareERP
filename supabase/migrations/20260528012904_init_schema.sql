-- Migration de prueba: Creación de la tabla de perfiles de usuario (profiles)
create table profiles (
  id uuid references auth.users on delete cascade primary key,
  updated_at timestamp with time zone,
  username text unique,
  full_name text,
  avatar_url text,
  website text,

  constraint username_length check (char_length(username) >= 3)
);

-- Habilitar Row Level Security (RLS)
alter table profiles enable row level security;

-- Políticas de seguridad
create policy "Public profiles are viewable by everyone." on profiles
  for select using (true);

create policy "Users can insert their own profile." on profiles
  for insert with check ((select auth.uid()) = id);

create policy "Users can update their own profile." on profiles
  for update using ((select auth.uid()) = id);
