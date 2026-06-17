create extension if not exists pgcrypto;

create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  email text not null,
  display_name text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.dishes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  name text not null check (length(trim(name)) > 0),
  description text not null default '',
  price numeric(12, 2) not null check (price >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.ingredients (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  name text not null check (length(trim(name)) > 0),
  pack_size numeric(14, 4) not null check (pack_size > 0),
  pack_cost numeric(12, 2) not null check (pack_cost >= 0),
  unit text not null check (unit in ('g', 'kg', 'ml', 'l', 'each')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.recipes (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users(id) on delete cascade,
  dish_id uuid not null references public.dishes(id) on delete cascade,
  ingredient_id uuid not null references public.ingredients(id) on delete cascade,
  quantity_used numeric(14, 4) not null check (quantity_used >= 0),
  unit text not null check (unit in ('g', 'kg', 'ml', 'l', 'each')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (dish_id, ingredient_id)
);

create index if not exists dishes_user_id_idx on public.dishes(user_id);
create index if not exists ingredients_user_id_idx on public.ingredients(user_id);
create index if not exists recipes_user_id_idx on public.recipes(user_id);
create index if not exists recipes_dish_id_idx on public.recipes(dish_id);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = public
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.users (id, email, display_name)
  values (
    new.id,
    coalesce(new.email, ''),
    new.raw_user_meta_data ->> 'display_name'
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

insert into public.users (id, email, display_name)
select
  id,
  coalesce(email, ''),
  raw_user_meta_data ->> 'display_name'
from auth.users
on conflict (id) do nothing;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

drop trigger if exists set_users_updated_at on public.users;
create trigger set_users_updated_at before update on public.users
  for each row execute function public.set_updated_at();
drop trigger if exists set_dishes_updated_at on public.dishes;
create trigger set_dishes_updated_at before update on public.dishes
  for each row execute function public.set_updated_at();
drop trigger if exists set_ingredients_updated_at on public.ingredients;
create trigger set_ingredients_updated_at before update on public.ingredients
  for each row execute function public.set_updated_at();
drop trigger if exists set_recipes_updated_at on public.recipes;
create trigger set_recipes_updated_at before update on public.recipes
  for each row execute function public.set_updated_at();

alter table public.users enable row level security;
alter table public.dishes enable row level security;
alter table public.ingredients enable row level security;
alter table public.recipes enable row level security;

drop policy if exists "users_own_profile" on public.users;
create policy "users_own_profile" on public.users
  for all to authenticated
  using (auth.uid() = id)
  with check (auth.uid() = id);

drop policy if exists "users_own_dishes" on public.dishes;
create policy "users_own_dishes" on public.dishes
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "users_own_ingredients" on public.ingredients;
create policy "users_own_ingredients" on public.ingredients
  for all to authenticated
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

drop policy if exists "users_own_recipes" on public.recipes;
create policy "users_own_recipes" on public.recipes
  for all to authenticated
  using (auth.uid() = user_id)
  with check (
    auth.uid() = user_id
    and exists (
      select 1 from public.dishes
      where dishes.id = dish_id and dishes.user_id = auth.uid()
    )
    and exists (
      select 1 from public.ingredients
      where ingredients.id = ingredient_id
        and ingredients.user_id = auth.uid()
    )
  );
