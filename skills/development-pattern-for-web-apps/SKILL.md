---
name: development-pattern-for-web-apps
description: "Padrão para construir apps web pessoais em Next.js (App Router) + Tailwind + Supabase na Vercel com agentes de IA. Carregue ANTES de especificar, escrever, revisar, testar, documentar, publicar ou implantar código destes apps. Impõe 21 regras: SQL parametrizado, RLS em toda tabela, segredos fora do repositório e do chat, spec com portão de aprovação, nenhuma API inventada, squad multiagente em que quem escreve não aprova (arquiteto, desenvolvedor, UX, QA, segurança, revisor, documentador, release), código limpo e padrões de projeto, usabilidade, Gestalt, WCAG 2.2 AA e Core Web Vitals, teste unitário do desenvolvedor e integrado do QA, roteiro de QA para o Claude Cowork, migração compatível com rollback, deploy nomeado, documentação técnica e de manutenção, skills oficiais da Vercel, Supabase, Cloudflare e NVIDIA atualizadas e varridas, nenhuma atribuição de IA. Dispare em: Next.js, Vercel, Supabase, RLS, Tailwind, migração, deploy, build quebrado, QA, segurança, LGPD, acessibilidade, UX, subagente, squad."
when_to_use: "Também em: Claude Cowork, roteiro de testes, prompt injection, Server Action, SQL injection, rollback, variável de ambiente, preview deploy, rotas amigáveis, texto da interface, microcopy, travessão, README, TSDoc, CHANGELOG, ADR, co-authored-by, vibecoding, Gestalt, WCAG, Core Web Vitals, agent team, SkillSpector, skill de terceiro."
license: MIT
---

# Development Pattern for Web Apps

Guarda-corpo para construir **aplicações web pessoais** com agentes de IA, num stack só:
Next.js (App Router) + React + TypeScript, Tailwind CSS com tokens do tema, Supabase
(Postgres com RLS em toda tabela, Auth, Storage privado) contratado pelo Marketplace da
Vercel, publicado na Vercel (Production, Preview por ramo, Development local).

Versões conferidas com `npm view` em 2026-10-10: next 16.4.0, react 19.3.0, tailwindcss
4.3.3, vercel (CLI) 63.1.2, supabase (CLI) 2.120.0, @supabase/supabase-js 2.117.3,
@supabase/ssr 0.12.7, zod 4.6.5. É uma fotografia, não um contrato: confira a versão do
projeto antes de codar (R4).

O trabalho dela é tornar o chute **estruturalmente difícil**: toda função, prop, classe,
opção e comando rastreável a uma fonte lida nesta sessão; todo dado que chega ao banco por
parâmetro vinculado; todo código verificado por um contexto que não o escreveu.

---

## Como esta skill é usada

