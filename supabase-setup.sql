-- Run this whole script in Supabase Dashboard → SQL Editor → New query.
-- 1) Create a public-readable portfolio JSON record.
create table if not exists public.portfolio_content (
  id text primary key,
  content jsonb not null default '{}'::jsonb,
  updated_at timestamptz not null default now()
);
alter table public.portfolio_content enable row level security;
grant select on public.portfolio_content to anon, authenticated;
grant insert, update, delete on public.portfolio_content to authenticated;
drop policy if exists "Public can read portfolio" on public.portfolio_content;
create policy "Public can read portfolio" on public.portfolio_content for select using (true);

-- Admin allowlist. Insert your own Auth user UUID here after creating the user.
create table if not exists public.portfolio_admins (
  user_id uuid primary key references auth.users(id) on delete cascade
);
alter table public.portfolio_admins enable row level security;
grant select on public.portfolio_admins to authenticated;
drop policy if exists "Admins can read own allowlist row" on public.portfolio_admins;
create policy "Admins can read own allowlist row" on public.portfolio_admins for select to authenticated using (user_id = auth.uid());

-- SECURITY DEFINER lets policies safely check the allowlist despite its RLS.
create or replace function public.is_portfolio_admin()
returns boolean language sql stable security definer set search_path = public
as $$ select exists (select 1 from public.portfolio_admins where user_id = auth.uid()) $$;

-- Only allowlisted admin can insert/update/delete portfolio content.
drop policy if exists "Only portfolio admins can insert" on public.portfolio_content;
create policy "Only portfolio admins can insert" on public.portfolio_content for insert to authenticated with check (public.is_portfolio_admin());
drop policy if exists "Only portfolio admins can update" on public.portfolio_content;
create policy "Only portfolio admins can update" on public.portfolio_content for update to authenticated using (public.is_portfolio_admin()) with check (public.is_portfolio_admin());
drop policy if exists "Only portfolio admins can delete" on public.portfolio_content;
create policy "Only portfolio admins can delete" on public.portfolio_content for delete to authenticated using (public.is_portfolio_admin());

-- Create the Storage bucket (public read, admin-only uploads/changes).
insert into storage.buckets (id, name, public) values ('portfolio-media','portfolio-media',true)
on conflict (id) do update set public = true;
drop policy if exists "Public can view portfolio media" on storage.objects;
create policy "Public can view portfolio media" on storage.objects for select using (bucket_id = 'portfolio-media');
drop policy if exists "Portfolio admins can upload media" on storage.objects;
create policy "Portfolio admins can upload media" on storage.objects for insert to authenticated with check (bucket_id = 'portfolio-media' and public.is_portfolio_admin());
drop policy if exists "Portfolio admins can update media" on storage.objects;
create policy "Portfolio admins can update media" on storage.objects for update to authenticated using (bucket_id = 'portfolio-media' and public.is_portfolio_admin()) with check (bucket_id = 'portfolio-media' and public.is_portfolio_admin());
drop policy if exists "Portfolio admins can delete media" on storage.objects;
create policy "Portfolio admins can delete media" on storage.objects for delete to authenticated using (bucket_id = 'portfolio-media' and public.is_portfolio_admin());
