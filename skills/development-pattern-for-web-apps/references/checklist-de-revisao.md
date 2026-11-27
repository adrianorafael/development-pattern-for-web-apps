# Checklist de revisão: leia o código de IA como código hostil

> Regra **R12**. Antes de todo push, este checklist roda contra o diff que existe, não
> contra a intenção, não contra a lembrança do que foi escrito.

Código gerado por IA falha de um jeito particular: ele é **plausível**. Compila, passa no
lint, tem nomes coerentes e comentários confiantes, e ainda assim interpola um `searchParams` no
`WHERE` porque naquele trecho pareceu mais simples. Revisar código de IA como se fosse de um
estagiário competente é o erro; revise-o como se fosse de alguém tentando passar algo
despercebido.

**Rode contra o diff real:**

```bash
git diff --cached
git diff --cached --stat
```

**Exceção: o primeiro lançamento revisa o repositório inteiro, não o diff.** Antes da primeira
publicação em produção, o checklist roda contra todos os arquivos versionados, porque nenhum
deles passou por revisão de lançamento ainda e o diff do último commit mostra só uma fatia:

```bash
git ls-files                                   # o que vai ser revisado, arquivo por arquivo
git diff --stat "$(git hash-object -t tree /dev/null)" HEAD   # tudo, como se fosse um diff só
```

O mesmo vale depois de uma troca grande de mãos (outro agente, outra pessoa, meses parado).

---

## 1. Segurança: bloqueia o push

### SQL (R5)

- [ ] Nenhuma variável dentro de string SQL, em nenhuma linguagem
- [ ] Na conexão direta: template tag `` sql`...` `` do driver, ou `sql.unsafe(texto, [params])` com `$1`, em 100% das consultas
- [ ] Toda consulta passa por `lib/supabase/server.ts` ou `lib/db.ts`; nenhum cliente nem driver instanciado solto pelo código
- [ ] Nome de tabela/coluna/direção dinâmicos vêm de allowlist com valor padrão
- [ ] `LIMIT`/`OFFSET` convertidos para inteiro, com teto
- [ ] `LIKE` com `%` e `_` escapados no valor
- [ ] Lista de valores como parâmetro (`= ANY($1)`), nunca colada no texto
- [ ] Nenhum `queryRaw`/`$queryRawUnsafe`/`sql.unsafe`/`sql.raw` com interpolação
- [ ] Cliente do Supabase só com métodos tipados (`.eq`, `.in`, `.ilike`); nenhum `.or(`/`.filter(` com template literal que contenha `${`: a string é um filtro do PostgREST, e entrada do usuário nela é injeção de filtro
- [ ] Função SQL chamada por `.rpc()` não concatena texto (`EXECUTE format(...)` só com `%L`/`%I`); `security definer` com `set search_path = ''` e conferência de `auth.uid()` dentro
- [ ] Consulta pela conexão direta (`POSTGRES_URL`) leva o dono no `WHERE`: esse caminho não passa pela RLS
- [ ] `bash .../scan-sql-injection.sh` limpo

### Segredos (R1)

- [ ] Nenhuma credencial, chave ou token no diff
- [ ] `.env`, `.env.local`, `.env*.local`, dumps de banco, `*.pem` fora do staging
- [ ] Nada sensível em variável `NEXT_PUBLIC_`; nenhum `NEXT_PUBLIC_` com `SECRET`, `SERVICE_ROLE`, `PASSWORD`, `TOKEN` ou `PRIVATE` no nome
- [ ] Secret key do Supabase (`sb_secret_…`) lida só em `criarClienteAdmin()` de `lib/supabase/server.ts`, arquivo com `import 'server-only'`
- [ ] `bash .../scan-secrets.sh --stdin` limpo sobre o conteúdo staged

### Entrada e saída (R6)