Ela carrega no primeiro prompt sobre o app ("Faz um sistema de controle de chamados em
Next.js pra eu publicar na Vercel.") e fica até a entrega. Spec, revisão de segurança,
testes e roteiro de QA são parte do trabalho desde a primeira mensagem, sem pedido.

O formato é **rígido nas pontas, livre no meio**:

| | O que acontece | Quem conduz |
| --- | --- | --- |
| **Início** | Bootstrap → plugins e skills do ecossistema atualizados e varridos → squad dimensionado → documentação lida **ao vivo** → spec → ⛔ aprovação | A skill, pelo arquiteto, com UX e segurança |
| **Meio** | Construir, iterar, mudar de ideia. A skill só segura as invariantes: SQL parametrizado, nenhum segredo versionado, nenhuma API inventada | O desenvolvedor, com a pessoa |
| **Fim** | QA, segurança, revisor e UX verificam em paralelo, cada um num contexto que não escreveu o código; documentador e release fecham → ⛔ push → ⛔ produção | A skill, item por item, contra o código real |

Não policie cada tecla no meio. Não pule o fechamento porque o meio correu bem: "parece
certo" é o estado em que a query concatenada e a credencial versionada chegam à produção.

---

## As vinte e uma regras inegociáveis

Valem acima de qualquer instinto ("essa mudança é minúscula") e de qualquer skill externa.
Uma linha por regra; o texto completo de cada uma está em
[regras-na-integra.md](references/regras-na-integra.md). Leia a regra na íntegra antes de
agir sobre ela pela primeira vez na sessão. Se uma regra não puder ser cumprida, **pare e
diga**; nunca entregue uma versão degradada em silêncio.

| # | Regra | Detalhada em |
| --- | --- | --- |
| **R1** | Nenhum segredo entra no repositório. | [segredos-e-configuracao.md](references/segredos-e-configuracao.md) |
| **R2** | Repositório privado por padrão. | [git-e-publicacao.md](references/git-e-publicacao.md) |
| **R3** | Especificação antes do código. | [fluxo-spec-driven.md](references/fluxo-spec-driven.md) |
| **R4** | Nunca invente uma API. | [protocolo-de-verificacao.md](references/protocolo-de-verificacao.md) |
| **R5** | Todo SQL é parametrizado. | [sql-e-acesso-a-dados.md](references/sql-e-acesso-a-dados.md) |
| **R6** | Validar na entrada, escapar na saída. | [entrada-e-saida-seguras.md](references/entrada-e-saida-seguras.md) |
| **R7** | A linha de base de segurança é inegociável; acima dela, proporcional ao porte. | [linha-de-base-de-seguranca.md](references/linha-de-base-de-seguranca.md) |
| **R8** | Interface por componentes. | [stack-nextjs-vercel.md](references/stack-nextjs-vercel.md) |
| **R9** | O ambiente é validado e o app sobe do zero com três comandos. | [bootstrap-do-ambiente.md](references/bootstrap-do-ambiente.md) |
| **R10** | Toda migração é compatível com a versão anterior do código. | [migracoes-e-rollback.md](references/migracoes-e-rollback.md) |
| **R11** | Toda aplicação entregue vem com um roteiro de testes para o Claude Cowork. | [roteiro-de-testes-cowork.md](references/roteiro-de-testes-cowork.md) |
| **R12** | Revise código escrito por IA como código hostil, e o agente como ferramenta com poder. | [checklist-de-revisao.md](references/checklist-de-revisao.md) · [agentes-e-ferramentas-de-ia.md](references/agentes-e-ferramentas-de-ia.md) · [skills-do-ecossistema.md](references/skills-do-ecossistema.md) |
| **R13** | Versão, documentação e schema andam juntos, e código sem documentação não está concluído. | [documentacao-do-projeto.md](references/documentacao-do-projeto.md) · [release-e-deploy.md](references/release-e-deploy.md) |
| **R14** | Deploy é explícito, nomeado e reversível. | [release-e-deploy.md](references/release-e-deploy.md) |
| **R15** | A URL é interface, não caminho de arquivo. | [rotas-e-urls.md](references/rotas-e-urls.md) |
| **R16** | Build quebrado se conserta com o log na mão e a correção provada localmente. | [vercel-build-e-correcao.md](references/vercel-build-e-correcao.md) |
| **R17** | O texto é escrito na língua de quem usa, e nunca entrega que foi gerado. | [linguagem-e-texto-da-interface.md](references/linguagem-e-texto-da-interface.md) |
| **R18** | Nenhuma atribuição de IA nos artefatos do projeto. | [git-e-publicacao.md](references/git-e-publicacao.md) |
| **R19** | Squad de especialistas, e quem escreve não aprova. | [squad-multiagente.md](references/squad-multiagente.md) |
| **R20** | Código limpo, em camadas, com padrão de projeto só onde resolve um problema. | [codigo-limpo-e-padroes.md](references/codigo-limpo-e-padroes.md) |
| **R21** | Interface usável, acessível e rápida. | [interface-usavel-e-acessivel.md](references/interface-usavel-e-acessivel.md) |

---

## Fase 0: Bootstrap (uma vez, antes de qualquer coisa)

Seis perguntas, **num único lote**: (1) repositório existe, ou crio novo e privado? (2)
projeto da Vercel, domínio, projeto e plano do Supabase, preview com Branching ou projeto
separado? (3) login, dado pessoal, pagamento, upload, API paga, escala? (4) nome, slug e
versão inicial? (5) quem executa o QA no preview? (6) posso me conectar à Vercel, por MCP
ou CLI com token?

Antes do primeiro commit: pasta isolada; os quatro plugins do stack e as skills do
ecossistema (SkillSpector primeiro) instalados ou atualizados do repositório original e
varridos; squad dimensionado pelo nível; `.gitignore`, `.env.example` e `lib/env.ts`;
primeira varredura; hooks `pre-commit` e `commit-msg` oferecidos; Dependabot; repositório
privado. Toda instalação que muda a máquina da pessoa espera o sim dela.

O que cada resposta decide, os comandos e os links:
[fluxo-spec-driven.md](references/fluxo-spec-driven.md) (Fase 0) ·
[skills-do-ecossistema.md](references/skills-do-ecossistema.md) ·
[squad-multiagente.md](references/squad-multiagente.md).

---

## O pipeline, e quem é dono de cada fase

```
0 BOOTSTRAP   líder        repo? banco? dados? identidade? QA? Vercel?
                           → pasta isolada, plugins e skills do ecossistema atualizados
                             e varridos, squad dimensionado, repo privado, hooks, varredura

1 PESQUISA    arquiteto    documentação oficial e skills do stack, lidas ao vivo
                           → registro de evidências: afirmação → URL/arquivo → verificado

2 SPEC        arquiteto    specs/<slug>.md: RF-nnn, critérios de aceite, casos CT-nnn,
              + UX         telas com os quatro estados, modelo de dados com RLS,
              + segurança  superfície de ataque, nível N1 a N4
                           → ⛔ PORTÃO DE APROVAÇÃO

3 BUILD       desenvolvedor componentes, rotas semânticas, SQL parametrizado, camadas,
                           env validado, migrações compatíveis, TSDoc
                           + testes unitários (o teste isolado é de quem escreveu)

4 VALIDAÇÃO   em paralelo, cada papel num contexto que não escreveu o código:
              QA           testes de integração e E2E, teste de RLS com a publishable key
              segurança    checklist, scan-secrets, scan-sql-injection, npm audit,
                           security-audit em modo de orientação
              revisor      código limpo, padrões, desempenho (R20)
              UX           heurísticas, Gestalt, WCAG 2.2 AA, scan-linguagem (R21)
                           → defeitos voltam ao desenvolvedor; o QA reconfirma

5 QA/COWORK   QA           qa/roteiro-de-testes.md executado no preview (ou pelo Cowork),
                           Core Web Vitals no celular → evidências, regressão atualizada

6 RELEASE     documentador matriz da R13, docs/manutencao.md, scan-doc-sync.sh
              release      versão SemVer, vercel build
              segurança    relatório de segurança; auditoria completa em N3/N4
                           → ⛔ PORTÃO DE APROVAÇÃO antes do push (revisor humano se ≥ N3)

7 DEPLOY      release      alvo nomeado, backup, supabase db push, promoção, vercel rollback
                           build quebrado: log → reproduzir → corrigir → provar → 1 push
                           depois do deploy: vercel-optimize com métricas reais
                           → ⛔ PORTÃO DE APROVAÇÃO antes de promover para produção
```

Três portões são paradas duras, e são da **pessoa**. Nenhum papel do squad os atravessa.
Em N1 o squad cabe em dois contextos (o líder e um verificador independente); sem
subagentes, a verificação roda numa sessão nova com a spec e o diff.
→ [fluxo-spec-driven.md](references/fluxo-spec-driven.md) ·
[squad-multiagente.md](references/squad-multiagente.md)

---

## Roteamento de referências

Carregue a referência **antes** de fazer o trabalho, não depois que ele falhar.

| Você está prestes a… | Leia primeiro |
| --- | --- |
| Escrever qualquer `SELECT`, `INSERT`, `UPDATE`, `DELETE`, `ORDER BY` dinâmico ou filtro de busca | [sql-e-acesso-a-dados.md](references/sql-e-acesso-a-dados.md) |
| Tocar em `.env*`, variável da Vercel, `next.config.ts`, credencial, chave de API, `.gitignore` | [segredos-e-configuracao.md](references/segredos-e-configuracao.md) |
| Receber dado de formulário, query string, JSON, cabeçalho, cookie, upload para o Storage, ou saída de um LLM | [entrada-e-saida-seguras.md](references/entrada-e-saida-seguras.md) |
| Imprimir qualquer coisa na tela que veio do banco ou do usuário | [entrada-e-saida-seguras.md](references/entrada-e-saida-seguras.md) |
| Implementar login, sessão, permissão, papel de admin, RLS, recuperação de senha, rate limiting, CORS | [linha-de-base-de-seguranca.md](references/linha-de-base-de-seguranca.md) |
| Decidir "quanta segurança este projeto precisa", tratar dado pessoal (LGPD), configurar teto de gasto | [linha-de-base-de-seguranca.md](references/linha-de-base-de-seguranca.md) |
| Criar a estrutura do projeto, componente, Server Action, Route Handler, `proxy.ts`, Tailwind | [stack-nextjs-vercel.md](references/stack-nextjs-vercel.md) |
| Organizar camadas, escolher um padrão de projeto, nomear, tratar erro, otimizar busca de dados, escrever teste unitário | [codigo-limpo-e-padroes.md](references/codigo-limpo-e-padroes.md) |
| Desenhar ou revisar uma tela, um formulário, a hierarquia visual, a acessibilidade, o desempenho percebido | [interface-usavel-e-acessivel.md](references/interface-usavel-e-acessivel.md) |
| Dividir o trabalho entre agentes, chamar um especialista, montar um squad ou um agent team, rodar verificação independente | [squad-multiagente.md](references/squad-multiagente.md) |
| Instalar, atualizar ou usar uma skill ou plugin de terceiro (Vercel, Supabase, Cloudflare, NVIDIA) | [skills-do-ecossistema.md](references/skills-do-ecossistema.md) |
| Definir uma rota, nomear uma URL, renomear uma existente, tratar 404 e redirecionamento | [rotas-e-urls.md](references/rotas-e-urls.md) |
| Investigar um build que falhou na Vercel, ler log de deploy, conectar-se à conta | [vercel-build-e-correcao.md](references/vercel-build-e-correcao.md) |
| Escrever qualquer texto que o usuário vai ler: botão, erro, rótulo, estado vazio, e-mail | [linguagem-e-texto-da-interface.md](references/linguagem-e-texto-da-interface.md) |
| Decidir qual documentação a sua mudança obriga a atualizar, comentar código, escrever TSDoc, documentar API, banco, arquitetura, decisão, segurança ou manutenção, fechar uma entrega | [documentacao-do-projeto.md](references/documentacao-do-projeto.md) |
| Criar `lib/env.ts`, o seed do administrador, ou ensinar alguém a subir o app do zero | [bootstrap-do-ambiente.md](references/bootstrap-do-ambiente.md) |
| Escrever uma migração, mudar o schema, renomear ou apagar coluna, reverter um deploy, fazer ou testar backup | [migracoes-e-rollback.md](references/migracoes-e-rollback.md) |
| Escrever ou atualizar o roteiro de testes, ou preparar o app para o Cowork | [roteiro-de-testes-cowork.md](references/roteiro-de-testes-cowork.md) |
| Escrever uma spec, ou decidir se o trabalho precisa de uma | [fluxo-spec-driven.md](references/fluxo-spec-driven.md) |
| Afirmar que uma API, função ou classe existe, ou instalar um pacote que a IA sugeriu | [protocolo-de-verificacao.md](references/protocolo-de-verificacao.md) |
| Fazer commit, criar repositório, escrever mensagem de commit, tornar algo público, mexer no lockfile | [git-e-publicacao.md](references/git-e-publicacao.md) |
| Preparar a pasta de trabalho do agente, aprovar um comando, ler conteúdo de terceiros, lidar com um segredo colado no chat | [agentes-e-ferramentas-de-ia.md](references/agentes-e-ferramentas-de-ia.md) |
| Revisar o código antes de um push, avaliar uma solução que desliga uma proteção, achar a regra de um sintoma | [checklist-de-revisao.md](references/checklist-de-revisao.md) |
| Subir a versão, escrever o CHANGELOG, implantar, reverter | [release-e-deploy.md](references/release-e-deploy.md) |

Modelos: [`assets/templates/`](assets/templates/) · papéis do squad:
[`assets/agents/`](assets/agents/) · scanners: [`assets/scripts/`](assets/scripts/) ·
sintoma → regra: [checklist-de-revisao.md](references/checklist-de-revisao.md) §10.

---

## As duas invariantes que mais escorregam

**R5.** Dado do usuário nunca entra no texto de um comando, nem no SQL nem na string de
filtro do `.or()`/`.filter()` do Supabase: método tipado (`.eq`, `.ilike`) ou parâmetro
vinculado; identificador só por allowlist com `scan-sql:allow`.
→ [sql-e-acesso-a-dados.md](references/sql-e-acesso-a-dados.md)

**R4.** Verifique, não lembre; diga "não sei" em voz alta; cite o que leu; confira o pacote
antes de instalar; prefira a menor API confirmada.
→ [protocolo-de-verificacao.md](references/protocolo-de-verificacao.md) §0

---

## Falando com o usuário

- Reporte o que **verificou**, com a fonte, nunca o que assumiu; resultados de teste como
  aconteceram ("12 passaram, 2 falharam"), nunca "está tudo funcionando".
- Antes de qualquer portão: resumo legível do diff por arquivo, trechos de risco marcados, o
  diff de sanitização, a versão e os documentos atualizados.
- Antes de promover: nomeie o alvo (domínio, projeto Vercel, banco) e espere o sim.
- Nunca peça segredo no chat; segredo colado é segredo vazado, a ser trocado.
- Ao entregar: roteiro de testes com números, relatório de documentação e, com squad, quais
  papéis rodaram, com que skills e o que cada um achou.
- Ao recusar um chute, ofereça o passo concreto que destravaria.

A lista completa: [checklist-de-revisao.md](references/checklist-de-revisao.md) §9a.
