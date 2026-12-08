# Arquitetura — Nelex OS (reconstrução)

Data da decisão: 2026-12-08. Fontes em `SOURCES.md`. Nada aqui presume
disponibilidade sem checagem: cada afirmação de disponibilidade foi verificada
em fonte oficial do Fedora/Brave na data acima; o que não foi verificado está
marcado como **a verificar no host de build**.

## 1. Decisão

| Camada | Escolha |
|---|---|
| Base | Fedora 45 x86_64, pacotes oficiais dos repositórios `fedora` + `updates` |
| Desktop | KDE Plasma via grupo `@kde-desktop` (enxuto), tema claro Breeze Light |
| Login | Plasma Login Manager (`plasma-login-manager`, padrão das variantes KDE do Fedora) |
| Live | `livesys-scripts` (usuário live + sessão) + `anaconda-live` (instalador) |
| Builder | Lorax `livemedia-creator --make-iso` com kickstart próprio |
| Boot ISO do Anaconda | Fedora Everything 45 Network Install (boot.iso oficial) |
| Navegador | Brave (`brave-browser`) do repositório RPM oficial da Brave |
| Identidade | Overlay versionado neste repo, embutido no kickstart e aplicado em `%post` |
| Teto de tamanho | ISO ≤ 2,0 GB (meta 1,5–2,0 GB) |

É uma distribuição montada do zero a partir de pacotes: nenhum arquivo da ISO
antiga é reutilizado, e o resultado não é um remaster.

## 2. Por que Fedora 45 + KDE