- [ ] Toda entrada validada no servidor: tipo, faixa, tamanho, enum
- [ ] Toda saída passa pelo JSX (React escapa); nenhum HTML montado em string
- [ ] Nenhum `dangerouslySetInnerHTML` sem sanitização de allowlist no servidor
- [ ] `href`/`src` de usuário filtrados por protocolo
- [ ] Route Handler que muda estado confere `Origin` contra `Host` ou exige token (Server Actions já conferem)
- [ ] Cookie de sessão com `HttpOnly`, `Secure` e `SameSite=Lax`
- [ ] Nenhum `GET` com efeito colateral
- [ ] Upload: Supabase Storage em bucket privado com `fileSizeLimit` e `allowedMimeTypes`, caminho gerado começando pelo id do usuário, tipo conferido pelos bytes no servidor, nunca disco local
- [ ] Arquivo entregue por `createSignedUrl` de vida curta depois de conferir o dono; nenhum `getPublicUrl` para arquivo de pessoa
- [ ] Se há LLM: saída do modelo validada como entrada; nenhuma ferramenta com efeito sem confirmação da pessoa
- [ ] Nenhum caminho de arquivo montado com entrada do usuário

### Autenticação e autorização (R7)

- [ ] Toda rota que lê ou grava confere a sessão
- [ ] O **dono do registro** está na cláusula `WHERE` (ou no `.eq('usuario_id', …)`), não num `if` posterior
- [ ] Rota administrativa confere o papel no servidor, lido de `app_metadata.papel`, nunca de `user_metadata`
- [ ] Server Action começa por `exigirSessao()` antes de qualquer coisa
- [ ] No servidor, usuário identificado por `getClaims()` ou `getUser()`; nenhum `getSession()` em código de servidor nem no `proxy.ts`
- [ ] Login pelo Supabase Auth; nenhuma coluna de senha, nenhum hash de senha feito pelo app, nenhum `md5`/`sha1` sobre senha
- [ ] Toda tabela nova em `public` nasce com `enable row level security` e política por dono `(select auth.uid()) = usuario_id`, na mesma migração (P13)
- [ ] Política nova não lê `user_metadata`; política de Storage confere a pasta do usuário
- [ ] `criarClienteAdmin()` só depois de conferir a autorização no código, e nunca em rota que entrega dado ou arquivo ao usuário
- [ ] Sessão regenerada no login; expiração por inatividade
- [ ] Mensagem de login idêntica para usuário inexistente e senha errada
- [ ] Erros logados, nunca exibidos com detalhe técnico

### Proteções desligadas: recuse e explique

Código de IA desliga proteção para "fazer funcionar": o erro some, a falha fica. Toda sugestão
do agente que desliga uma das proteções abaixo é **recusada**, e a resposta explica o que a
proteção evita e qual é a correção de verdade. Se uma delas aparecer no diff, o push para.

| Sinal no diff | O que deixa de existir | A correção de verdade |
| --- | --- | --- |
| `disable row level security`, tabela nova sem `enable row level security`, política `using (true)` para `anon` | A RLS: a API REST, com a chave pública, lê e grava a tabela inteira | Política por dono (P13) |
| `criarClienteAdmin()` ou `SUPABASE_SECRET_KEY` em Client Component, `lib/supabase/browser.ts` ou `NEXT_PUBLIC_` | A RLS de todo o projeto, para qualquer visitante | Cliente do usuário; admin só no servidor, depois da autorização |
| `Access-Control-Allow-Origin: *`, ou a `Origin` refletida com `Allow-Credentials` | A barreira entre o seu site e qualquer outro | Allowlist ([linha-de-base-de-seguranca.md](linha-de-base-de-seguranca.md) §4) |
| `git commit --no-verify`, `git push --no-verify` | O hook que roda os scanners | Corrigir o que o scanner apontou |
| `rejectUnauthorized: false`, `NODE_TLS_REJECT_UNAUTHORIZED=0` | A conferência do certificado TLS: qualquer intermediário lê e altera o tráfego | Certificado correto; CA do provedor, se for o caso |
| `typescript.ignoreBuildErrors: true`, `@ts-ignore`, `@ts-nocheck` | O tipo como prova de que o código bate com a API (R16) | Corrigir o tipo |
| `'unsafe-eval'` (ou `'unsafe-inline'` novo) em `script-src` | A CSP contra XSS, que aqui protege o token de sessão legível por JavaScript | Trocar o código ou a biblioteca que precisa de `eval` |
| `experimental.serverActions.allowedOrigins` com domínio que não é seu, Route Handler sem `origemConfiavel` | A conferência de origem contra CSRF | Só domínios seus; conferir `Origin` |
| Bucket com `public: true` para arquivo de pessoa, `createSignedUrl` com dias de validade | O acesso privado ao arquivo | Bucket privado, URL assinada curta |
| `productionBrowserSourceMaps: true`, rota de diagnóstico sem condição de `VERCEL_ENV` | O código-fonte e os detalhes internos fora do alcance do visitante (P10) | Desligar; condicionar a `VERCEL_ENV !== 'production'` |

