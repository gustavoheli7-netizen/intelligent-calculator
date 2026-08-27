alter table public.app_user_roles enable row level security;
alter table public.cotacoes enable row level security;
alter table public.pecas_referencia enable row level security;
alter table public.peca_diamantes enable row level security;
alter table public.peca_insumos_extras enable row level security;
alter table public.insumos enable row level security;
alter table public.fichas_contador enable row level security;
alter table public.historico_alteracoes enable row level security;

drop policy if exists "roles_select_own_or_admin" on public.app_user_roles;
create policy "roles_select_own_or_admin"
on public.app_user_roles
for select
to authenticated
using (user_id = auth.uid() or public.is_app_admin());

drop policy if exists "roles_admin_write" on public.app_user_roles;
create policy "roles_admin_write"
on public.app_user_roles
for all
to authenticated
using (public.is_app_admin())
with check (public.is_app_admin());

drop policy if exists "cotacoes_authenticated_read" on public.cotacoes;
create policy "cotacoes_authenticated_read"
on public.cotacoes
for select
to authenticated
using (true);

drop policy if exists "cotacoes_admin_write" on public.cotacoes;
create policy "cotacoes_admin_write"
on public.cotacoes
for all
to authenticated
using (public.is_app_admin())
with check (public.is_app_admin());

drop policy if exists "pecas_authenticated_read" on public.pecas_referencia;
create policy "pecas_authenticated_read"
on public.pecas_referencia
for select
to authenticated
using (true);

drop policy if exists "pecas_admin_write" on public.pecas_referencia;
create policy "pecas_admin_write"
on public.pecas_referencia
for all
to authenticated
using (public.is_app_admin())
with check (public.is_app_admin());

drop policy if exists "peca_diamantes_authenticated_read" on public.peca_diamantes;
create policy "peca_diamantes_authenticated_read"
on public.peca_diamantes
for select
to authenticated
using (true);

drop policy if exists "peca_diamantes_admin_write" on public.peca_diamantes;
create policy "peca_diamantes_admin_write"
on public.peca_diamantes
for all
to authenticated
using (public.is_app_admin())
with check (public.is_app_admin());

drop policy if exists "peca_insumos_authenticated_read" on public.peca_insumos_extras;
create policy "peca_insumos_authenticated_read"
on public.peca_insumos_extras
for select
to authenticated
using (true);

drop policy if exists "peca_insumos_admin_write" on public.peca_insumos_extras;
create policy "peca_insumos_admin_write"
on public.peca_insumos_extras
for all
to authenticated
using (public.is_app_admin())
with check (public.is_app_admin());

drop policy if exists "insumos_authenticated_read" on public.insumos;
create policy "insumos_authenticated_read"
on public.insumos
for select
to authenticated
using (true);

drop policy if exists "insumos_admin_write" on public.insumos;
create policy "insumos_admin_write"
on public.insumos
for all
to authenticated
using (public.is_app_admin())
with check (public.is_app_admin());

drop policy if exists "fichas_contador_authenticated_read" on public.fichas_contador;
create policy "fichas_contador_authenticated_read"
on public.fichas_contador
for select
to authenticated
using (true);

drop policy if exists "fichas_contador_authenticated_insert" on public.fichas_contador;
create policy "fichas_contador_authenticated_insert"
on public.fichas_contador
for insert
to authenticated
with check (true);

drop policy if exists "fichas_contador_authenticated_update" on public.fichas_contador;
create policy "fichas_contador_authenticated_update"
on public.fichas_contador
for update
to authenticated
using (true)
with check (true);

drop policy if exists "historico_authenticated_read" on public.historico_alteracoes;
create policy "historico_authenticated_read"
on public.historico_alteracoes
for select
to authenticated
using (true);

drop policy if exists "historico_authenticated_insert" on public.historico_alteracoes;
create policy "historico_authenticated_insert"
on public.historico_alteracoes
for insert
to authenticated
with check (usuario_id = auth.uid());