- A imagem de referência do Joe é explicitamente KDE claro ("Fedora 45 • KDE
  Plasma Edition"), e o boot relatado da ISO antiga já mostrou Fedora 45 KDE —
  ou seja, a base que ele espera ver é essa, mas **com a identidade Nelex**.
- Fedora 45 tem edição KDE Plasma Desktop oficial e pacotes atuais
  (`fedora-release-kde-desktop` 45-0.10, Plasma 6.8.x, `plasma-login-manager`
  6.8.x — verificados no Fedora Packages).
- KDE permite o visual exato da referência sem fork: painel flutuante inferior,
  launcher com ícone customizado, tema claro, ícones na área de trabalho.
- Alternativas descartadas: Ubuntu/Zorin (foi a base do remaster antigo e não
  entrega o KDE da referência sem trocar o desktop inteiro); Arch (sem
  instalador/live oficiais comparáveis, custo de manutenção maior); base
  "do zero" tipo LFS (inviável manter kernel/segurança/atualizações).

## 3. Por que kickstart + livemedia-creator

- `lorax` está nos repos do Fedora 45 (45.4-1.fc45 no índice consultado) e o
  `livemedia-creator` é a ferramenta oficial do projeto Lorax para gerar ISO
  live a partir de kickstart + boot ISO do Anaconda.
- Kickstart dá controle total e auditável: pacotes, serviços, `%post` com o
  overlay, argumentos de kernel silenciosos, usuário live via
  `livesys-scripts` (0.9.7-2.fc45 verificado) e instalação via `anaconda-live`.
- Repositórios oficiais confirmados: mirrorlist
  `repo=fedora-45&arch=x86_64` e `repo=updates-released-f45&arch=x86_64`;
  boot ISO Everything 45 x86_64 existe (1,2 GiB) na página oficial de downloads.
- Alternativas avaliadas:
  - **Image Builder / osbuild (bootc `generic-iso`)**: modelo de container
    bootável; o contrato de ISO é voltado a bootc e a semântica de live +
    instalador gráfico + `%post` arbitrário é menos direta para este produto.
    Reavaliar se o Nelex migrar para sistema imutável.
  - **livecd-tools/`livecd-creator`**: caminho legado; o próprio Fedora está
    modernizando o live media (`livesys-scripts`, dracut) e o Lorax é o
    caminho mantido para ISO via Anaconda.
  - **KIWI**: citado pelo Fedora como ferramenta futura de imagens, mas sem
    ganho imediato sobre kickstart para uma live KDE instalável.

## 4. Identidade: overlay agora, pacote depois

O overlay (`overlay/`) é embutido (tar.gz em base64) no kickstart renderizado
e extraído em `%post`. Contém: `os-release`, tema Plymouth branco com logo,
config KDE clara (skel + xdg), painel inferior, atalhos `Documents`/
`README.txt`, wallpaper de circuitos, home local do Brave e política gerenciada
do Brave.

Limitação conhecida e aceita nesta fase: arquivos que pertencem a pacotes do
Fedora (ex.: `/usr/lib/os-release` de `fedora-release-common`) podem ser
sobrescritos por atualizações. O passo de maturidade é empacotar a identidade
como RPM próprio `nelex-release` (com `Provides`/`Obsoletes` avaliados contra
`fedora-release*`) servido de um repositório Nelex. Até lá, o overlay é a
fonte da verdade e cada build o reaplica.

## 5. Orçamento de tamanho (teto 2,0 GB)

Estimativas **não medidas** (nenhum build rodou ainda), baseadas em tamanhos
instalados conhecidos e compressão squashfs xz típica de 55–65%:

| Item | Instalado (aprox.) | Na ISO comprimido (aprox.) |
|---|---|---|
| `@kde-desktop` (474 pacotes, dry-run de terceiro no F45) | ~2,0 GiB | ~0,8–1,0 GiB |
| Kernel, firmware, Anaconda live, livesys, Plymouth | ~0,6–0,9 GiB | ~0,3–0,45 GiB |
| Brave (`brave-browser`, medido por terceiro: 465 MiB) | ~0,45 GiB | ~0,15–0,2 GiB |
| Overlay Nelex (wallpaper/logo/home) | < 5 MiB | < 5 MiB |
| Área de pentest visível (pasta/cartão/launcher/comando) | < 1 MiB | < 1 MiB |
| Ferramentas de pentest (camadas opcionais) | dezenas a centenas de MiB | **fora da ISO** (ver `PENTEST.md`) |
| **Total estimado** | | **~1,3–1,7 GiB** |

Ou seja: o teto de 2 GB é plausível, mas **não garantido** — firmware e o
grupo KDE são as variáveis. Medidas já no kickstart para caber:

- `@kde-desktop` (enxuto) em vez de `@kde-desktop-environment` (~3 GiB
  instalados, +1 GiB): sem suíte PIM/multimídia completa.
- `%packages --excludedocs` e `--instLangs=en:pt_BR` (sem dezenas de locales).
- Sem Firefox (só Brave), sem LibreOffice, sem temas Plymouth extras.
- Squashfs com compressão xz (padrão do lorax para live; confirmar no build).

Se o primeiro build passar de 2,0 GB, os trade-offs em ordem de preferência:

1. Lista mínima de pacotes Plasma em vez do grupo `@kde-desktop`
   (corta Discover/extras; risco: perder integrações — exige teste visual).
2. Podar `linux-firmware` para os subconjuntos comuns (risco: hardware sem
   Wi-Fi/GPU em máquinas reais — só com matriz de hardware definida).
3. Não pré-instalar o Brave; instalar no primeiro boot a partir do repo
   oficial (economiza ~0,15–0,2 GiB, mas quebra "abre exatamente assim" no
   live e exige rede — **último recurso**).
4. Aceitar ISO > 2 GB com decisão explícita do Joe.

## 6. Requisitos do host de build

- Fedora 45 x86_64 (mesma release do alvo; lorax de outra release não é
  suportado para este fim), `lorax` + `lorax-lmc-virt` (modo VM) ou
  `lorax-lmc-novirt` (modo `--no-virt`, exige root e componentes TUI do
  Anaconda).
- QEMU/KVM para o modo virtualizado (recomendado: isolamento do host).
- Boot ISO oficial Fedora Everything 45 x86_64 baixada e conferida por SHA256
  contra o CHECKSUM oficial (o script exige o hash como argumento).
- ≥ 25 GB livres, ≥ 8 GB de RAM recomendados, rede para os repositórios.
- Este host atual (Ubuntu, sem lorax/qemu) **não** builda: o preflight falha
  de forma explícita e lista o que falta. Isso é intencional.

## 7. Boot silencioso e rápido

- Kernel: `quiet splash loglevel=3 systemd.show_status=false
  rd.udev.log_level=3 vt.global_cursor_default=0` (kickstart `bootloader
  --append` para o sistema instalado; `--kernel-args` do livemedia-creator
  para a ISO live — o preflight confere se a opção existe no lorax instalado).
- Plymouth: tema próprio `nelex`, fundo branco, logo central, sem texto
  (exceto prompt de senha de disco, quando existir, em cinza discreto).
- GRUB: timeout curto e menu oculto no sistema instalado; na ISO live, menu
  mínimo (Nelex / testar mídia) — **a verificar** o que o lorax gera.
- Velocidade: autologin do usuário live, poucos serviços habilitados, sem
  animações pesadas; Brave abre maximizado na home local (custo: ~1–2 s —
  é o comportamento pedido na referência).
- Honestidade: "logo por alguns segundos" depende do hardware; o teste mede
  com `systemd-analyze` e vídeo/screenshots, sem prometer tempo fixo.

## 8. Brave: decisão pendente

- Brave **não** está nos repositórios do Fedora. O caminho oficial é o repo
  RPM da Brave (`brave-browser`, DNF5 `config-manager addrepo
  --from-repofile=...` no Fedora 41+), com `gpgcheck=1`.
- Pré-instalar na ISO implica: confiar no repo/chaves da Brave no build,
  redistribuir o binário e aceitar atualizações vindas desse repo no sistema
  instalado. O build exige `--accept-brave-repo` explícito até essa decisão
  ser registrada.
- A home é **local** (`file:///usr/share/nelex/home/index.html`) via política
  gerenciada; não depende de `nelexos.org` (domínio não confirmado).

## 9. Fora de escopo desta fase

Publicação, push para GitHub, loja de aplicativos, atualizações OTA próprias,
Secure Boot com chave própria (usa shim do Fedora), aarch64.