---

## 2. Correção: o código faz o que a spec diz

- [ ] Cada requisito `RF-nnn` tocado tem implementação correspondente
- [ ] Nenhum comportamento a mais que a spec não pediu (escopo não cresceu sozinho)
- [ ] Os quatro estados de tela existem: carregando, vazio, erro, sucesso
- [ ] Casos de fronteira tratados: zero registros, um, o máximo, o máximo + 1
- [ ] Nulos tratados: nenhum acesso a propriedade de algo possivelmente ausente
- [ ] Fusos e datas coerentes com o que a spec definiu
- [ ] Dinheiro em `DECIMAL`/inteiro de centavos; nunca `FLOAT`
- [ ] Transação onde duas escritas precisam acontecer juntas, desfeita por inteiro se uma falhar
- [ ] Envio duplo (duplo clique, F5 no POST) não duplica registro
- [ ] Nenhum `console.log` ou `debugger` esquecido; `TODO` e `FIXME` só no formato `// TODO: <o que falta e por quê>`, nunca a palavra sozinha, e cada um listado no relatório de entrega

---

## 3. Qualidade e manutenção

- [ ] Nenhum bloco duplicado que deveria ser função ou componente (R8)
- [ ] Nomes em português, coerentes com o resto do projeto
- [ ] Funções curtas e com uma responsabilidade
- [ ] Nenhum "número mágico" sem constante nomeada
- [ ] Nenhuma dependência nova sem justificativa na spec
- [ ] `npm audit --omit=dev` sem vulnerabilidade crítica
- [ ] Índice no banco para toda coluna nova usada em `WHERE`, `JOIN` ou `ORDER BY`
- [ ] Nenhuma consulta dentro de laço (problema N+1)
- [ ] Listagem com paginação e teto: nenhum `SELECT` sem `LIMIT` sobre tabela que cresce
- [ ] Nenhum `SELECT *` em código de produção

### Comentários e TSDoc ([documentacao-do-projeto.md](documentacao-do-projeto.md) §4 e §5)

- [ ] Toda decisão não óbvia, regra de negócio, contorno de bug e trecho sensível de segurança do diff tem comentário dizendo **por quê**
- [ ] Nenhum comentário que só repete o código (`// incrementa o contador`)
- [ ] Nenhum código comentado morto: apagado, o Git guarda
- [ ] Comentários do código alterado **e dos que o chamam** ainda dizem a verdade (`git grep -n "<nome>"`)
- [ ] Toda exportação pública nova ou alterada (`lib/`, `actions/`, Route Handler, props de componente) tem TSDoc com o que faz, `@param`, `@returns`, `@throws` quando lança, e `@example` quando ajuda
- [ ] O TSDoc explica o significado (unidade, formato, o que `false` quer dizer), sem repetir o tipo da assinatura
- [ ] Nenhum comentário credita ferramenta de IA (R18)

