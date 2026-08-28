# Intelligent Calculator

Calculadora de faturamento de joalheria com leitura de fichas por IA — precifica peças, controla cotações de metais e gemas, e extrai dados estruturados de ordens de produção fotografadas.

## Sobre

Joalherias calculam o preço de venda de uma peça combinando múltiplas variáveis voláteis ao mesmo tempo: cotação do ouro/prata do dia, câmbio, custo de gemas e insumos, mão de obra e margem. Fazer isso manualmente é lento e sujeito a erro. Este projeto resolve isso com uma calculadora que centraliza cotações, aplica as fórmulas de custo automaticamente e — usando IA multimodal — consegue ler a foto de uma ficha de produção em papel e devolver os dados já estruturados, prontos para o cálculo.

Este é um projeto de demonstração/portfólio, sem vínculo com nenhuma operação comercial real.

## Funcionalidades

- **Calculadora de faturamento**: cálculo de preço final a partir de cotação de metal, câmbio, gemas e insumos, com fatores de custo configuráveis.
- **Leitura de ficha por foto (IA multimodal)**: upload de uma foto de ficha de produção; a IA extrai código da peça, matéria-prima, quantidades e insumos em JSON estruturado, incluindo validação de confiança quando o texto está parcialmente ilegível.
- **Chat/interpretação de perguntas**: interface conversacional para consultar e ajustar dados via linguagem natural.
- **Cotações**: controle de cotação de metais (ouro, prata) e câmbio, por data.
- **Tabela de diamantes**: referência de preços por quilate/qualidade.
- **Insumos**: cadastro de insumos e seus custos.
- **Peças salvas (histórico)**: histórico de peças calculadas, com orçamento imprimível.
- **Autenticação e controle de acesso**: login via Supabase Auth, com papel de admin para liberar escrita.
- **Limite de uso de IA**: teto diário de chamadas à IA por usuário, para controle de custo.

## Tecnologias

- HTML/CSS/JavaScript vanilla (sem build step no frontend)
- [Supabase](https://supabase.com) — banco de dados Postgres, autenticação e Row Level Security (RLS)
- Supabase Edge Functions (Deno) como backend serverless
- [Claude (Anthropic API)](https://www.anthropic.com) — modelo `claude-sonnet-5`, usado para extração de dados de imagens (visão) e interpretação de linguagem natural

## Arquitetura

```
Frontend (fatt.html)
   │  chama supabase-js
   ▼
Supabase (Postgres + Auth + RLS)
   │  invoke('anthropic-proxy')
   ▼
Edge Function anthropic-proxy (Deno, servidor)
   │  usa ANTHROPIC_API_KEY (secret de servidor)
   ▼
Anthropic API (Claude)
```

O frontend nunca tem acesso à chave da Anthropic. Toda chamada de IA passa por uma Edge Function no Supabase, que:

1. Confere se o usuário está autenticado e tem papel de admin;
2. Aplica um limite diário de chamadas por usuário;
3. Só então repassa a requisição para a Anthropic usando a chave guardada como secret no servidor.

O acesso aos dados no Postgres é controlado por políticas de Row Level Security (RLS) — a chave `anon` exposta no frontend não dá acesso a nada que as políticas não permitam.

## IA

O modelo Claude é usado em dois pontos:

- **Visão computacional**: a aba "Ficha (foto)" envia a foto de uma ordem de produção e um prompt de sistema (`PROMPT_EXTRACAO`) que instrui o modelo a devolver **apenas JSON válido**, extraindo código da peça, matéria-prima e insumos — incluindo instrução explícita para marcar baixa confiança em vez de "adivinhar" quando o texto está parcialmente coberto ou ilegível.
- **Linguagem natural**: interpretação de perguntas do usuário sobre os dados cadastrados.

## Segurança

Este projeto utiliza exclusivamente dados sintéticos para fins de demonstração.

Nenhuma credencial real (chave de API, URL de projeto Supabase) está presente neste repositório. `config.js` (frontend) e os secrets da Edge Function (`ANTHROPIC_API_KEY`, `SUPABASE_URL`, `SUPABASE_ANON_KEY`) devem ser configurados localmente e nunca versionados — veja `config.example.js` e [`GUIA_SUPABASE.md`](GUIA_SUPABASE.md).

## Screenshots

> Interface real do projeto rodando localmente. Todos os dados são sintéticos — nenhuma cotação, ficha, preço ou credencial real.

### Calculadora

Cotação do dia (fino do ouro, câmbio e multiplicador), dados da peça e liga do ouro, com diamantes e insumos extras configuráveis linha a linha.

![Tela principal da calculadora](docs/images/calculadora.png)

### Resultado do cálculo

Composição detalhada do preço — ouro (`peso × fino × fator de liga × 1,34`), subtotal de diamantes (US$ → R$ pelo câmbio do dia) e insumos extras — com total geral e ações de salvar peça de referência ou gerar orçamento.

![Resultado detalhado do cálculo](docs/images/resultado.png)

### Leitura de ficha por IA (visão multimodal)

A partir da foto de uma ordem de produção, o Claude devolve os campos estruturados em JSON (ref, descrição, quantidade, composição com os códigos de matéria-prima). A tela de revisão detecta a liga do ouro, classifica cada linha (ouro / diamante / insumo) e **bloqueia o cálculo até o usuário resolver as pendências** — campos de baixa confiança ou insumos sem preço cadastrado.

![Tela de revisão da ficha extraída por IA](docs/images/leitura-ficha-ia.png)

### Tema claro

![Calculadora em tema claro](docs/images/tema-claro.png)

## Como executar

1. Clone o repositório.
2. Crie um projeto no [Supabase](https://supabase.com) e siga o passo a passo em [`GUIA_SUPABASE.md`](GUIA_SUPABASE.md) (schema, políticas RLS, usuário admin e deploy da Edge Function `anthropic-proxy`).
3. Copie `config.example.js` para `config.js` e preencha com a URL e a chave `anon` do seu projeto Supabase:
   ```bash
   cp config.example.js config.js
   ```
4. Sirva os arquivos estáticos localmente, por exemplo:
   ```bash
   npx serve .
   ```
5. Abra `fatt.html` no navegador e faça login com o usuário criado no Supabase.

Se editar `fatt.html`, rode `npm run build:public` antes de publicar — isso sincroniza `site-public/index.html` (pasta de publish do Netlify) a partir de `fatt.html`.

## Variáveis de ambiente

Este projeto não usa um arquivo `.env` tradicional no frontend — a configuração do cliente fica em `config.js` (gerado a partir de `config.example.js`, e ignorado pelo git):

```js
window.JO_SUPABASE_CONFIG = {
  SUPABASE_URL: "https://seu-projeto.supabase.co",
  SUPABASE_ANON_KEY: "sua-chave-anon-ou-publishable"
};
```

A chave da Anthropic (`ANTHROPIC_API_KEY`) fica apenas como *secret* de servidor na Edge Function, configurada via `supabase secrets set ANTHROPIC_API_KEY=...` — nunca no frontend.

## Autor

**Gustavo Heli**

- GitHub: [github.com/gustavoheli7-netizen](https://github.com/gustavoheli7-netizen)
- LinkedIn: [linkedin.com/in/gustavo-heli](https://www.linkedin.com/in/gustavo-heli/)
