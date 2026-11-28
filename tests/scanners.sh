#!/usr/bin/env bash
# tests/scanners.sh: prova que os scanners e os hooks acusam o que devem e calam no resto.
#
# Parte de "Development Pattern for Web Apps". Cobre os casos CT-001 a CT-003, CT-013 e
# CT-017 da spec desta skill (specs/0001-agente-de-padrao-para-apps-web.md).
#
# USO
#   bash tests/scanners.sh
#
# SAÍDA
#   0  todos os casos passaram
#   1  algum caso falhou (a linha "FALHOU" diz qual)
#
# COMO FUNCIONA
#   Os arquivos de exemplo são gerados numa pasta temporária, fora do repositório, por
#   dois motivos: os exemplos ruins não podem ficar versionados (os próprios scanners os
#   acusariam, e a regra da casa proíbe travessão e valor com cara de segredo), e os
#   arquivos de ignore do repositório não podem mascarar o teste.
#   Os valores "proibidos" são montados em pedaços para este arquivo passar na varredura.

set -uo pipefail

RAIZ="$(cd "$(dirname "$0")/.." && pwd)"
S="$RAIZ/skills/development-pattern-for-web-apps/assets/scripts"
T="$RAIZ/skills/development-pattern-for-web-apps/assets/templates"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

PASSOU=0
FALHOU=0

# espera <código esperado> <descrição> <comando...>
espera() {
  local esperado="$1" descricao="$2" obtido
  shift 2
  "$@" >/dev/null 2>&1
  obtido=$?
  if [ "$obtido" -eq "$esperado" ]; then
    PASSOU=$((PASSOU + 1))
    printf '  ok      %s\n' "$descricao"
  else
    FALHOU=$((FALHOU + 1))
    printf '  FALHOU  %s (esperado %s, obtido %s)\n' "$descricao" "$esperado" "$obtido"
  fi
}

mkdir -p "$TMP/ruim" "$TMP/bom" "$TMP/vazia"
cd "$TMP" || exit 1

# --- exemplos de SQL -----------------------------------------------------------------
cat > ruim/consulta.ts <<'EOF'
const a = await sql.query(`SELECT * FROM t WHERE id = ${id}`);
const b = await supabase.from('t').select().or(`titulo.ilike.%${busca}%`);
const c = await sql.unsafe("DELETE FROM logs WHERE dia < '" + dia + "'");
EOF
cat > bom/consulta.ts <<'EOF'
const a = await sql`SELECT id, titulo FROM t WHERE id = ${id}`;
const COLUNAS = { nome: 'p.nome' } as const;
const coluna = COLUNAS[chave as keyof typeof COLUNAS] ?? 'p.nome';
// scan-sql:allow: coluna sai de COLUNAS
const texto = `SELECT p.id FROM pedidos p WHERE p.cliente_id = $1 ORDER BY ${coluna} LIMIT $2`;
EOF

# --- exemplos de segredo (montados em pedaços) ---------------------------------------
PREFIXO_SB="sb_sec""ret_"
printf "const %s = 'Valor%sQualquer9x';\n" "senha" "Real" > ruim/segredo.ts
printf 'const chave = "%sabcdefghijklmnopqrstuvwxyz0123456789";\n' "$PREFIXO_SB" >> ruim/segredo.ts
cat > bom/segredo.ts <<'EOF'
const url = process.env.NEXT_PUBLIC_SUPABASE_URL;
const exemplo = 'SUA-SENHA';
EOF

# --- exemplos de linguagem (o travessão é gerado por bytes) --------------------------
TRAVESSAO="$(printf '\xe2\x80\x94')"
printf 'export const titulo = "Chamados %s visao geral";\n' "$TRAVESSAO" > ruim/texto.tsx
printf 'export const titulo = "Chamados: visao geral";\n' > bom/texto.tsx