---

## 4. Interface (R8)

- [ ] Componentes reutilizados; nada de HTML copiado e colado
- [ ] Cores e espaçamentos por token do tema; nenhum hex solto
- [ ] Nenhum nome de classe Tailwind montado em runtime
- [ ] Todo campo com rótulo associado
- [ ] Foco visível em todo elemento interativo
- [ ] Contraste mínimo AA
- [ ] Layout verificado em 375 px, 768 px e 1440 px
- [ ] Nenhum erro no console do navegador

## 4a: Linguagem do texto (R17)

- [ ] Zero travessão em texto visível ao usuário; `scan-linguagem.sh` limpo
- [ ] Nenhuma muleta de texto gerado (`Além disso`, `Mergulhe`, `solução robusta`)
- [ ] Vocabulário do domínio respeitado e consistente entre telas
- [ ] Botões com verbo dizendo o que acontece, nunca `OK` sozinho
- [ ] Erros com as três partes: o que houve, por quê, o que fazer
- [ ] Estado vazio orientando a próxima ação
- [ ] Corpo de texto justificado com `hyphens: auto`; títulos e listas curtas não

## 4b: Rotas e URLs (R15)

- [ ] Nenhuma URL de página contém extensão de arquivo, `/api/` ou inglês (`/users/new`)
- [ ] Português, minúsculas, kebab-case, sem acento e sem underscore
- [ ] Ação é verbo no infinitivo; coleção é substantivo plural
- [ ] Nenhuma navegação depende de query string
- [ ] Nenhum `GET` com efeito colateral
- [ ] Rota renomeada mantém 301 da antiga, registrado no CHANGELOG
- [ ] Página inexistente responde 404, não 200
- [ ] URLs geradas por constante ou `Link` com `typedRoutes`, nunca escritas à mão duas vezes
- [ ] Nenhuma classe, arquivo ou caminho resolvido a partir da URL

---

## 4c: Código limpo e padrões (R20)

Responsável: o **revisor de código** (R19). O checklist completo está em
[codigo-limpo-e-padroes.md](codigo-limpo-e-padroes.md) §6.

- [ ] Camadas com a dependência apontando para dentro; padrão de projeto só onde resolve um problema real
- [ ] Buscas independentes em paralelo; `'use client'` só nas folhas
- [ ] Teste unitário do desenvolvedor no mesmo commit, com o RF no nome

---

## 4d: Interface usável, acessível e rápida (R21)

Responsável: o **designer de UX** (R19). O checklist completo está em
[interface-usavel-e-acessivel.md](interface-usavel-e-acessivel.md) §6.

- [ ] As dez heurísticas e o teste do olho apertado nas telas do diff
- [ ] WCAG 2.2 AA: contraste, foco, alvo de toque, teclado, cor nunca sozinha
- [ ] LCP, INP e CLS dentro do orçamento no preview, em modo celular

---

## 5. Ambiente e banco (R9, R10)

- [ ] Toda variável nova está em `lib/env.ts` (esquema Zod) **e** em `.env.example`
- [ ] Nenhum `process.env.X` lido fora de `lib/env.ts` (a exceção documentada é
  `lib/supabase/browser.ts`, com as duas variáveis `NEXT_PUBLIC_` do Supabase)
- [ ] A variável nova foi cadastrada no painel da Vercel nos ambientes certos
  (Production, Preview, Development), e o README diz onde
- [ ] Um clone limpo sobe com `vercel env pull .env.local`, `supabase start` e
  `supabase db reset` (migrações mais `supabase/seed.sql`), mais o seed do administrador, sem
  passo manual não documentado
- [ ] Seed idempotente: rodar duas vezes não duplica nada; senha do administrador vem de
  variável, nunca fixa no código; o papel vai em `app_metadata`
