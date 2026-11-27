# Squad multiagente: cada papel tem um dono, e quem escreve não aprova

> Regra **R19**: o trabalho é dividido entre papéis especialistas, e a verificação nunca é
> feita por quem produziu. O desenvolvedor escreve o teste isolado; o QA, que não escreveu
> o código, escreve e roda o teste integrado; a segurança, que não escreveu nem testou,
> tenta derrubar o que os dois aprovaram. O tamanho do squad acompanha o nível de
> segurança do projeto (N1 a N4, R7). Os três portões continuam humanos.

Um único agente que escreve, testa e aprova o próprio código tem o mesmo ponto cego nas
três tarefas: ele testa o que imaginou, não o que fez. A independência entre papéis é o
que transforma revisão em verificação. O formato vem do princípio que o
[security-audit da Cloudflare](https://github.com/cloudflare/security-audit-skill) segue
(*"the agent that checks a finding is never the agent that found it"*) aplicado ao ciclo
inteiro de desenvolvimento, não só à auditoria.

As três falhas que esta referência previne:

| Falha | Como acontece | O custo |
| --- | --- | --- |
| Autoaprovação | O mesmo contexto que escreveu a função escreve o teste dela e declara "tudo passou" | O teste confirma a premissa errada; o defeito chega ao preview com a suíte verde |
| Squad sem dono | Cinco agentes rodam em paralelo, dois editam o mesmo arquivo, ninguém consolida | Trabalho sobrescrito, conclusões contraditórias, custo de tokens multiplicado por nada |
| Portão delegado | Um agente "aprova" a spec ou o push em nome da pessoa | O consentimento, que é o motivo do portão, deixa de existir |

---

## 1. O líder técnico e os oito papéis

O **líder técnico** é a sessão principal, a que conversa com a pessoa. Ele não é um
arquivo de agente: é quem faz o bootstrap, decide o tamanho do squad, distribui o
trabalho, consolida os resultados e leva cada portão à pessoa. Os especialistas são
chamados por ele, recebem um pedido fechado e devolvem um relatório.

| Papel | Arquivo do agente | Fases | Entrega | Nunca faz |
| --- | --- | --- | --- | --- |
| **Arquiteto** | `arquiteto.md` | 1, 2 | Registro de evidências, `specs/<slug>.md`, `docs/arquitetura.md`, ADR em `docs/decisoes/` | Escrever código de produção |
| **Desenvolvedor** | `desenvolvedor.md` | 3 | Código, **testes unitários** (teste isolado), TSDoc, migração, `.env.example` | Escrever o teste de integração da própria mudança, aprovar o próprio diff |
| **Designer de UX** | `designer-ux.md` | 2, 3, 4 | Telas com os quatro estados, revisão de usabilidade, Gestalt, acessibilidade e texto (R17, R21) | Mudar regra de negócio para "caber no layout" |
| **QA** | `qa.md` | 4, 5 | **Testes de integração** e E2E, `qa/roteiro-de-testes.md`, execução no preview, defeitos com passo a passo | Corrigir o código que reprovou: devolve ao desenvolvedor |
| **Segurança** | `seguranca.md` | 2, 4, 6 | Superfície de ataque na spec, checklist contra o diff, scanners, teste de RLS, relatório de segurança | Rebaixar um achado ALTO sem prova; desligar proteção para passar |
| **Revisor de código** | `revisor-de-codigo.md` | 4 | Revisão de código limpo, padrões de projeto e desempenho (R20) | Reescrever o código no lugar do autor |
| **Documentador** | `documentador.md` | 6 | Matriz da R13 aplicada, `docs/manutencao.md`, CHANGELOG, relatório de documentação | Documentar o que não conferiu no código |
| **Release** | `release.md` | 6, 7 | Versão SemVer, `vercel build`, preview, plano de deploy e de volta, otimização pós-deploy | Promover para produção sem o sim nomeado |

As definições prontas estão em [`assets/agents/`](../assets/agents/). Cada uma diz o que o
papel lê, o que pode tocar, o que devolve e o que é proibido. Elas são agnósticas de
ferramenta no conteúdo; o cabeçalho YAML segue o formato de subagente do Claude Code (§4).

### Por que estes oito, e não mais

Cada papel existe porque protege uma fronteira que outro papel cruzaria por conveniência:

- **Arquiteto separado do desenvolvedor**: quem vai construir tende a especificar o que é
  fácil de construir, não o que o usuário pediu.
- **QA separado do desenvolvedor**: é a separação que o usuário pediu explicitamente, teste
  isolado pelo desenvolvedor e teste integrado pelo time de QA, e é a que mais pega defeito.
- **Segurança separada dos dois**: o papel é adversarial. Ele parte do princípio de que o
  código está errado e procura onde.
- **Revisor de código separado da segurança**: código limpo e código seguro são perguntas
  diferentes; misturadas, a segunda engole a primeira.
- **Designer de UX**: usabilidade, Gestalt e acessibilidade não aparecem em teste unitário
  nem em scanner. Sem um dono, ninguém olha.
- **Documentador e release no fim**: os dois leem o código pronto, não a intenção.

Papel novo só entra no catálogo com uma fronteira nova para proteger. "Mais agentes" não
é, por si, mais qualidade: é mais custo e mais conflito.

---

## 2. O tamanho do squad acompanha o nível (R7)

Projeto pessoal não precisa de oito contextos em toda mudança. A regra de escada da R7 vale
aqui: o squad pode crescer com o nível, nunca encolher abaixo do mínimo dele.

| Nível | Squad mínimo | Como os papéis se combinam |
| --- | --- | --- |
| **N1. Vitrine** | Líder + **um verificador independente** | O líder faz arquiteto, desenvolvedor, designer e documentador. Um contexto novo faz QA + segurança + revisão, lendo só a spec e o diff |
| **N2. App com login** | Líder + desenvolvedor + QA + segurança | Designer e revisor entram como passada do QA e da segurança; documentador e release ficam com o líder |
| **N3. Dados de terceiros / LGPD** | Os oito papéis | Mais o **revisor humano** nomeado na spec, que nenhum agente substitui |
| **N4. Pagamento** | Os oito papéis, segurança em auditoria completa | Auditoria completa do security-audit da Cloudflare antes do primeiro release e a cada mudança de pagamento ou webhook; revisor humano |

A independência é o mínimo inegociável em **todo** nível: mesmo em N1, o contexto que
verifica não é o que escreveu. Num agente sem subagentes, isso significa abrir uma sessão
nova para a verificação, com a spec e o diff, e sem o histórico da construção (§5).

---

## 3. Quem faz o quê em cada fase

O pipeline de oito fases do `SKILL.md` não muda. Muda que cada fase tem um dono, e que a
saída de um papel é a entrada do próximo, sempre por **arquivo versionado**, nunca por
memória de conversa.

| Fase | Dono | Recebe | Entrega | Verificado por |
| --- | --- | --- | --- | --- |
| 0 Bootstrap | Líder | As seis respostas | Ambiente, plugins e skills conferidos (§6), squad dimensionado | Pessoa |
| 1 Pesquisa | Arquiteto | Pedido + respostas do bootstrap | Registro de evidências | Líder |
| 2 Spec | Arquiteto, com designer e segurança | Registro de evidências | `specs/<slug>.md` com telas, superfície de ataque e nível | ⛔ Pessoa |
| 3 Build | Desenvolvedor, com designer | Spec aprovada | Código, testes unitários, TSDoc, migração | Revisor, QA, segurança |
| 4 Validação | QA, segurança, revisor, designer **em paralelo** | Spec + diff | Testes de integração, achados, revisão | Líder consolida |
| 5 QA no preview | QA | Roteiro + URL de preview | Evidências, defeitos, regressão | Líder |
| 6 Release | Documentador, release, segurança | Código aprovado | Docs, versão, relatório de segurança | ⛔ Pessoa |
| 7 Deploy | Release | Sim nomeado | Preview, migração, promoção, caminho de volta | ⛔ Pessoa |

**Defeito volta para quem escreveu.** O QA e a segurança descrevem o defeito (passo,
esperado, obtido, caso CT) e o devolvem ao desenvolvedor. Quem corrige é o desenvolvedor;
quem confirma a correção é de novo o QA. Um verificador que corrige o que achou vira autor
e perde a independência.

**O meio continua livre.** A divisão em papéis acontece nas pontas (spec e fechamento) e no
ciclo de defeito. Na Fase 3, o desenvolvedor itera à vontade com a pessoa; a skill segura
as invariantes, não pede revisão a cada edição.

---

## 4. No Claude Code: subagentes primeiro, agent teams quando há conversa

Conferido em <https://code.claude.com/docs/en/sub-agents.md> e
<https://code.claude.com/docs/en/agent-teams.md>, Claude Code 2.1.332, 2026-11-27.

### Subagentes: o padrão

Um subagente roda em contexto próprio e devolve o resultado a quem chamou. É o encaixe
natural para papel com pedido fechado e relatório de volta, que é quase todo o squad.

- **Onde moram.** `.claude/agents/` no projeto, `~/.claude/agents/` no usuário, ou o
  diretório `agents/` de um plugin (prioridade mais baixa; o nome ganha o prefixo do
  plugin). Com esta skill instalada como plugin, os oito papéis já vêm com ela.
- **Copiar para o projeto** quando quiser ajustar um papel àquele app:

  ```bash
  mkdir -p .claude/agents
  cp <caminho-da-skill>/assets/agents/*.md .claude/agents/
  ```

  A cópia do projeto vence a do plugin quando os nomes coincidem.
- **Campos usados nas definições**: `name`, `description`, `disallowedTools`,
  `model: inherit`, `color`. Nenhum papel usa a lista `tools`: com ela, o papel fica só com
  as ferramentas listadas, e perderia o carregamento de skills, os servidores MCP (Chrome
  DevTools, Vercel, Supabase) e a busca na web que a R4 exige. Sem `tools`, o papel herda
  tudo, e o que ele não pode fazer é tirado com `disallowedTools`. Nenhum `permissionMode`: subagente de plugin ignora `hooks`, `mcpServers` e
  `permissionMode`, e o modo de permissão é decisão da pessoa, não do papel.
- **Desenvolvedores em paralelo** usam `isolation: worktree`, que dá a cada um uma cópia
  isolada do repositório (o mesmo princípio do `git worktree` em
  [agentes-e-ferramentas-de-ia.md](agentes-e-ferramentas-de-ia.md)). Dois escritores no
  mesmo diretório nunca.
- **Verificadores não editam código de produção.** Segurança, revisor e designer têm
  `disallowedTools: Write, Edit`: rodam testes e scanners e devolvem relatório. Eles
  continuam com `Bash`, então a fronteira final é o texto do papel e a sua aprovação de
  comandos, não a lista de ferramentas. O QA precisa escrever testes, então não tem
  restrição de ferramenta, e o texto do papel limita a escrita a `tests/integration/`,
  `e2e/` e `qa/`.
- **A segurança pode chamar subagentes**, porque a auditoria completa do `security-audit`
  da Cloudflare é feita de agentes isolados (caçadores e verificadores). É a única exceção
  à regra de que papel não chama papel.
- **Aninhamento.** Um subagente pode chamar outros, até três níveis abaixo da conversa
  principal. Os papéis deste squad não chamam outros papéis: quem distribui é o líder. A
  exceção é a auditoria completa da segurança, descrita acima.

### Agent teams: experimental, para quando os papéis precisam conversar

No agent team, os *teammates* compartilham uma lista de tarefas e trocam mensagens entre si
pelo nome, sem passar pelo líder. Serve para a Fase 4 de um app N3 ou N4, quando QA,
segurança e desenvolvedor precisam discutir um defeito em vez de trocar relatórios.

- **Está desligado por padrão e é experimental.** Liga com a variável
  `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`, no shell ou em `settings.json`:

  ```json
  { "env": { "CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS": "1" } }
  ```

  Ligar é decisão da pessoa, não do agente: muda a configuração da máquina dela.
- **Teammate a partir de um papel.** "Crie um teammate com o tipo de agente `qa`" reusa a
  definição de `assets/agents/qa.md`. Aplicam-se `tools`, `model` e o corpo; o campo
  `skills` não é aplicado a teammates, por isso cada papel manda carregar a skill no
  próprio texto.
- **Limites documentados**: um time por sessão, teammate não cria teammate, o líder é fixo,
  `/resume` não restaura teammates em processo, o status das tarefas pode atrasar. A
  documentação recomenda começar com três a cinco teammates.
- **Custo**: cada teammate é uma sessão inteira. Time só quando a conversa entre papéis
  paga o custo; relatório de volta resolve com subagente.

| Situação | Use |
| --- | --- |
| Pedido fechado, relatório de volta (pesquisa, revisão, varredura, testes) | Subagente |
| Dois desenvolvedores em partes independentes | Subagentes com `isolation: worktree` |
| QA, segurança e desenvolvedor discutindo um defeito difícil em N3/N4 | Agent team, se a pessoa ligou |
| Projeto N1 | Um subagente verificador, nada mais |

### O pedido que o líder entrega a cada papel

Um especialista sabe só o que está no pedido. Todo pedido leva:

```text
Papel: qa
Objetivo: escrever e rodar os testes de integração de RF-004 e RF-005
Leia: specs/0001-controle-de-chamados.md §3, §8 · diff de feat/anexos contra main
Pode tocar: tests/integration/, e2e/, qa/roteiro-de-testes.md
Não pode tocar: app/, lib/, supabase/migrations/
Devolva: casos escritos, comando rodado, saída real, defeitos no formato CT
Já descartado: o upload acima de 10 MB é rejeitado pelo Storage (testado no CT-SEC-012)
```

Sem o "não pode tocar", o verificador vira autor. Sem o "já descartado", ele refaz o
trabalho que o líder já fez.

---

## 5. Em qualquer outro agente: a mesma divisão, em sequência

A skill segue o formato aberto [Agent Skills](https://agentskills.io) e precisa funcionar
em agentes sem subagente. Os papéis continuam valendo; muda só a forma de executar:

1. **Troca de papel declarada.** O agente anuncia "agora como QA" e lê a definição do papel
   em `assets/agents/qa.md` antes de começar.
2. **Contexto novo para verificar.** A verificação (QA, segurança, revisão) roda numa
   sessão nova, aberta só com a spec, o diff e a definição do papel. É o equivalente manual
   do subagente, e é o que garante a independência.
3. **Saída por arquivo.** O relatório de cada papel vai para o arquivo que a fase define
   (spec, roteiro, `docs/seguranca.md`), porque a sessão seguinte não lembra da anterior.

---

## 6. As skills do ecossistema, por papel

Cada papel carrega as skills externas que servem à sua fronteira. A lista, as versões, a
forma de instalar e de atualizar e a precedência sobre elas estão em
[skills-do-ecossistema.md](skills-do-ecossistema.md). Resumo:

| Papel | Skills externas |
| --- | --- |
| Arquiteto | `supabase`, `supabase-postgres-best-practices` (modelo de dados, RLS) |
| Desenvolvedor | `vercel-react-best-practices`, `vercel-composition-patterns`, `supabase`, `supabase-postgres-best-practices` |
| Designer de UX | `web-design-guidelines`, Impeccable, `vercel-react-view-transitions` quando há animação de navegação |
| QA | Chrome DevTools MCP para navegar o preview |
| Segurança | `security-audit` (Cloudflare), `skill-inspector` e o CLI `skillspector` (NVIDIA), `supabase` (auditoria de RLS) |
| Revisor de código | `vercel-react-best-practices`, `vercel-composition-patterns` |
| Documentador | `writing-guidelines` só para documentação em inglês; em pt-BR vale a R17 |
| Release | `deploy-to-vercel`, `vercel-cli-with-tokens`, `vercel-optimize` (depois do deploy) |

**As regras R1 a R21 vencem qualquer skill externa.** Quando uma skill manda fazer algo que
uma regra proíbe (promover sem portão, colar token, pular a spec), vale a regra, e o papel
diz qual instrução externa foi ignorada e por quê.

---

## 7. Checklist

- [ ] Squad dimensionado pelo nível da spec, e registrado em `docs/squad.md` quando há mais
      de dois papéis ([`plano-do-squad.template.md`](../assets/templates/plano-do-squad.template.md))
- [ ] Nenhum verificador é o autor do que verifica, em nenhum nível
- [ ] O desenvolvedor entregou testes unitários; o QA escreveu e rodou os de integração
- [ ] Todo pedido a um papel tem objetivo, leituras, "pode tocar", "não pode tocar" e formato de volta
- [ ] Escritores em paralelo isolados em worktree
- [ ] Defeitos voltaram ao desenvolvedor e foram reconfirmados pelo QA
- [ ] Os três portões foram levados à pessoa pelo líder; nenhum papel aprovou em nome dela
- [ ] Agent teams só com a variável ligada pela pessoa, e com três a cinco teammates
- [ ] O relatório final diz quais papéis rodaram, com que skills externas, e o que cada um achou
