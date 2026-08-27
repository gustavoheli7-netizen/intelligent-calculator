# Supabase

Arquivos desta pasta:

- `schema.sql`: cria tabelas, índices, funções e triggers.
- `policies.sql`: ativa RLS e cria políticas de acesso.
- `seed.sql`: exemplo opcional e comando comentado para promover o primeiro usuário a admin.
- `migrations/`: alterações incrementais (tabelas/RPCs novas), aplicadas em ordem numérica depois do setup inicial.
- `functions/anthropic-proxy`: Edge Function que chama a Anthropic sem expor a chave no navegador.

Ordem recomendada no Supabase SQL Editor:

1. Execute `schema.sql`.
2. Execute `policies.sql`.
3. Execute cada arquivo em `migrations/` em ordem numérica (se existir a pasta).
4. Crie um usuário em Authentication.
5. Copie o ID do usuário e rode o comando comentado no `seed.sql` para dar papel `admin`.

Não coloque `service_role` no frontend. O arquivo `config.js` deve conter apenas Project URL e anon/publishable key.
