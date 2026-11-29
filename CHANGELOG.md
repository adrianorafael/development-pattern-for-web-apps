# Changelog

Todas as mudanças relevantes de **Development Pattern for Web Apps** são registradas aqui.

Formato: [Keep a Changelog](https://keepachangelog.com/pt-BR/1.1.0/).
Versionamento: [SemVer](https://semver.org/lang/pt-BR/), aplicado a esta skill do mesmo
jeito que a regra [R13](skills/development-pattern-for-web-apps/references/release-e-deploy.md)
exige dos aplicativos que ela ajuda a construir. "Quebrar" significa quebrar para quem
**usa** a skill: uma regra renumerada, uma referência removida, um contrato de template
alterado.

A versão aqui é a de `.claude-plugin/plugin.json` → `version`, o arquivo de configuração é
a fonte da verdade, do mesmo jeito que o `package.json` é para um app.

## [Não publicado]

## [2.4.0] - 2026-11-29

Uma auditoria de segurança num projeto N3 ou N4 já existente terminou sem o SkillSpector (NVIDIA)
e sem o `security-audit` (Cloudflare), e o relatório passou. Três pontos da skill
facilitaram isso; esta versão fecha os três. Versão MINOR: nenhuma regra muda de número,
mas N3 e N4 passam a exigir o que antes era só recomendado.

### Adicionado

- **Auditoria avulsa de projeto que já existe**, em `skills-do-ecossistema.md` §5, com
  linha própria na tabela do pipeline: decidir o nível, conferir o `skills-lock.json` e, em
  N3 e N4, `security-audit` em auditoria completa. Antes, as duas ferramentas só apareciam
  no bootstrap (uma vez por projeto) e no release.
- **Linha nova no roteamento do `SKILL.md`**: "Auditar a segurança, inclusive de app que já
  existe", nomeando `security-audit` e SkillSpector. A Fase 0 também passa a nomear as duas.
- Item no checklist de revisão (autenticação e autorização) apontando para o bloqueio em N3 e N4.
- RF-031, critério de aceite e CT-034 na spec desta skill.

### Alterado

- **Em N3 e N4, ausência bloqueia, não se anota.** Sem o SkillSpector e o `security-audit`
  rodados, o relatório de segurança sai como parcial e o portão não abre. Mudou no
  checklist de `skills-do-ecossistema.md`, na §2.1 (a revisão manual sem o CLI vale só em
  N1 e N2), no template do relatório de segurança, no papel `seguranca` e na Fase 6 de
  `fluxo-spec-driven.md`. Seguir sem eles é decisão da pessoa, registrada com o nome dela.
- O SkillSpector, com Python e `uv`, deixa de ser opcional em N3 e N4 (README e página).
- Para caber a linha nova no orçamento de 17.500 caracteres do `SKILL.md`: sai a frase de
  abertura sobre "tornar o chute estruturalmente difícil", a linha de roteamento de skills
  de terceiros deixa de listar os quatro fornecedores entre parênteses, e "Comandos e o que
  cada resposta decide" vira "Comandos".

## [2.3.2] - 2026-11-28

### Alterado

- **Um termo só: "teste unitário".** O teste que o desenvolvedor escreve junto com o código
  aparecia também como "teste isolado" em cinco pontos (R19 por extenso, a referência do
  squad, o título da seção 5 de `codigo-limpo-e-padroes.md`, o papel `desenvolvedor` e o
  README). O sentido não muda: teste unitário é do desenvolvedor, teste integrado é do QA.
  As entradas anteriores deste arquivo mantêm o texto da época.

## [2.3.1] - 2026-11-28

### Corrigido

- **Sai a contagem "42 boas práticas de segurança para vibecoding"** do README, da página e
  da spec (RF-020, critério de aceite e CT-021). A lista com os 42 itens e o lugar de cada um
  na skill nunca foi versionada, então o número não podia ser conferido por ninguém (R4). O
  conteúdo não muda: as práticas continuam cobertas e nomeadas. A entrada 2.0.0 deste
  arquivo mantém o número, por ser registro histórico.

## [2.3.0] - 2026-11-28

Correção geral depois de uma revisão completa da 2.2.0, feita por leitores independentes
(a R19 aplicada à própria skill). Versão MINOR: nenhuma regra muda de número e nenhuma
referência ou template sai, mas **comandos mudam**. Quem já usa a skill num app precisa
olhar os três primeiros itens de "Alterado".

### Corrigido

- **CLI do Supabase 3.x.** Desde a 3.0.0 (2026-11-02), `db push`, `db dump`, `db reset`,
  `migration list` e `migration repair` agem no banco **local** por padrão, e o projeto
  hospedado exige `--remote`. A skill ensinava o comportamento da 2.x: num app novo,
  `npm run db:migrate` não migrava o projeto e o `db dump` copiava o banco local. Todos os
  comandos foram relidos na ajuda do CLI 3.4.0 e reescritos.
- **Migração dentro do build** deixou de ser apresentada como opção: contrariava a R10 e a
  R14 (rodava sem portão, sem backup e em cada Preview).
- **Cookie de sessão**: o checklist e o roteiro exigiam `HttpOnly`, que o `@supabase/ssr`
  não usa por projeto. O caso `CT-SEC-018` reprovava sempre, ou alguém forçava a flag e
  quebrava o login.
- **Laço infinito no exemplo de exclusão de conta** da linha de base de segurança: a
  listagem do Storage devolvia pastas, que o `remove` não apaga.
- **Hook `pre-commit`**: procurava os scanners num caminho que só existe neste repositório
  e, no app, só avisava "varredura pulada". Agora falha fechado.
- **Scanners com uma pasta como argumento** devolviam "Limpo" sem varrer nada. Agora varrem
  a pasta, e caminho que não existe é erro (código 2).
- **`scan-secrets.sh --stdin`** acusava também a linha removida de um diff, o que bloqueava
  o commit que apaga um segredo.
- **Hook `commit-msg`**: a alternativa "AI", com busca sem diferenciar caixa, recusava
  coautor humano com "ai" no nome ou no e-mail. Agora só casa a palavra inteira.
- **Receita de limpeza de histórico** em `git-e-publicacao.md`: não cobria "Generated
  with", diferenciava caixa e apagava coautor humano.
- **Roteiro de QA**: pressupunha os usuários A e B, que o seed não criava. `npm run
  db:seed:exemplos` passa a criá-los, com senha vinda de `QA_SENHA_DE_TESTE`, e recusa
  rodar em produção.
- **Troca de coluna em três releases** em todo lugar: README e página ensinavam dois, o que
  quebra no rollback.
- **Route Handler de exemplo** sem a conferência de origem que a própria referência exige.
- **Squad**: o verificador independente de N1 não existia como papel; as restrições de
  ferramenta dos papéis eram só texto; a varredura das skills não cobria o commit de fato
  instalado; a ordem das fases pedia um preview que ainda não existia; faltavam registro
  único de defeito, árbitro e limite de voltas.
- **Três erros técnicos** em `codigo-limpo-e-padroes.md`: estado de módulo no serverless, a
  explicação do `(select auth.uid())` e o `Promise.all` sem a ressalva da conexão direta.
- **`SKILL.md`**: os níveis N1 a N4 e o tamanho do squad de cada um agora estão nele; as
  regras R3, R7, R9, R10, R13, R15, R17, R18 e R19 voltaram a dizer, na própria linha, o
  que um agente precisa para não violá-las.
- Referências que ficaram com redação de agente único na 2.2.0 (release, fluxo, checklist,
  roteiro, git), contagens e seções citadas erradas, rodapé da página em 2.1.0.

### Alterado

- **Scripts do app** (`package.json`): `db:migrate` é `supabase db push --remote`,
  `db:migrate:conferir` leva `--remote --dry-run`, `db:status` é `supabase migration list
  --remote` e `db:reset:local` é `supabase db reset`. `--linked` e `--local` saem de todos
  os exemplos: estão depreciados na 3.x.
- **Produção é nomeada no comando** (`--remote=SEU-PROJECT-REF-DE-PRODUCAO`), e a pasta
  nunca mais é vinculada ao projeto de produção.
- **`VERCEL_TOKEN` vive em `.env`**, não em `.env.local`, que o `vercel env pull` reescreve.
  O token nunca vai na linha de comando.
- **Scanners no app ficam em `scripts/scan/`**: a Fase 0 copia os quatro para lá, e hooks,
  papéis e referências os chamam por esse caminho.
- **Papéis**: restrição por `disallowedTools` (nenhum papel de leitura edita arquivo, e só a
  segurança pode delegar, para a auditoria completa); descrições com até 200 caracteres.
- **Mudança trivial** dispensa a spec e o squad, e só isso: a lista de regras que continuam
  valendo foi escrita.
- **Fase 0 uma vez por projeto**; skills e plugins conferidos no bootstrap e no início de
  cada ciclo de release. Em N1 nenhuma skill externa é obrigatória.
- **Core Web Vitals**: LCP e CLS medidos em laboratório no preview; INP e percentil 75 só
  com visitas reais, depois do deploy.
- **Piso de segurança com dezoito itens (P1 a P18).** A R7 já dizia que limite de taxa,
  CORS restrito, teto de gasto e minimização de dado pessoal eram piso, mas a lista parava
  no P14. Os quatro viraram P15 a P18, e "rate limit simples" saiu dos acréscimos de N1.
- **`seed.ts.template`**: `--com-exemplos` cria os usuários de teste A e B e os chamados
  deles (5 e 2). O administrador deixa de receber chamados de exemplo.
- **`proxy.ts.template`** ganha a canonicalização de caixa (308 para minúsculas) que a
  referência de rotas descrevia num arquivo à parte; a recuperação de senha deixa de pôr o
  token no caminho da URL.
- **Driver `postgres` fixado em `^3.4.9`**: a 4.x já existe e não foi conferida.
- **Revisor humano em N3 e N4**: uma regra só. Projeto de uma pessoa: ela assina como
  revisora e a spec registra o risco aceito.
- Fotografia de versões refeita em 2026-11-28 (next 16.4.6, supabase CLI 3.4.0, vercel CLI
  68.0.0, entre outras). As citações de linha de `.d.ts` continuam valendo para a versão
  escrita ao lado de cada uma.

### Adicionado

- **Papel `verificador`**: o verificador único de N1, que faz QA, segurança e revisão num
  contexto que não escreveu o código. São nove definições em `assets/agents/`.
- **`tests/scanners.sh`**: os scanners e os hooks contra exemplos bons e ruins, gerados na
  hora, cobrindo os casos da spec que citavam fixtures que não existiam.
- **`tests/consistencia.sh`**: contagens, versão única, orçamento do `SKILL.md`, cabeçalho
  dos papéis, links e comandos que não podem voltar.
- **Workflow `verificar.yml`**: roda os dois testes e os scanners a cada push e pull request.
- Casos novos e alinhados no roteiro, registro de defeito `DEF-nnn` com teto de três voltas,
  e o texto de passagem para quem trabalha sem subagentes.

## [2.2.0] - 2026-11-27

A skill passa a trabalhar em **squad multiagente**: oito papéis especialistas, conduzidos
pela sessão principal, em que quem escreve nunca aprova. Versão MINOR: as regras R1 a R18
mantêm o número, e só a R12 foi ampliada; nenhuma referência ou template foi removido; as
três regras novas e os papéis são acréscimos.

### Adicionado

- **R19: squad de especialistas, e quem escreve não aprova.** Arquiteto, desenvolvedor,
  designer de UX, QA, segurança, revisor de código, documentador e release, cada um com
  fronteira, o que pode tocar, o que devolve e o que é proibido. O desenvolvedor escreve o
  teste isolado; o QA, que não escreveu o código, escreve e roda o de integração; a
  segurança tenta derrubar os dois. O squad cresce com o nível N1 a N4, mas em todo nível o
  contexto que verifica não é o que escreveu. Funciona com subagentes do Claude Code, com
  agent teams (experimental, ligado pela pessoa) e, em qualquer outro agente, com sessões
  sequenciais. Referência nova `squad-multiagente.md`.
- **Oito definições de papel** em `assets/agents/`, publicadas pelo plugin pela chave
  `agents` do `plugin.json` e copiáveis para `.claude/agents/` do app.
- **R20: código limpo, em camadas, com padrão de projeto só onde resolve um problema.**
  Repositório, fábrica, comando, estratégia por mapa, adaptador, componente composto e
  variantes, cada um ligado ao lugar do stack onde aparece; desempenho no código; como o
  desenvolvedor escreve o teste unitário. Referência nova `codigo-limpo-e-padroes.md`.
- **R21: interface usável, acessível e rápida.** As dez heurísticas de Nielsen como
  perguntas de revisão, os princípios da Gestalt traduzidos em Tailwind, os critérios da
  WCAG 2.2 AA que a lista anterior não cobria (alvo de toque, foco não encoberto,
  autenticação acessível, contraste de não texto) e o orçamento dos Core Web Vitals.
  Referência nova `interface-usavel-e-acessivel.md`.
- **Skills do ecossistema**, instaladas do repositório original e mantidas atualizadas:
  [NVIDIA/SkillSpector](https://github.com/NVIDIA/SkillSpector),
  [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill),
  [supabase/agent-skills](https://github.com/supabase/agent-skills) e
  [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills). Toda skill e todo
  plugin são varridos com o SkillSpector antes de instalar e a cada atualização, com o commit
  em `skills-lock.json`, e ficam abaixo das regras da skill. Referência nova
  `skills-do-ecossistema.md`.
- **Referência `regras-na-integra.md`**, com o texto completo das vinte e uma regras.
- **Três templates**: `plano-do-squad.template.md` (`docs/squad.md`),
  `manutencao.template.md` (`docs/manutencao.md`, para quem vai evoluir o sistema) e
  `relatorio-de-seguranca.template.md` (o relatório de segurança de cada release).
- Casos `CT-UI-013` a `CT-UI-019` no modelo do roteiro: alvo de toque, foco não encoberto,
  login com gerenciador de senha, contraste de não texto, cor como único sinal, Core Web
  Vitals no celular e a checagem de heurísticas e Gestalt.
- Script `test:integration` separado de `test` no `package.json` de referência: unitário é
  do desenvolvedor e não precisa de banco; integração é do QA. O teste de sincronia do
  `.env.example` muda de `tests/env.test.ts` para `tests/unit/env.test.ts`, para continuar
  rodando com `npm test`.

### Alterado

- **R12** passa a cobrir skill e plugin de terceiro, não só pacote do npm.
- **Pipeline** com um dono por fase; a Fase 4 roda QA, segurança, revisor e designer em
  paralelo, e o defeito volta ao desenvolvedor.
- **Fase 0** instala ou atualiza as skills do ecossistema, dimensiona o squad e pergunta
  quem executa o QA no preview incluindo o papel de QA.
- **`SKILL.md` dentro do orçamento do formato Agent Skills**: descrição com 1.020 caracteres
  (tinha 2.803; o limite é 1.024), e corpo de 31 mil para cerca de 17 mil caracteres, perto
  dos 5.000 tokens recomendados. Nada foi apagado, só mudou de lugar: cada regra ficou numa
  linha e o texto integral foi para a referência nova `regras-na-integra.md`; o detalhe da
  Fase 0 e o texto completo de "Como esta skill é usada" foram para `fluxo-spec-driven.md`;
  os cinco movimentos antialucinação para `protocolo-de-verificacao.md` §0; o exemplo da R5
  para a abertura de `sql-e-acesso-a-dados.md`; a lista completa de "Falando com o usuário"
  para `checklist-de-revisao.md` §9a; a tabela de modos de falha para o mesmo checklist §10,
  com onze linhas novas.
- **`when_to_use`** no `SKILL.md`, campo do Claude Code que devolve os gatilhos que não
  couberam na descrição (Cowork, prompt injection, TSDoc, CHANGELOG, travessão, vibecoding e
  outros), dentro do limite de 1.536 caracteres somados.
- Matriz de documentação, `AGENTS.template.md`, fluxo guiado por spec, roteiro de testes e
  referência do agente apontam para os papéis e para os documentos novos.

### Corrigido

- Uma linha da tabela de roteamento do `SKILL.md` estava quebrada: "Fazer commit…" ficou sem
  destino, e "Preparar a pasta de trabalho do agente…" apontava para dois arquivos.

## [2.1.0] - 2026-10-10

### Adicionado

- **Plugins do stack no bootstrap.** Ao iniciar um projeto, a Fase 0 instala ou atualiza
  quatro plugins do Claude Code, sempre do repositório original no GitHub e seguindo o
  README de cada um: [vercel/vercel-plugin](https://github.com/vercel/vercel-plugin),
  [supabase-community/supabase-plugin](https://github.com/supabase-community/supabase-plugin),
  [ChromeDevTools/chrome-devtools-mcp](https://github.com/ChromeDevTools/chrome-devtools-mcp)
  e [pbakaus/impeccable](https://github.com/pbakaus/impeccable). O `SKILL.md` avisa que o
  `npx plugins add vercel/vercel-plugin` instala, no Claude Code, a partir do marketplace
  oficial da Anthropic, e indica o caminho pelo repositório da Vercel.

## [2.0.0] - 2026-10-10

A skill passa a ser dedicada **só a apps Next.js com Supabase, publicados na Vercel**, e
passa a cobrir uma lista de 42 boas práticas de segurança para vibecoding. Versão MAJOR
porque quem usava a trilha PHP perde as referências, os templates e duas regras que
dependiam dela. Os identificadores das regras (`R1` a `R18`) foram mantidos: R9 e R10
mudaram de conteúdo no mesmo número, para não quebrar referências cruzadas.

### Removido

- **A trilha HTML5 + PHP + MySQL na Hostinger**, inteira: a referência de stack, o Wizard de
  instalação, o painel de atualização por pacote ZIP, os padrões PHP do
  `scan-sql-injection.sh` e todos os exemplos de PHP nas outras referências.
- **Três referências** (`stack-php-mysql.md`, `wizard-de-instalacao.md`,
  `pacotes-de-atualizacao.md`) e **sete templates** (`Database.php`, `config.example.php`,
  `gitignore.php`, `htaccess`, `install-wizard.php`, `updater.php`, `update-manifest.json`).
- **A pergunta "Trilha"** do bootstrap, que passa a ter seis perguntas para todo projeto.
- **Autenticação feita do zero** como caminho recomendado: o hash de senha com `scrypt`, a
  tabela de sessões própria e o seed com hash local saem. Quem guarda a senha é o Supabase
  Auth.

### Alterado

- **Supabase é o banco padrão**, contratado pelo Marketplace da Vercel: Postgres com RLS,
  Supabase Auth para login e Supabase Storage com bucket privado para arquivos.
- **R5** escrita para o cliente do Supabase (métodos tipados; a armadilha de montar string
  em `.or()`/`.filter()`; `.rpc()` e funções `security definer`) e para SQL direto com o
  driver `postgres`. O `scan-sql-injection.sh` passa a acusar `.or(`/`.filter(` com
  interpolação.
- **R7** passa a nomear o piso: login pelo Supabase Auth, RLS em toda tabela, Storage
  privado, CORS restrito, debug desligado em produção, backup com restauração ensaiada,
  teto de gasto em API paga e coleta mínima de dado pessoal.
- **R9 redefinida: o ambiente é validado e o app sobe do zero.** `lib/env.ts` valida as
  variáveis com Zod; `vercel env pull`, as migrações do Supabase CLI e `npm run db:seed`
  deixam um clone limpo funcionando, com o administrador criado pelo Auth Admin API e o
  papel em `app_metadata`. Referência nova: `bootstrap-do-ambiente.md`.
- **R10 redefinida: toda migração é compatível com a versão anterior do código**, porque o
  Instant Rollback da Vercel volta o código e não o banco. Migrações do Supabase CLI em
  `supabase/migrations/`, aplicadas com `supabase db push` antes da promoção, em
  expand → migrate → contract; preview por Supabase Branching; backup periódico e
  restauração ensaiada. Referência nova: `migracoes-e-rollback.md`.
- **R12** passa a cobrir o agente, não só o código: resumo legível do diff para a pessoa
  antes do portão, recusa de solução que desliga proteção, pacote conferido antes de
  instalar, pasta isolada, comandos revisados e prompt injection.
- **R14** passa a descrever só a Vercel, com revisão humana no portão quando o app trata
  pagamento ou dado sensível.
- **R15** troca o exemplo negativo para `/users/new` e `/usuarios?acao=novo`: no App Router a
  pasta é a URL, e a regra vale para o nome dela.
- **R13 passa a tratar documentação como parte da entrega:** código sem documentação
  adequada e atualizada não está concluído. `documentacao-do-projeto.md` ganha os princípios
  (escrever para quem nunca viu o projeto, explicar o porquê, profundidade proporcional ao
  porte, nenhum documento vazio), comentários no código, TSDoc nas funções públicas,
  dependências com motivo registrado, API, banco de dados, arquitetura e decisões,
  segurança, a verificação obrigatória depois de toda mudança (com busca no projeto pelo
  nome do que mudou) e o relatório de documentação ao fim de cada entrega.
- **`scan-doc-sync.sh`** passa a apontar `TODO` sem descrição, código comentado, exportação
  sem TSDoc, variável lida no código e ausente do `.env.example` (e o contrário),
  dependência sem registro no CHANGELOG, e rota, migração ou código de segurança mudados
  sem o documento correspondente em `docs/`.
- **Os templates TypeScript** da skill passam a seguir a própria regra: TSDoc nas
  exportações e comentários só onde explicam o porquê.
- **Hooks de pre-commit** passam a ser oferecidos e instalados com o sim do usuário, nos dois
  lugares que antes se contradiziam.
- **O roteiro do Cowork** deixa de pedir o segredo de bypass da Deployment Protection pela
  conversa.
- **`scan-secrets.sh`** passa a reconhecer as chaves do Supabase (`sb_secret_`) e variáveis
  secretas com prefixo `NEXT_PUBLIC_`.
- Referências atualizadas para **Next.js 16**: `proxy.ts` no lugar de `middleware.ts`, e
  `next lint` e a chave `eslint` do `next.config` que deixaram de existir. Versões conferidas
  em 2026-10-10: next 16.4.0, tailwindcss 4.3.3, vercel 63.1.2, supabase (CLI) 2.120.0,
  @supabase/supabase-js 2.117.3, @supabase/ssr 0.12.7, zod 4.6.5.
- `schema.sql` e `migration.sql` convertidos para Postgres no formato do Supabase CLI.

### Adicionado

- **Referência nova `agentes-e-ferramentas-de-ia.md`**: pasta isolada, revisão de comandos
  antes de aprovar, prompt injection, e segredo que nunca passa pela conversa.
- **Seções novas** nas referências existentes: antes de instalar um pacote, lockfile e
  `npm ci`, commits pequenos a cada passo verde, proteções desligadas, RLS, Storage do
  Supabase, CORS, teto de gasto, debug em produção, dados pessoais e LGPD, mapa do OWASP
  Top 10, revisão humana para nível N3 ou acima, e o teste "como um estranho".
- **Piso de segurança** com dois itens novos: P13 (RLS em toda tabela) e P14 (backup com
  restauração ensaiada).
- **Casos de teste novos:** CT-SEC-031 a 033 (RLS e Storage), CT-MIG-011 (restauração) e
  CT-LGPD-001 a 004.
- **Treze templates:** `env.ts` (validação das variáveis), `seed.ts` (administrador inicial),
  `next.config.ts` (cabeçalhos de segurança e redirects 301), `supabase-server.ts` e
  `supabase-browser.ts` (clientes do Supabase), `proxy.ts` (renovação de sessão),
  `politicas-rls.sql` (RLS e Storage), `dependabot.yml`, e cinco documentos de `docs/`:
  `arquitetura.md` (visão geral com diagrama Mermaid), `decisao.md` (registro de decisão:
  contexto, decisão, alternativas, consequências), `seguranca.md` (autenticação, proteções
  ativas, ações manuais fora do código, como reportar vulnerabilidade),
  `banco-de-dados.md` (tabelas, relacionamentos, quem lê e altera cada dado, migrações) e
  `api.md` (Route Handlers e Server Actions que mudam estado).

## [1.0.0] - 2026-09-06

Primeira versão.

### Adicionado

- **`SKILL.md`** com as dezoito regras inegociáveis e o pipeline de oito fases com três
  portões de aprovação (spec, push, deploy), mais o bootstrap de seis perguntas.
- **Duas trilhas de stack:** HTML5 + PHP 8 + MySQL na Hostinger, e Next.js (App Router) +
  Tailwind na Vercel: cada uma com layout de projeto, convenções e armadilhas verificadas.
- **R5. SQL sempre parametrizado**, com a referência mais longa do conjunto: PDO
  configurado corretamente (`ATTR_EMULATE_PREPARES => false`), `LIKE`, `IN (...)`,
  `ORDER BY` dinâmico por allowlist, paginação, transações, e o equivalente em
  `postgres`/`mysql2`/Prisma/Drizzle.
- **`scan-sql-injection.sh`**: varredura de SQL concatenado em PHP e JS/TS, com verificação
  estrutural de `new PDO(` sem `ATTR_EMULATE_PREPARES => false`. Toda interpolação em SQL
  passa a exigir o marcador `scan-sql:allow` citando a allowlist que a justifica.
- **`scan-secrets.sh`**: credenciais de banco, chaves de API (Stripe, AWS, GitHub, Google,
  SendGrid, Resend, Mercado Pago, OpenAI/Anthropic), JWT, chaves privadas, CPF/CNPJ, e
  verificações estruturais de arquivos sensíveis rastreados pelo Git.
- **R9. Wizard de instalação** para todo app PHP+MySQL, com esqueleto executável em arquivo
  único: verificação de dependências item a item com instrução de correção, teste de conexão
  com tradução dos erros do MySQL, criação idempotente do schema ou limpeza e recriação com
  confirmação escrita, criação do administrador, gravação da configuração fora do webroot e
  autotrancamento.
- **R10: painel de atualização por pacote ZIP**, com `manifest.json` versionado, conferência
  de `sha256` por arquivo, defesa contra *zip slip* em quatro camadas, allowlist de extensões
  e pastas de destino, migrações SQL ordenadas e idempotentes, backup, rollback automático e
  modo manutenção com expiração.
- **R15: a URL é interface, não caminho de arquivo.** Referência dedicada com as sete
  convenções de nomenclatura (`/cadastrar-novo-usuario`, nunca `/usuarios/cadastro.php`), o
  roteador PHP completo com canonicalização e 301, o mapeamento pasta→URL do App Router, o
  helper `rota()`, a geração de slug, os redirects em `next.config.ts`, uma tabela de tradução
  de URLs antigas e treze casos de teste.
- **R16: build quebrado se conserta com o log na mão.** Referência dedicada para conectar
  o agente à conta da Vercel (MCP, CLI ou API REST, com o token fora do repositório),
  obter o log do deploy que falhou, classificar a falha como de **código** ou de
  **ambiente**, reproduzir com `vercel build`, corrigir a causa raiz e empurrar **um**
  commit por volta, com teto de três voltas e escalonamento com hipótese e pedido
  concreto. Traz a taxonomia de falhas de build da Vercel, a lista do que é proibido fazer
  para ficar verde (`ignoreBuildErrors`, `@ts-ignore`, teste apagado, commit vazio) e um
  template de registro do ciclo.
- **R17: o texto é escrito na língua de quem usa, e nunca entrega que foi gerado.**
  Referência dedicada com o protocolo de pesquisa do domínio antes da primeira frase de
  interface (o protocolo e as cinco dimensões a extrair de qualquer setor, sem dossiês
  prontos: um dossiê congelado envelhece parecendo autoritativo e convida a pular a
  pesquisa), a proibição do travessão com tabela de substituição, a lista das muletas, os
  padrões de botão, mensagem de erro, estado vazio e confirmação destrutiva, e as regras de
  justificação com hifenização. Acompanha o `scan-linguagem.sh`, que em Markdown ignora o
  que está entre crases, onde o caractere está sendo citado e não usado.
- **R13: documentação viva, no mesmo commit da mudança.** Referência dedicada com o
  inventário do que um projeto deste padrão documenta (README, CHANGELOG, `AGENTS.md`,
  specs, roteiro e dados de teste, `.env.example`, schema e migrações, manifesto do pacote,
  arquivo de versão, página) e uma matriz de mudança → documento que decide o que cada tipo
  de alteração obriga a atualizar, com a linha "refatoração sem mudança visível" existindo
  de propósito para respaldar o "esta não precisa". Acompanha o `scan-doc-sync.sh`, que lê o
  staging e separa o que a matriz pede (`[PEDE]`) do que depende de julgamento (`[OLHE]`).
- **R18: nenhuma atribuição de IA nos artefatos do projeto.** Nada de `Co-Authored-By`,
  "Generated with", link de sessão ou "Assisted-By" em commit, pull request, README, página
  ou comentário de código, em duas camadas: desligar a inserção automática na configuração
  da ferramenta (no Claude Code, os três campos de `attribution` em `settings.json`, o
  terceiro deles suprimindo o link de sessão que sessões web acrescentam sozinhas) e o hook
  `commit-msg`, que recusa a mensagem e mostra a linha ofensora. A referência traz os
  comandos de auditoria do histórico existente e o de reescrita com `git filter-branch`,
  com o aviso de que reescrever histórico já publicado quebra o clone de quem já baixou.
- **R11: roteiro de testes para o Claude Cowork** em toda entrega: seis suítes (fumaça,
  funcional, integração, segurança, interface, regressão), matriz de rastreabilidade
  requisito × caso, registro de execução, catálogo de payloads de SQL injection, XSS, IDOR,
  CSRF e upload, e a regra de que todo defeito corrigido vira caso de regressão.
- **R7: linha de base de segurança** com doze itens de piso obrigatórios em qualquer
  projeto, e quatro níveis (N1 vitrine → N4 pagamento) que só acrescentam, nunca removem.
- **R2: repositório privado por padrão**, com a lista de verificação do histórico completo
  antes de tornar qualquer repositório público.
- **20 templates** prontos para copiar, entre eles `Database.php`, `db.ts`, o Wizard, o
  instalador de pacotes, `schema.sql`, `migration.sql`, `manifest.json`, `.htaccess`
  endurecido, os hooks `pre-commit` e `commit-msg`, o roteiro de testes, o registro de
  correção de build, a spec e o `AGENTS.md` de projeto.
- Página do projeto em `docs/`, publicada no GitHub Pages pelo CI: **Tailwind compilado**
  (não CDN), com **modo claro como padrão e modo escuro opcional** por classe, persistido em
  `localStorage` e aplicado antes da primeira pintura. A linguagem visual segue o site do
  Tailwind: coluna emoldurada por réguas verticais com hachura diagonal nas margens,
  marcadores em cruz nas divisórias, cabeçalhos alinhados à esquerda, blocos de código
  sempre escuros com barra de nome de arquivo, botão primário sólido quase preto e Inter
  como tipografia. Verificada em 1440 px e 375 px nos dois temas, sem rolagem horizontal e
  sem erro de console.
