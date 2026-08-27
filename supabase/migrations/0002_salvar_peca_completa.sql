-- Salvamento atômico de peça de referência (peça + diamantes + insumos).
-- Antes, o front-end fazia upsert da peça, depois delete dos filhos, depois
-- insert dos novos filhos, em chamadas HTTP separadas: se um insert falhasse
-- depois do delete, os diamantes/insumos anteriores eram perdidos. Esta RPC
-- faz tudo dentro de uma única transação plpgsql — se qualquer passo falhar,
-- tudo desfaz.

create or replace function public.salvar_peca_completa(
  p_peca jsonb,
  p_diamantes jsonb default '[]'::jsonb,
  p_insumos jsonb default '[]'::jsonb
)
returns uuid
language plpgsql
security definer
set search_path = public
as $$
declare
  v_peca_id uuid;
begin
  if not public.is_app_admin() then
    raise exception 'Apenas administradores podem salvar peças.';
  end if;

  insert into public.pecas_referencia (
    nome, peso, liga_fator, qtde_pecas, custo_lote, custo_unitario,
    foto_thumb, fonte, criado_label, legacy_id, created_by, updated_by
  )
  values (
    p_peca->>'nome',
    coalesce((p_peca->>'peso')::numeric, 0),
    coalesce((p_peca->>'ligaFator')::numeric, 1),
    nullif(p_peca->>'qtdePecas', '')::integer,
    nullif(p_peca->>'custoLote', '')::numeric,
    nullif(p_peca->>'custoUnitario', '')::numeric,
    p_peca->>'fotoThumb',
    p_peca->>'fonte',
    coalesce(p_peca->>'criado', to_char(now(), 'DD/MM/YYYY')),
    nullif(p_peca->>'legacyId', '')::bigint,
    auth.uid(),
    auth.uid()
  )
  on conflict (nome) do update set
    peso = excluded.peso,
    liga_fator = excluded.liga_fator,
    qtde_pecas = excluded.qtde_pecas,
    custo_lote = excluded.custo_lote,
    custo_unitario = excluded.custo_unitario,
    foto_thumb = excluded.foto_thumb,
    fonte = excluded.fonte,
    criado_label = excluded.criado_label,
    legacy_id = excluded.legacy_id,
    updated_by = auth.uid()
  returning id into v_peca_id;

  delete from public.peca_diamantes where peca_id = v_peca_id;
  delete from public.peca_insumos_extras where peca_id = v_peca_id;

  insert into public.peca_diamantes (peca_id, ordem, quantidade, ct, usd_por_ct, label, table_index)
  select
    v_peca_id,
    (item.idx - 1)::integer,
    coalesce((item.d->>'qty')::integer, 1),
    coalesce((item.d->>'ct')::numeric, 0),
    coalesce((item.d->>'usdPerCt')::numeric, 0),
    item.d->>'label',
    coalesce(item.d->>'tableIndex', '0')
  from jsonb_array_elements(p_diamantes) with ordinality as item(d, idx);

  insert into public.peca_insumos_extras (peca_id, ordem, nome, quantidade, ct, custo_usd)
  select
    v_peca_id,
    (item.idx - 1)::integer,
    coalesce(item.i->>'nome', 'Insumo'),
    coalesce((item.i->>'qty')::numeric, 0),
    coalesce((item.i->>'ct')::numeric, 0),
    coalesce((item.i->>'custoUsd')::numeric, 0)
  from jsonb_array_elements(p_insumos) with ordinality as item(i, idx);

  return v_peca_id;
end;
$$;

grant execute on function public.salvar_peca_completa(jsonb, jsonb, jsonb) to authenticated;