- [ ] Migração nova criada por `supabase migration new <nome>`, em
  `supabase/migrations/<timestamp>_<nome>.sql`; nenhum arquivo renomeado nem editado depois de aplicado
- [ ] A migração funciona com o código **anterior** ainda no ar (expand → migrate → contract);
  nada de `DROP`/`RENAME` no mesmo release que deixa de usar a coluna
- [ ] Migração destrutiva só num release seguinte, com o caminho de volta escrito
- [ ] Toda tabela criada pela migração tem RLS ligada e política na mesma migração
- [ ] Preview aponta para um branch do Supabase (Branching) ou projeto separado, nunca para o
  banco de produção
- [ ] Backup existe e a restauração foi ensaiada (P14); a data do último ensaio está anotada

## 6. Next.js e Vercel

- [ ] `'use client'` só nas folhas, com motivo
- [ ] `lib/db.ts` e `lib/supabase/server.ts` com `import 'server-only'`
- [ ] `usuario_id` vem da sessão, nunca de `searchParams`
- [ ] Server Actions validam entrada com esquema e conferem autorização
- [ ] `npm run build` passa localmente
- [ ] Nenhum `typescript.ignoreBuildErrors` ou `@ts-ignore` novo (R16)
- [ ] Cabeçalhos de segurança em `headers()` do `next.config.ts`
- [ ] Lógica de interceptação em `proxy.ts`, não no antigo `middleware.ts` (depreciado no Next 16)
- [ ] `proxy.ts` renova a sessão com `getClaims()` e devolve a resposta montada pelo `setAll`; a autorização continua na página e na action
- [ ] CSP com o domínio do projeto do Supabase em `connect-src` e `img-src`, sem `'unsafe-eval'`
- [ ] `productionBrowserSourceMaps` desligado; rota de diagnóstico ou de teste só com `VERCEL_ENV !== 'production'`

---

## 7. Testes e documentação

- [ ] `qa/roteiro-de-testes.md` atualizado no mesmo commit (R11)
- [ ] Casos de segurança criados para todo campo novo que chega ao banco
- [ ] Defeito corrigido virou caso `CT-REG-nnn`
- [ ] Spec atualizada se o comportamento mudou (R3)
- [ ] README atualizado se o passo de subir do zero, as variáveis ou o uso mudaram (R13)
- [ ] CHANGELOG com entrada datada (R13), e dependência nova ou removida em "Dependências", com versão e motivo
- [ ] `docs/` atualizado conforme a matriz 2b de [documentacao-do-projeto.md](documentacao-do-projeto.md): `api`, `banco-de-dados`, `seguranca`, `arquitetura`, `decisoes/`, os que existirem
- [ ] Verificação obrigatória (§11 da mesma referência) percorrida e relatório de entrega (§14) pronto para a pessoa
- [ ] Versão subida no `package.json` (R13)
- [ ] `scan-doc-sync.sh` rodado, e cada aviso dele respondido (R13)
- [ ] Nenhuma atribuição de IA na mensagem de commit nem nos arquivos (R18)

---

## 8. As sete perguntas adversariais

Depois do checklist, releia o diff fazendo estas sete perguntas. Elas pegam o que a lista
não pega:

1. **Se eu fosse o invasor, qual linha deste diff eu atacaria primeiro?** Vá até ela e
   prove que ela resiste.
2. **Qual entrada deste diff eu não validei?** Rastreie cada valor da fronteira até o banco.
3. **O que acontece se este código rodar duas vezes ao mesmo tempo?** Duplo clique, duas
   abas, dois deploys.
4. **O que acontece se a rede cair no meio?** Registro pela metade? Arquivo órfão?
5. **Qual consulta aqui fica lenta com 100 mil linhas?** Rode `EXPLAIN` nas novas.
6. **Que informação esta mensagem de erro entrega a quem não deveria vê-la?**
7. **Se este código estiver errado, como eu vou descobrir?** Se a resposta for "o usuário
   reclama", falta log ou falta caso de teste.

