create extension if not exists pgcrypto;

create table if not exists public.app_user_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null default 'viewer' check (role in ('viewer', 'admin')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.cotacoes (
  id uuid primary key default gen_random_uuid(),
  data_referencia text not null,
  fino numeric(12, 4) not null check (fino > 0),
  usd numeric(12, 4) not null check (usd > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid references auth.users(id),
  updated_by uuid references auth.users(id)
);

create table if not exists public.pecas_referencia (
  id uuid primary key default gen_random_uuid(),
  legacy_id bigint,
  nome text not null,
  peso numeric(12, 4) not null default 0,
  liga_fator numeric(10, 6) not null default 1,
  qtde_pecas integer,
  custo_lote numeric(14, 4),
  custo_unitario numeric(14, 4),
  foto_thumb text,
  fonte text,
  criado_label text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid references auth.users(id),
  updated_by uuid references auth.users(id),
  constraint pecas_referencia_nome_unique unique (nome)
);

create table if not exists public.peca_diamantes (
  id uuid primary key default gen_random_uuid(),
  peca_id uuid not null references public.pecas_referencia(id) on delete cascade,
  ordem integer not null default 0,
  quantidade integer not null default 1,
  ct numeric(12, 4) not null default 0,
  usd_por_ct numeric(12, 4) not null default 0,
  label text,
  table_index text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.peca_insumos_extras (
  id uuid primary key default gen_random_uuid(),
  peca_id uuid not null references public.pecas_referencia(id) on delete cascade,
  ordem integer not null default 0,
  nome text not null,
  quantidade numeric(12, 4) not null default 0,
  ct numeric(12, 4) not null default 0,
  custo_usd numeric(12, 4) not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.insumos (
  id uuid primary key default gen_random_uuid(),
  codigo text not null,
  descricao text,
  usd_por_ct numeric(12, 4) not null check (usd_por_ct >= 0),
  unidade text not null default 'CT' check (unidade in ('CT', 'UN')),
  por_unidade boolean not null default false,
  atualizado_label text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  created_by uuid references auth.users(id),
  updated_by uuid references auth.users(id),
  constraint insumos_codigo_unique unique (codigo)
);

create table if not exists public.fichas_contador (
  id uuid primary key default gen_random_uuid(),
  data_referencia text not null unique,
  valor_atual integer not null default 0 check (valor_atual >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  updated_by uuid references auth.users(id)
);

create table if not exists public.historico_alteracoes (
  id uuid primary key default gen_random_uuid(),
  tabela text not null,
  registro_id uuid,
  acao text not null check (acao in ('insert', 'update', 'delete', 'import')),
  dados_anteriores jsonb,
  dados_novos jsonb,
  usuario_id uuid references auth.users(id),
  created_at timestamptz not null default now()
);

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create or replace function public.set_actor_fields()
returns trigger
language plpgsql
as $$
begin
  if tg_op = 'INSERT' then
    new.created_by = coalesce(new.created_by, auth.uid());
  end if;
  new.updated_by = auth.uid();
  return new;
end;
$$;

create or replace function public.is_app_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1
    from public.app_user_roles r
    where r.user_id = auth.uid()
      and r.role = 'admin'
  );
$$;

create or replace function public.incrementar_fichas_contador(p_data_referencia text)
returns public.fichas_contador
language plpgsql
security definer
set search_path = public
as $$
declare
  row_result public.fichas_contador;
begin
  if auth.uid() is null then
    raise exception 'Usuário não autenticado';
  end if;

  insert into public.fichas_contador (data_referencia, valor_atual, updated_by)
  values (p_data_referencia, 1, auth.uid())
  on conflict (data_referencia)
  do update set
    valor_atual = public.fichas_contador.valor_atual + 1,
    updated_by = auth.uid(),
    updated_at = now()
  returning * into row_result;

  return row_result;
end;
$$;

drop trigger if exists set_updated_at_app_user_roles on public.app_user_roles;
create trigger set_updated_at_app_user_roles
before update on public.app_user_roles
for each row execute function public.set_updated_at();

drop trigger if exists set_updated_at_cotacoes on public.cotacoes;
create trigger set_updated_at_cotacoes
before update on public.cotacoes
for each row execute function public.set_updated_at();

drop trigger if exists set_actor_cotacoes on public.cotacoes;
create trigger set_actor_cotacoes
before insert or update on public.cotacoes
for each row execute function public.set_actor_fields();

drop trigger if exists set_updated_at_pecas_referencia on public.pecas_referencia;
create trigger set_updated_at_pecas_referencia
before update on public.pecas_referencia
for each row execute function public.set_updated_at();

drop trigger if exists set_actor_pecas_referencia on public.pecas_referencia;
create trigger set_actor_pecas_referencia
before insert or update on public.pecas_referencia
for each row execute function public.set_actor_fields();

drop trigger if exists set_updated_at_peca_diamantes on public.peca_diamantes;
create trigger set_updated_at_peca_diamantes
before update on public.peca_diamantes
for each row execute function public.set_updated_at();

drop trigger if exists set_updated_at_peca_insumos_extras on public.peca_insumos_extras;
create trigger set_updated_at_peca_insumos_extras
before update on public.peca_insumos_extras
for each row execute function public.set_updated_at();

drop trigger if exists set_updated_at_insumos on public.insumos;
create trigger set_updated_at_insumos
before update on public.insumos
for each row execute function public.set_updated_at();

drop trigger if exists set_actor_insumos on public.insumos;
create trigger set_actor_insumos
before insert or update on public.insumos
for each row execute function public.set_actor_fields();

drop trigger if exists set_updated_at_fichas_contador on public.fichas_contador;
create trigger set_updated_at_fichas_contador
before update on public.fichas_contador
for each row execute function public.set_updated_at();

create index if not exists cotacoes_created_at_idx on public.cotacoes (created_at desc);
create index if not exists pecas_referencia_nome_idx on public.pecas_referencia (nome);
create index if not exists peca_diamantes_peca_id_idx on public.peca_diamantes (peca_id, ordem);
create index if not exists peca_insumos_extras_peca_id_idx on public.peca_insumos_extras (peca_id, ordem);
create index if not exists insumos_codigo_idx on public.insumos (codigo);
create index if not exists historico_tabela_registro_idx on public.historico_alteracoes (tabela, registro_id, created_at desc);
