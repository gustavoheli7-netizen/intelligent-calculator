# Guia Supabase Para A Calculadora

## 0. Fonte única do HTML

`fatt.html` é a fonte da verdade. `site-public/index.html` (o que o Netlify
publica) é **gerado** a partir dele — não edite `site-public/index.html`
diretamente. Depois de editar `fatt.html`, rode:

```bash
npm run build:public
```

Isso copia `fatt.html` para `site-public/index.html`. Faça isso antes de
commitar ou fazer deploy. `site-public/config.js` é um arquivo à parte
(gerenciado localmente, fora do controle de versão) e não é afetado por
esse script.

## 1. Project URL

No painel do Supabase, abra o projeto e vá em **Project Settings > API**. Copie o campo **Project URL**.

## 2. Chave anon/publishable

Na mesma tela, copie a chave **anon** ou **publishable**. Essa chave pode ficar no frontend porque as políticas RLS protegem os dados.

Nunca use a chave `service_role` no HTML.

## 3. Configurar `config.js`

O projeto já traz um `config.js` local com placeholders. Abra esse arquivo e preencha:

```js
window.JO_SUPABASE_CONFIG = {
  SUPABASE_URL: "https://seu-projeto.supabase.co",
  SUPABASE_ANON_KEY: "sua-chave-anon-ou-publishable"
};
```

O `config.js` está no `.gitignore` para evitar envio acidental.

## 4. Executar `schema.sql`

No Supabase, abra **SQL Editor**, crie uma query nova, cole o conteúdo de `supabase/schema.sql` e execute.

## 5. Executar `policies.sql`

Depois execute `supabase/policies.sql`. Ele ativa RLS e cria as regras de leitura/escrita.

## 6. Criar o primeiro usuário

Vá em **Authentication > Users > Add user**. Crie um usuário com email e senha.

Copie o **User UID** criado.

## 7. Tornar o usuário admin

Abra `supabase/seed.sql`, copie o comando comentado, substitua `COLE_AQUI_O_ID_DO_USUARIO` pelo UID e rode no SQL Editor.

Sem o papel `admin`, o usuário consegue ler, mas não consegue salvar alterações.

## 8. Configurar `ANTHROPIC_API_KEY`

Instale a Supabase CLI, faça login e vincule o projeto:

```bash
supabase login
supabase link --project-ref seu-project-ref
supabase secrets set ANTHROPIC_API_KEY=sua-chave-da-anthropic
```

A chave fica como secret no servidor. Ela não deve ser colocada no HTML, JavaScript ou Supabase público.

## 9. Publicar a Edge Function

Na pasta do projeto, rode:

```bash
supabase functions deploy anthropic-proxy
```

Depois disso, o navegador chama `anthropic-proxy` e a função chama a Anthropic.

## 10. Testar

Abra `fatt.html`, faça login e siga `TESTES.md`. Comece por cotações e insumos antes de testar leitura de ficha.

## 10.1 Publish Directory no Netlify

Confirme no painel do Netlify (Site settings → Build & deploy → Publish
directory) que ele aponta para `site-public`. Se estiver apontando para a
raiz do repositório, ajuste para `site-public` — é essa pasta que recebe o
HTML gerado por `npm run build:public`.

## 11. Desfazer Se Algo Der Errado

O histórico do `fatt.html` fica no git (`git log`, `git diff`). Para voltar a um estado anterior, use `git checkout <commit> -- fatt.html` e rode `npm run build:public` de novo.

No Supabase, você pode apagar as tabelas criadas se ainda estiver em teste. Não faça isso se já tiver dados importantes sem exportar backup antes.
