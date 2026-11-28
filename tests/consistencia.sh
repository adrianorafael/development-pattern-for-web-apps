#!/usr/bin/env bash
# tests/consistencia.sh: confere os números e os limites que desalinham fácil.
#
# Parte de "Development Pattern for Web Apps". Cobre os casos CT-009, CT-027 e CT-031 da
# spec desta skill. Roda sem rede e sem dependência além de bash e python3.
#
# USO
#   bash tests/consistencia.sh
#
# SAÍDA
#   0  tudo confere
#   1  alguma conferência falhou (a mensagem diz qual)

set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

python3 - <<'PY'
import glob, json, os, re, sys

SK = 'skills/development-pattern-for-web-apps'
falhas = []

def confere(cond, msg):
    if not cond:
        falhas.append(msg)

def ler(caminho):
    with open(caminho, encoding='utf-8') as f:
        return f.read()

skill = ler(f'{SK}/SKILL.md')

# --- contagens (CT-009) --------------------------------------------------------------
regras = len(re.findall(r'^\| \*\*R\d+\*\* \|', skill, re.M))
integra = len(re.findall(r'^\| \*\*R\d+\*\* \|', ler(f'{SK}/references/regras-na-integra.md'), re.M))
referencias = len(glob.glob(f'{SK}/references/*.md'))
templates = len(glob.glob(f'{SK}/assets/templates/*'))
agentes = sorted(glob.glob(f'{SK}/assets/agents/*.md'))
scanners = len(glob.glob(f'{SK}/assets/scripts/*.sh'))

confere(regras == 21, f'SKILL.md tem {regras} regras, esperado 21')
confere(integra == 21, f'regras-na-integra.md tem {integra} regras, esperado 21')
confere(referencias == 23, f'{referencias} referências, esperado 23')
confere(templates == 29, f'{templates} templates, esperado 29')
confere(len(agentes) == 9, f'{len(agentes)} definições de agente, esperado 9')
confere(scanners == 4, f'{scanners} scanners, esperado 4')

# Os mesmos números no README, na página e no AGENTS.md.
readme, pagina, agents_md = ler('README.md'), ler('docs/index.html'), ler('AGENTS.md')
confere('**23 documentos de referência**' in readme, 'README não diz "23 documentos de referência"')
confere('**29 templates**' in readme, 'README não diz "29 templates"')
confere('vinte e uma regras' in readme.lower(), 'README não diz "vinte e uma regras"')
confere('>21</dt>' in pagina and '>23</dt>' in pagina and '>29</dt>' in pagina,
        'estatísticas da página não são 21, 23 e 29')
for antigo in ('dezoito regras', 'dezessete', 'dezesseis', '18 regras', '22 referências', '26 templates'):
    for nome, texto in (('README.md', readme), ('docs/index.html', pagina), ('SKILL.md', skill)):
        confere(antigo not in texto.lower(), f'{nome} ainda diz "{antigo}"')

# --- versão: uma só em todo lugar ----------------------------------------------------
versao = json.load(open('.claude-plugin/plugin.json', encoding='utf-8'))['version']
confere(f'## [{versao}]' in ler('CHANGELOG.md'), f'CHANGELOG sem a entrada [{versao}]')
confere(f'Versão atual: {versao}' in readme, f'README não diz "Versão atual: {versao}"')
confere(f'versão {versao}' in pagina, f'rodapé da página não diz "versão {versao}"')

# --- orçamento do SKILL.md (CT-031) --------------------------------------------------
desc = re.search(r'^description: "(.*)"$', skill, re.M)
quando = re.search(r'^when_to_use: "(.*)"$', skill, re.M)
confere(desc is not None, 'SKILL.md sem description')
if desc:
    d, w = len(desc.group(1)), len(quando.group(1)) if quando else 0
    confere(d <= 1024, f'description com {d} caracteres, limite 1024')
    confere(d + w <= 1536, f'description + when_to_use com {d + w} caracteres, limite 1536')
confere(len(skill) <= 17500, f'SKILL.md com {len(skill)} caracteres, limite 17500')
confere(skill.count('\n') < 500, 'SKILL.md com 500 linhas ou mais')

# --- papéis do squad (CT-027) --------------------------------------------------------
manifesto = json.load(open('.claude-plugin/plugin.json', encoding='utf-8'))
listados = sorted(os.path.normpath(p) for p in manifesto.get('agents', []))
confere(listados == [os.path.normpath(a) for a in agentes],
        'plugin.json -> agents não lista exatamente os arquivos de assets/agents/')
for caminho in agentes:
    texto = ler(caminho)
    partes = texto.split('---')
    confere(len(partes) >= 3, f'{caminho}: sem cabeçalho YAML')
    cab = partes[1] if len(partes) >= 3 else ''
    nome = re.search(r'^name: (.+)$', cab, re.M)
    descricao = re.search(r'^description: "?(.*?)"?$', cab, re.M)
    confere(bool(nome) and nome.group(1).strip() + '.md' == os.path.basename(caminho),
            f'{caminho}: name não bate com o nome do arquivo')
    confere(bool(descricao) and len(descricao.group(1)) <= 200,
            f'{caminho}: description ausente ou com mais de 200 caracteres')
    confere(not re.search(r'^tools:', cab, re.M),
            f'{caminho}: usa "tools" (o papel perderia skills, MCP e busca)')
    confere(re.search(r'^disallowedTools:', cab, re.M) is not None,
            f'{caminho}: sem disallowedTools')
    for proibido in ('permissionMode', 'hooks', 'mcpServers'):
        confere(not re.search(rf'^{proibido}:', cab, re.M),
                f'{caminho}: usa {proibido}, que subagente de plugin ignora')

# --- links relativos -----------------------------------------------------------------
arquivos = [a for a in glob.glob(f'{SK}/**/*.md', recursive=True) if '/templates/' not in a]
arquivos += ['README.md', 'AGENTS.md', 'CHANGELOG.md'] + glob.glob('specs/*.md')
for a in arquivos:
    for m in re.finditer(r'\]\(([^)#\s]+)(#[^)]*)?\)', ler(a)):
        alvo = m.group(1)
        if alvo.startswith(('http', 'mailto')) or '<' in alvo:
            continue
        destino = os.path.normpath(os.path.join(os.path.dirname(a), alvo))
        confere(os.path.exists(destino), f'{a}: link quebrado para {alvo}')

# --- comandos que não podem voltar ---------------------------------------------------
for a in glob.glob(f'{SK}/**/*', recursive=True):
    if not os.path.isfile(a):
        continue
    texto = ler(a)
    for linha_n, linha in enumerate(texto.split('\n'), 1):
        if re.search(r'supabase[^\n`]*--linked', linha) and 'depreciad' not in linha and '2.x' not in linha:
            falhas.append(f'{a}:{linha_n}: usa --linked (CLI do Supabase 3.x: use --remote)')
        if re.search(r'supabase db reset --local', linha) and 'depreciad' not in linha:
            falhas.append(f'{a}:{linha_n}: usa db reset --local (depreciado na 3.x)')

if falhas:
    print('\n'.join('FALHOU  ' + f for f in falhas))
    print(f'\n{len(falhas)} conferência(s) falharam.')
    sys.exit(1)
print('Tudo confere: contagens, versão, orçamento do SKILL.md, papéis, links e comandos.')
PY
