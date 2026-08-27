-- Teto diário de leituras de ficha (chamadas à Anthropic) por usuário.
-- Defesa em camada: a Edge Function anthropic-proxy já passa a exigir papel
-- admin (ver supabase/functions/anthropic-proxy/index.ts); esta tabela e RPC
-- limitam quantas leituras por dia mesmo um admin pode disparar, contendo
-- o estrago de uma credencial vazada ou script fora de controle.

create table if not exists public.anthropic_uso_diario (
  user_id uuid not null references auth.users(id) on delete cascade,
  data_referencia text not null,
  contagem integer not null default 0 check (contagem >= 0),
  updated_at timestamptz not null default now(),
  primary key (user_id, data_referencia)
);

alter table public.anthropic_uso_diario enable row level security;

drop policy if exists "anthropic_uso_select_own_or_admin" on public.anthropic_uso_diario;
create policy "anthropic_uso_select_own_or_admin"
on public.anthropic_uso_diario
for select
to authenticated
using (user_id = auth.uid() or public.is_app_admin());

-- Sem policy de insert/update/delete: a única forma de escrever nesta
-- tabela é via a função security definer abaixo.

create or replace function public.registrar_uso_anthropic(p_data_referencia text)
returns public.anthropic_uso_diario
language plpgsql
security definer
set search_path = public
as $$
declare
  row_result public.anthropic_uso_diario;
begin
  if auth.uid() is null then
    raise exception 'Usuário não autenticado';
  end if;

  insert into public.anthropic_uso_diario (user_id, data_referencia, contagem)
  values (auth.uid(), p_data_referencia, 1)
  on conflict (user_id, data_referencia)
  do update set
    contagem = public.anthropic_uso_diario.contagem + 1,
    updated_at = now()
  returning * into row_result;

  return row_result;
end;
$$;

grant execute on function public.registrar_uso_anthropic(text) to authenticated;
