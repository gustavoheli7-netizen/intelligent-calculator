# Segurança — Passos Manuais No Painel

Estes passos não podem ser feitos por código; são configuração no painel do
Supabase (e, quando indicado, no Netlify).

## 1. Desabilitar cadastro público (signup)

Hoje qualquer pessoa pode criar conta e virar usuário autenticado. Depois da
mudança no `anthropic-proxy` (exige papel `admin`), isso já não permite mais
gastar crédito da API — mas ainda permite ler `cotacoes`, `insumos` e
`pecas_referencia` (RLS libera leitura pra qualquer autenticado). Se isso não
for desejado:

1. No painel do Supabase, vá em **Authentication → Providers** (ou
   **Authentication → Settings**, dependendo da versão do painel).
2. Desative **"Allow new users to sign up"** (ou equivalente "Enable email
   signup" / "Disable signups").
3. Salve. Contas só passam a existir se você mesmo criar em
   **Authentication → Users → Add user**.

## 2. Promover um usuário a `admin`

1. Crie o usuário (se ainda não existir) em **Authentication → Users → Add user**.
2. Copie o **User UID**.
3. No **SQL Editor**, rode (substitua o UID):

```sql
insert into public.app_user_roles (user_id, role)
values ('COLE_AQUI_O_ID_DO_USUARIO', 'admin')
on conflict (user_id) do update set role = excluded.role;
```

Sem o papel `admin`, o usuário consegue ler dados mas não consegue: salvar
cotação/peça/insumo, nem usar a leitura de ficha (Edge Function retorna 403).

## 3. Rodar as migrations de segurança

No **SQL Editor**, depois de `schema.sql` e `policies.sql`, rode em ordem:

1. `supabase/migrations/0001_anthropic_uso_diario.sql` — teto diário de
   leituras de ficha por usuário.
2. `supabase/migrations/0002_salvar_peca_completa.sql` (se já aplicada a
   tarefa de transação) — salvamento atômico de peça de referência.

## 4. Ajustar o teto diário de leituras (`ANTHROPIC_DAILY_LIMIT`)

O padrão é **50 leituras por usuário por dia** (além do limite de 20/minuto
que já existia). Para mudar:

```bash
supabase secrets set ANTHROPIC_DAILY_LIMIT=100
```

(troque `100` pelo valor desejado). Sem essa variável configurada, a Edge
Function usa 50 como padrão.

## 5. Camadas de defesa da leitura de ficha (`anthropic-proxy`)

Depois desta rodada de mudanças, uma chamada só chega até a Anthropic se,
nesta ordem:

1. o usuário estiver autenticado (`getUser()`);
2. o usuário tiver papel `admin` (`is_app_admin()` via RPC);
3. não tiver estourado 20 chamadas no último minuto (limite em memória,
   por usuário);
4. não tiver estourado o teto diário (`ANTHROPIC_DAILY_LIMIT`, contado na
   tabela `anthropic_uso_diario`).

## 6. Publish Directory no Netlify

Confirme em **Site settings → Build & deploy → Publish directory** que
aponta para `site-public` (é essa pasta que recebe o HTML gerado por
`npm run build:public` — ver `GUIA_SUPABASE.md`).