echo "scan-sql-injection.sh"
espera 1 "acusa SQL e filtro interpolados (CT-001)"      bash "$S/scan-sql-injection.sh" ruim/consulta.ts
espera 0 "cala em template tag e allowlist (CT-001)"     bash "$S/scan-sql-injection.sh" bom/consulta.ts
espera 1 "varre uma pasta passada como argumento"        bash "$S/scan-sql-injection.sh" ruim
espera 0 "pasta sem achado sai limpa"                    bash "$S/scan-sql-injection.sh" bom
espera 2 "caminho que não existe é erro"                 bash "$S/scan-sql-injection.sh" nao-existe

echo "scan-secrets.sh"
espera 1 "acusa senha e chave com cara de real (CT-002)" bash "$S/scan-secrets.sh" ruim/segredo.ts
espera 0 "cala em placeholder e leitura do ambiente"     bash "$S/scan-secrets.sh" bom/segredo.ts
espera 1 "varre uma pasta passada como argumento"        bash "$S/scan-secrets.sh" ruim
espera 2 "caminho que não existe é erro"                 bash "$S/scan-secrets.sh" nao-existe
espera 1 "acusa segredo que chega por --stdin"           bash -c "cat ruim/segredo.ts | bash '$S/scan-secrets.sh' --stdin"
printf 'diff --git a/x.ts b/x.ts\n@@ -1 +1 @@\n-%s\n+const exemplo = 1;\n' "$(head -1 ruim/segredo.ts)" > so-remove.diff
printf 'diff --git a/x.ts b/x.ts\n@@ -1 +1 @@\n-const exemplo = 1;\n+%s\n' "$(head -1 ruim/segredo.ts)" > acrescenta.diff
espera 0 "diff que só REMOVE um segredo não bloqueia o commit" bash -c "cat so-remove.diff | bash '$S/scan-secrets.sh' --stdin"
espera 1 "diff que ACRESCENTA um segredo é acusado"            bash -c "cat acrescenta.diff | bash '$S/scan-secrets.sh' --stdin"
espera 0 "os templates e os papéis da skill estão limpos (CT-004)" \
  bash -c "cd '$RAIZ' && bash '$S/scan-secrets.sh' '$T' '$S/../agents'"

echo "scan-linguagem.sh"
espera 1 "acusa travessão em texto de interface (CT-013)" bash "$S/scan-linguagem.sh" ruim/texto.tsx
espera 0 "cala no texto sem travessão"                    bash "$S/scan-linguagem.sh" bom/texto.tsx
espera 1 "varre uma pasta passada como argumento"         bash "$S/scan-linguagem.sh" ruim
espera 2 "caminho que não existe é erro"                  bash "$S/scan-linguagem.sh" nao-existe

echo "commit-msg.template"
printf 'feat: x\n\nCo-Authored-By: Clau%s <noreply@example.com>\n' "de" > msg-com-trailer
printf 'feat: x\n\ncorpo limpo\n' > msg-limpa
espera 1 "recusa trailer de atribuição de IA (CT-017)"   bash "$T/commit-msg.template" msg-com-trailer
espera 0 "aceita mensagem limpa (CT-017)"                bash "$T/commit-msg.template" msg-limpa
printf 'feat: x\n\nCo-Authored-By: Maria Raimunda <maria@example.com>\n' > msg-coautora-humana
espera 0 "aceita coautora humana cujo nome contém 'ai'"  bash "$T/commit-msg.template" msg-coautora-humana

echo "pre-commit.template"
espera 0 "sintaxe válida"                                bash -n "$T/pre-commit.template"
(
  cd vazia && git init -q . 2>/dev/null
  cp "$T/pre-commit.template" .git/hooks/pre-commit
)
espera 1 "falha fechado quando os scanners não estão no projeto" \
  bash -c "cd '$TMP/vazia' && bash .git/hooks/pre-commit"

echo "sintaxe dos scanners"
for f in scan-secrets scan-sql-injection scan-linguagem scan-doc-sync; do
  espera 0 "$f.sh" bash -n "$S/$f.sh"
done

echo
echo "$PASSOU passaram, $FALHOU falharam."
[ "$FALHOU" -eq 0 ]