---

## 9. Como reportar o resultado

### Antes do ⛔: a pessoa lê o código, não só aprova

O portão de publicação é de uma pessoa, e aprovar sem ler é o mesmo que não ter portão. Antes
de pedir o ⛔, o agente entrega **à pessoa** um resumo por arquivo do diff, com os trechos de
risco citados (linha e motivo), para que ela leia o código onde importa:

> | Arquivo | O que mudou | Leia com atenção |
> | --- | --- | --- |
> | `app/chamados/[id]/anexos/actions.ts` | novo envio de anexo | l. 14 a 22: conferência do dono e dos bytes; l. 27: `upload` com o cliente do usuário |
> | `supabase/migrations/<timestamp>_anexos.sql` | tabela `anexos` e bucket | l. 8: RLS ligada; l. 12 a 18: política por pasta |
> | `components/lista-anexos.tsx` | lista na tela | nada de risco: só exibe, pelo JSX |
>
> Abra o diff com `git diff --cached -- <arquivo>` e confira as linhas marcadas.

Nos níveis N3 e N4 a leitura é obrigatória e o ⛔ cita o nome de quem leu
([linha-de-base-de-seguranca.md](linha-de-base-de-seguranca.md) §2).

### O relatório

Honestamente e com números:

> Revisão de `feat/anexos-em-chamados` (11 arquivos, +487/−52):
>
> **Corrigido durante a revisão:** o filtro de `anexos` interpolava `searchParams.chamado`
> num `.or()` do cliente do Supabase, reescrito com `.eq`; a rota de download usava
> `criarClienteAdmin()` sem conferir o dono, o que permitia baixar anexo de outro usuário,
> agora usa o cliente do usuário com `.eq('usuario_id', …)` e a política de Storage por pasta.
>
> **Pendente, com sua decisão:** a listagem de anexos não tem paginação. Com o volume atual
> (dezenas) não é problema; acima de mil ficará lenta. Registrei como débito técnico na spec.
>
> **Verificações:** `tsc --noEmit` e `npm run build` limpos · `scan-secrets.sh` limpo ·
> `scan-sql-injection.sh` limpo · `npm audit --omit=dev` sem vulnerabilidade ·
> nenhuma tabela de `public` com RLS desligada ·
> roteiro de QA atualizado com 6 casos novos, sendo 3 de segurança.

Nunca "revisado, está tudo certo". Diga o que encontrou, o que corrigiu e o que ficou.

**Quem revisa não é quem escreveu (R19).** Com squad, esta revisão é do papel de segurança e
do revisor de código, num contexto que não construiu o diff; sem subagentes, numa sessão
nova aberta só com a spec e o diff ([squad-multiagente.md](squad-multiagente.md) §5).

---

## 9a. O que dizer à pessoa, sempre

A lista completa que o `SKILL.md` resume em "Falando com o usuário".

- Reporte o que **verificou**, não o que assumiu. "Confirmado em `package.json`: next 16.4.0"
  vale mais que "deve funcionar".
- Antes de qualquer push, mostre o **diff de sanitização**: o que virou placeholder.
- Antes de qualquer portão, entregue à pessoa um **resumo legível do diff**, arquivo por
  arquivo, com os trechos de risco marcados: ela aprova o que leu, não o que você disse.
- Nunca peça para colarem um segredo no chat. Se alguém colar, diga que ele deve ser
  tratado como vazado e trocado.
- Antes de qualquer push, diga a **versão** e quais documentos foram atualizados com ela.
- Ao fim de **toda** entrega, por menor que seja, mande o **relatório de documentação** em
  lista curta: documentos e comentários criados, atualizados ou removidos; dependências
  adicionadas, removidas ou atualizadas e onde foram registradas; itens da verificação
  obrigatória que não se aplicavam; o que ficou sem documentação e por quê; `TODO`
  registrados. Modelo em [documentacao-do-projeto.md](documentacao-do-projeto.md).
