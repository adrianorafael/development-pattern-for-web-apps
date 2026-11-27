# Squad: <Nome do App>

> Modelo de `docs/squad.md` para um aplicativo construído sob o
> **[Development Pattern for Web Apps](https://github.com/adrianorafael/development-pattern-for-web-apps)**.
> Regra **R19**. Registra quem faz o quê, para que a próxima sessão herde a divisão em vez
> de improvisar outra.
>
> **Quando NÃO criar:** projeto N1 com líder e um verificador só. Basta uma linha no
> `AGENTS.md` dizendo isso.

**Nível de segurança (R7):** `<N1 / N2 / N3 / N4>` · **Revisor humano (N3, N4):** `<nome, ou "não se aplica">` ·
**Execução:** `<subagentes / agent team / sessões sequenciais>` · **Revisado em:** `<AAAA-MM-DD>`

---

## 1. Papéis ativos

| Papel | Ativo? | Combinado com | Definição |
| --- | --- | --- | --- |
| Líder técnico | sim | | sessão principal |
| Arquiteto | `<sim / não>` | `<papel, se combinado>` | `.claude/agents/arquiteto.md` |
| Desenvolvedor | `<sim / não>` | | `.claude/agents/desenvolvedor.md` |
| Designer de UX | `<sim / não>` | | `.claude/agents/designer-ux.md` |
| QA | `<sim / não>` | | `.claude/agents/qa.md` |
| Segurança | `<sim / não>` | | `.claude/agents/seguranca.md` |
| Revisor de código | `<sim / não>` | | `.claude/agents/revisor-de-codigo.md` |
| Documentador | `<sim / não>` | | `.claude/agents/documentador.md` |
| Release | `<sim / não>` | | `.claude/agents/release.md` |

Regra que nenhuma combinação quebra: **o papel que verifica nunca é o que escreveu.**

## 2. Ajustes deste projeto aos papéis

`<O que mudou em relação às definições da skill, e por quê. Ex.: "o QA também roda o teste
de carga do relatório mensal, porque RF-012 tem limite de tempo".>`

## 3. Skills do ecossistema em uso

| Skill | Origem | Commit | Conferida em | Veredito do SkillSpector |
| --- | --- | --- | --- | --- |
| `<security-audit>` | `<cloudflare/security-audit-skill>` | `<sha curto>` | `<AAAA-MM-DD>` | `<APPROVE / CAUTION>` |

O commit de cada uma também está em `skills-lock.json`.

## 4. Histórico de defeitos por papel

| Defeito | Achado por | Corrigido por | Reconfirmado por | Caso de regressão |
| --- | --- | --- | --- | --- |
| `<resumo>` | `<qa>` | `<desenvolvedor>` | `<qa>` | `<CT-REG-001>` |
