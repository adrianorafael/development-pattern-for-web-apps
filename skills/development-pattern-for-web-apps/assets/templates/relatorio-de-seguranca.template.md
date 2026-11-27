# Relatório de segurança: <Nome do App> <versão>

> Modelo do relatório de segurança de um release, para um aplicativo construído sob o
> **[Development Pattern for Web Apps](https://github.com/adrianorafael/development-pattern-for-web-apps)**.
> Regras **R7**, **R12** e **R19**. Escrito pelo papel de segurança, que não escreveu nem
> testou o código. Arquive em `docs/seguranca/<AAAA-MM-DD>-<versao>.md` ou anexe ao pull
> request do release. Nada aqui contém segredo, token ou dado real.

**Nível (R7):** `<N1 / N2 / N3 / N4>` · **Commit revisado:** `<sha>` · **Data:** `<AAAA-MM-DD>` ·
**Revisor humano (N3, N4):** `<nome, ou "não se aplica">`

---

## 1. Conclusão

`<Liberado / Liberado com ressalvas / Bloqueado>`: `<duas frases: o principal risco e por
que a conclusão é esta>`.

## 2. O que rodou

| Verificação | Resultado | Evidência |
| --- | --- | --- |
| `scan-secrets.sh` (árvore e staging) | `<limpo / N achados>` | `<saída resumida>` |
| `scan-sql-injection.sh` | `<limpo / N achados>` | |
| `npm audit --omit=dev` | `<0 altos e críticos>` | |
| Checklist de revisão contra o diff | `<itens que falharam>` | `references/checklist-de-revisao.md` |
| Teste de RLS com a publishable key | `<CT-SEC-nnn passaram>` | Roteiro de QA |
| `security-audit` (Cloudflare), modo | `<orientação / auditoria completa / não rodou>` | `<pasta de saída fora do repositório>` |
| SkillSpector nas skills do agente | `<APPROVE / CAUTION / REJECT por skill>` | `skills-lock.json` |
| Cabeçalhos de segurança no preview | `<conferidos>` | `<URL de preview, sem token>` |

## 3. Achados confirmados

| ID | Severidade | Local | Quem ataca, o quê alcança | Correção | Estado |
| --- | --- | --- | --- | --- | --- |
| `<SEG-001>` | `<alta>` | `<arquivo:linha>` | `<usuário logado lê pedido de outro>` | `<filtro por dono + política>` | `<corrigido em sha / aberto>` |

## 4. Precisa de validação

| ID | O fato que falta | Quem valida | Caso de teste |
| --- | --- | --- | --- |
| `<SEG-002>` | `<comportamento do Storage com URL assinada expirada>` | QA | `<CT-SEC-nnn>` |

## 5. Endurecimento sugerido (não é vulnerabilidade)

- `<camada de defesa extra que não muda a conclusão>`

## 6. Fora do escopo desta revisão

`<O que não foi olhado e por quê: ex. "infraestrutura da Vercel e do Supabase", "código de
terceiros em node_modules além do npm audit">`