- Antes de qualquer promoção para produção, **nomeie o alvo** (domínio, projeto Vercel, banco) e espere o sim.
- Ao entregar uma aplicação, entregue junto o **roteiro de testes** e diga quantos casos ele
  cobre e quais requisitos ficaram sem cobertura.
- Quando recusar um chute, ofereça o passo concreto que destravaria.
- Ao fim de uma entrega com squad, diga **quais papéis rodaram**, com que skills externas e
  em que versão, o que cada um achou e o que foi devolvido ao desenvolvedor (R19).
- Resultados de teste são reportados como aconteceram. "12 passaram, 2 falharam, aqui estão"
  , nunca "está tudo funcionando".

---

## 10. Modos de falha que esta skill existe para evitar

O mapa de sintoma para regra. Quando um defeito aparece, a linha correspondente diz qual
regra faltou e qual referência ler. Saiu do `SKILL.md` na 2.2.0 para deixar o arquivo que
carrega em toda sessão mais curto.

| Sintoma | Causa raiz | Regra |
| --- | --- | --- |
| Banco vazado, registros apagados, login burlado com `' OR '1'='1` | Dado do usuário concatenado em SQL | R5 |
| `DATABASE_URL` ou a secret key do Supabase no histórico do GitHub | `.env` versionado em vez de ignorado | R1 |
| Chave colada no chat "só para testar" e nunca trocada | Segredo tratado como texto comum | R1 |
| Secret key do Supabase legível no JavaScript do navegador | Segredo com prefixo `NEXT_PUBLIC_` | R1 |
| Qualquer visitante lê a tabela inteira com a publishable key | RLS desligada, ou tabela criada sem política | R7 |
| Usuário vira admin editando o próprio perfil | Papel lido de `user_metadata`, que o usuário edita | R7 |
| Arquivo privado acessível por link, sem login | Bucket público, ou sem política em `storage.objects` | R7 |
| Login próprio com falha de recuperação de senha | Autenticação feita do zero em vez do Supabase Auth | R7 |
| Fatura de API de IA de quatro dígitos num fim de semana | Sem rate limiting e sem teto de gasto no provedor | R7 |
| Projeto pessoal virou público por engano, com `.env` dentro | Repositório criado sem `--private` | R2 |
| `<script>` do usuário executando no painel admin | Saída impressa sem escapar | R6 |
| Formulário de exclusão disparado por um site de terceiros | Sem token CSRF | R7 |
| Usuário A abre `/pedido?id=8` e vê o pedido do usuário B | Sem verificação de autorização por registro | R7 |
| Senhas em MD5, em SHA puro, ou em texto plano | Senha guardada pelo app em vez do Supabase Auth | R7 |
| App sobe em produção e quebra na primeira requisição: `undefined` onde devia haver URL | Variável de ambiente não validada na carga | R9 |
| Ninguém consegue rodar o projeto num clone novo | Sem `.env.example`, sem migração e seed por script | R9 |
| Deploy novo subiu antes da migração: telas em branco | Migração aplicada depois da promoção, ou fora de ordem | R10 |
| Backup existia, mas ninguém sabia restaurar, e o dump estava incompleto | Restauração nunca ensaiada | R10 |
| Rollback feito, e o código antigo quebra procurando a coluna que a migração apagou | Migração destrutiva no mesmo release, sem expand → contract | R10 |
| Teste no preview apagou dado de produção | Preview apontando para o banco de produção | R10 |
| Bug corrigido volta três versões depois | Sem suíte de regressão que cresce | R11 |
| "Testei e está tudo funcionando", e não estava | Teste manual sem roteiro, sem resultado esperado escrito | R11 |
| Três deploys e todos reportando `1.0.0` | Versão não subiu por publicação | R13 |
| Ninguém sabe qual migração já rodou naquele banco | Versão do schema não gravada na base | R13 |
| Deploy derrubou o site e ninguém sabe como voltar | `vercel rollback` e backup do banco não documentados | R14 |
| Cinco commits de "tenta assim" até o build passar | Correção sem reprodução local | R16 |
| Build verde com `ignoreBuildErrors`, e o erro de tipo estourando em produção | Amputação em vez de correção | R16 |
| Funciona em produção e quebra no preview | Variável de ambiente que só existe num dos dois | R16 |
| O texto da tela parece gerado por IA e o usuário desconfia do produto | Travessão e muletas genéricas | R17 |
| O histórico do seu projeto pessoal credita uma ferramenta como coautora | Trailer automático não desligado | R18 |
| README descreve o app de duas versões atrás, e alguém acredita nele | Documentação deixada para depois do commit | R13 |
| Comentário garante uma coisa que o código deixou de fazer | Comentário dos trechos que chamam o código alterado não revisado | R13 |
| Ninguém sabe por que o projeto usa aquela biblioteca, nem se ainda usa | Dependência entrou sem motivo registrado e nunca saiu | R13 |
| Configuração de painel esquecida ao trocar de conta: Redirect URLs, teto de gasto, proteção do preview | Ações manuais fora do código não documentadas em `docs/seguranca.md` | R13 |
| Ninguém lembra por que se escolheu aquele caminho, e a discussão recomeça | Decisão não registrada em `docs/decisoes/` | R13 |
| `TODO` sem descrição esquecido no código há um ano | Pendência sem o que falta e por quê | R13 |
| App bancário dizendo "Ops, algo deu errado" depois de uma transferência | Linguagem sem pesquisa do domínio | R17 |
| Formulário de ITSM chamando pedido de acesso de "problema" | Vocabulário canônico do setor ignorado | R17 |
| A URL é `/users/new?step=2`: inglês, técnica e dependente de query string | Pasta de rota nomeada sem convenção | R15 |
| Todo link publicado quebrou ao renomear uma pasta de rota | Renomeação sem redirect 301 em `next.config.ts` | R15 |
| `Property 'xyz' does not exist` depois de "deveria funcionar" | Prop inventada de memória | R4 |
| Pacote com nome parecido instalado, com script de instalação malicioso | Nome sugerido pela IA não conferido | R4 |
| "Resolvi desligando a RLS", e o app foi ao ar assim | Proteção desligada para fazer funcionar | R12 |
| O agente apagou arquivos fora do projeto, ou rodou um comando que ninguém leu | Agente na pasta pessoal, comandos aprovados em lote | R12 |
| O agente seguiu uma instrução escondida numa issue ou numa página | Conteúdo de terceiros tratado como instrução | R12 |
| O mesmo agente escreveu o código, o teste e o "está tudo certo", e o defeito chegou ao preview | Verificação feita por quem produziu | R19 |
| Dois agentes editaram o mesmo arquivo em paralelo e um apagou o trabalho do outro | Escritores sem worktree isolada | R19 |
| Um agente "aprovou" a spec ou o push em nome da pessoa | Portão delegado a um papel | R19 |
| Página de 600 linhas que ninguém consegue testar nem mudar | Componente-deus, camadas misturadas | R20 |
| A página espera a soma de três buscas | `await` em série de buscas independentes | R20 |
| Teste verde com o comportamento errado | Teste unitário que repete a implementação | R20 |
| Botão principal perdido entre cinco ações de mesmo peso | Hierarquia visual e Gestalt ignorados | R21 |
| Quem usa teclado ou leitor de tela não consegue enviar o formulário | `div` clicável, rótulo ausente, foco preso | R21 |
| A página abre em cinco segundos no celular | LCP e CLS fora do orçamento, nunca medidos | R21 |
| A skill instalada segue a API de seis meses atrás | Skill do ecossistema nunca atualizada | R12 |
| Uma skill de terceiro roda instrução escondida com as suas credenciais | Skill instalada sem varredura e sem procedência | R12 |

