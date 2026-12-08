# Especificação visual — Nelex OS

Fonte: imagem de referência enviada por Joe em 2026-12-08 ("o Nelex tem que
abrir exatamente assim") + requisitos reforçados: tudo branco/light, boot
silencioso só com a logo, sistema leve (ISO ≤ 2 GB).

## 1. Boot

- Tela **branca** (`#ffffff`), logo Nelex (N preto com circuitos) centralizada,
  sem nenhum texto, sem spinner chamativo, sem letreiros de Linux.
- Duração: o tempo real de boot; alvo percebido de "alguns segundos".
- Transição direta para a área de trabalho (live com autologin) ou para a tela
  de login clara (sistema instalado).

## 2. Login (sistema instalado)

- Plasma Login Manager com tema claro, fundo branco/cinza de circuitos (mesmo
  wallpaper do desktop), avatar e campo de senha discretos, logo Nelex.
- **A verificar** no Fedora 45: caminho/formato de configuração do PLM
  (`/etc/plasmalogin.conf.d/` é a hipótese do scaffold, herdada do SDDM).

## 3. Área de trabalho

- Wallpaper: branco/cinza bem claro (`#f7f8fa`) com trilhas de circuito cinza
  suaves e nós, sem logo gigante no centro (a logo fica no navegador).
- Ícones à esquerda, coluna única, no topo: pasta **Documents**, arquivo
  **README.txt** e pasta **Pentest** (área de pentest pedida por Joe,
  mantendo o mesmo design claro). Nada mais na área de trabalho.
- Área de pentest: pasta `~/Pentest` com README próprio, cartão
  **Pentest Lab** na home e entrada Pentest Lab no launcher (categoria
  Security). Ferramentas em camadas opcionais fora da ISO (essenciais
  enxutos / completa), para proteger o teto de 1,5–2 GB — ver
  `docs/PENTEST.md`.
- Tema KDE claro (Breeze Light), acentos em preto/cinza; nenhuma superfície
  escura padrão.

## 4. Brave aberto na home do Nelex

- Janela maximizada ocupando a maior parte da tela, como na referência.
- Página inicial **local**: cabeçalho com logo N + circuitos, título
  "NELEX OS", subtítulo de boas-vindas, campo de busca central
  ("Search the web or enter address…") e três cartões:
  **Documentation** (Guides & Help), **Downloads** (Get Updates & ISO),
  **Community** (Forums & Support) e **Pentest Lab** (Security Testing Area).
  Rodapé discreto.
- A referência cita "Fedora 45 • KDE Plasma Edition" no subtítulo/rodapé.
  Decisão do scaffold: manter a menção à base de forma honesta e discreta
  ("Based on Fedora 45 • KDE Plasma"), sem transformar o desktop em propaganda
  do Fedora. Joe pode pedir remoção total depois.
- Busca aponta para o buscador do Brave; cartões apontam para âncoras locais
  enquanto `nelexos.org` não for confirmado.

## 5. Barra inferior flutuante

- Painel KDE inferior, **flutuante** (margens laterais/inferior, cantos
  arredondados), fundo branco translúcido, altura ~56 px.
- Da esquerda para a direita: launcher com ícone **N** do Nelex, Brave,
  (app genérico da referência omitido — sem função definida), Arquivos
  (Dolphin), Terminal (Konsole), Configurações (System Settings),
  separador, bandeja (volume, Bluetooth, rede/bateria), relógio com data
  (formato da referência: `10:42 AM • Dec 6, 2024` — hora/data reais).
- Sem barra superior.

## 6. Instalador

- Anaconda (live) em tema claro, identidade Nelex onde o instalador permite
  (nome do produto via os-release/perfil). **A verificar** quanto do visual o
  Anaconda Web UI herda do tema do sistema.

## 7. Assets

| Asset | Estado |
|---|---|
| Logo N com circuitos (transparente) | **Provisória**, gerada por `scripts/generate_assets.py`; aguardando logo oficial do Joe |
| Wallpaper circuitos claro 1920×1080 | Gerado por script, fiel à referência |
| Ícone do launcher | SVG provisório a partir da logo |

Trocar a logo oficial = substituir os PNG/SVG em
`overlay/usr/share/nelex/branding/` e `overlay/usr/share/icons/...` e
revalidar com `scripts/validate.py`.
