# Checklist Manual De Testes

Use este checklist depois de configurar o Supabase e criar `config.js`.

1. Abra `fatt.html` e confirme que o tema visual continua igual.
2. Faça login com email e senha.
3. Recarregue a página e confirme que a sessão continua ativa.
4. Cadastre uma cotação de ouro e dólar.
5. Recarregue a página e confirme que a cotação permanece.
6. Abra a aba Cotações e exclua uma cotação depois de confirmar.
7. Cadastre um insumo manualmente.
8. Edite o insumo e confirme que a tabela atualiza.
9. Exclua um insumo e confirme que aparece a pergunta antes da exclusão.
10. Exporte insumos em JSON e CSV.
11. Importe insumos por JSON/CSV e confirme que não duplica códigos existentes.
12. Calcule uma peça com peso, liga, diamante e insumo extra.
13. Salve a peça de referência.
14. Recarregue a página e carregue a peça salva.
15. Abra em outro navegador, faça login e confirme que cotação, insumos e peças aparecem.
16. Use a aba Ficha sem configurar a Edge Function e confirme que aparece erro claro.
17. Configure a Edge Function e teste a leitura de uma ficha.
18. Confirme que a chave Anthropic não aparece no HTML, no console ou no localStorage.
19. Desligue a internet ou use uma URL Supabase inválida e confirme que o erro não é silencioso.
20. Teste usuário autenticado sem papel `admin`: deve conseguir consultar, mas não salvar/editar/excluir.
21. Teste usuário não autenticado: deve ver aviso de login/configuração.
22. Alterne tema claro/escuro, recarregue e confirme que a preferência foi preservada localmente.
23. Abra DevTools Console e confirme que não há erros inesperados.

## Reverificar Depois Desta Rodada De Mudanças

Antes de tudo: rode `supabase/migrations/0001_anthropic_uso_diario.sql` e
`supabase/migrations/0002_salvar_peca_completa.sql` no SQL Editor (ver
`SEGURANCA.md`) — sem isso, leitura de ficha e salvamento de peça vão falhar.

24. Usuário autenticado **sem** papel `admin`: clique em "Testar função
    segura" na aba Ficha deve retornar 403 ("Apenas administradores podem
    usar a leitura de fichas."), não deve conseguir chamar a Anthropic.
25. Usuário `admin`: force o contador a passar de 50 (ou baixe
    `ANTHROPIC_DAILY_LIMIT` pra 1 via `supabase secrets set` pra testar mais
    rápido) e confirme que a 51ª leitura retorna 429 com a mensagem de teto
    diário, não um erro genérico.
26. Salve uma peça de referência com diamantes e insumos; confirme que os
    itens aparecem certos ao recarregar. Se possível, simule uma falha (ex.:
    um insumo com nome inválido/nulo) e confirme que a peça NÃO fica com
    diamantes/insumos "órfãos" nem em estado parcial — o salvamento deve ser
    tudo ou nada.
27. Calcule uma peça com números conhecidos antes e depois de qualquer
    mudança futura de código perto de `calcular()`/`calcularFichas()` e
    confirme que o resultado não muda (a menos que a mudança seja
    intencional e confirmada).
28. Recarregue a página com uma sessão já logada e observe a aba
    Network/Console: `carregarDadosOperacionais()` deve rodar uma única vez
    no boot (sem duplicar a busca de cotações/peças/insumos).
29. Tente salvar uma peça com nome contendo `<script>` ou aspas, e um insumo
    com código contendo aspas; confirme que aparece como texto literal na
    tela (não executa nem quebra o layout) em "Peças Salvas", "Insumos
    Cadastrados" e no orçamento impresso.
30. Na aba "Peças Salvas", confirme que clicar no card, em "Carregar" e em
    "×" funciona normalmente (esse fluxo estava quebrado antes desta rodada
    para peças já salvas no Supabase — usar IDs em formato UUID).
31. Abra o app numa viewport de ~390px (ex. iPhone), tema claro e escuro, nas
    abas Calculadora, Ficha (com ao menos uma ficha em revisão), Insumos e
    Peças Salvas/Resultado por Ficha. Confirme que não há faixa/scroll
    horizontal e que as tabelas aparecem empilhadas (rótulo + valor) em vez
    de cortadas.
32. Navegue pelos formulários usando Tab/Shift+Tab e confirme que dá pra
    clicar em cada `<label>` pra focar o campo correspondente (login,
    cotação, peça, diamante, insumo, insumos cadastrados, campos da ficha).
33. Depois de editar `fatt.html`, rode `npm run build:public` e confirme que
    `site-public/index.html` fica idêntico (é esse arquivo que o Netlify
    publica — conferir Publish Directory no painel).
