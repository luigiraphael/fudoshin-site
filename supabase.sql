-- Rode uma vez no SQL Editor de um projeto Supabase NOVO (separado de outros clientes).
create table public.administradores (user_id uuid primary key references auth.users(id) on delete cascade);
alter table public.administradores enable row level security;
create policy "ve o proprio cadastro" on public.administradores for select to authenticated using (user_id = (select auth.uid()));
create table public.fotos (
  id uuid primary key default gen_random_uuid(),
  caminho text not null unique, album text not null,
  legenda text not null default '' check (char_length(legenda) <= 140),
  criado_em timestamptz not null default now());
alter table public.fotos enable row level security;
revoke all on public.fotos, public.administradores from anon, authenticated;
grant select on public.fotos to anon, authenticated;
grant insert, update, delete on public.fotos to authenticated;
grant select on public.administradores to authenticated;
create policy "todos veem" on public.fotos for select to anon, authenticated using (true);
create policy "admin envia" on public.fotos for insert to authenticated with check (exists (select 1 from public.administradores where user_id = (select auth.uid())));
create policy "admin edita" on public.fotos for update to authenticated using (exists (select 1 from public.administradores where user_id = (select auth.uid()))) with check (exists (select 1 from public.administradores where user_id = (select auth.uid())));
create policy "admin exclui" on public.fotos for delete to authenticated using (exists (select 1 from public.administradores where user_id = (select auth.uid())));
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values ('fotos','fotos',true,5242880,array['image/jpeg']);
create policy "admin envia arquivo" on storage.objects for insert to authenticated with check (bucket_id='fotos' and exists (select 1 from public.administradores where user_id = (select auth.uid())));
create policy "admin ve arquivo" on storage.objects for select to authenticated using (bucket_id='fotos' and exists (select 1 from public.administradores where user_id = (select auth.uid())));
create policy "admin exclui arquivo" on storage.objects for delete to authenticated using (bucket_id='fotos' and exists (select 1 from public.administradores where user_id = (select auth.uid())));
-- Depois: crie o usuário em Authentication > Users e libere o acesso dele:
-- insert into public.administradores select id from auth.users where email = 'email-da-academia';
