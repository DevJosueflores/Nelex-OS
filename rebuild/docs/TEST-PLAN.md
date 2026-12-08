# Plano de testes — boot, instalação e comparação visual

Nenhum teste abaixo rodou ainda: não existe ISO desta reconstrução. Este plano
é o critério de aceite do primeiro build. Nada é publicado antes de passar.

## 0. Pré-build (neste scaffold)

- [ ] `python3 scripts/validate.py` verde.
- [ ] `scripts/build.sh --check-only` em host Fedora 45: preflight verde e
      kickstart renderizado sem placeholder.
- [ ] Boot ISO Everything 45 conferida contra o CHECKSUM oficial do Fedora.
- [ ] Decisão registrada sobre redistribuir o Brave (`--accept-brave-repo`).

## 1. Build

- [ ] `livemedia-creator` conclui sem erro; log arquivado.
- [ ] **Tamanho da ISO ≤ 2,0 GB** (teto de projeto). Se passar, aplicar os
      trade-offs de `ARCHITECTURE.md` §5 antes de qualquer divulgação.
- [ ] SHA256 da ISO registrada.

## 2. Boot live (QEMU UEFI e BIOS, depois hardware real)

Capturar screenshots/vídeo de cada etapa e comparar com a referência:

- [ ] Menu de boot mínimo, sem identidade Fedora/Zorin dominante.
- [ ] Plymouth: **tela branca, logo Nelex central, nenhum texto rolando**.
- [ ] Autologin do usuário live sem tela de login intermediária.
- [ ] Desktop claro: wallpaper de circuitos, `Documents`, `README.txt` e
      `Pentest` à esquerda, nenhum outro ícone.
- [ ] Brave abre maximizado na home local: logo, NELEX OS, busca e cartões
      Documentation/Downloads/Community/Pentest Lab.
- [ ] Barra inferior flutuante: launcher N, Brave, Arquivos, Terminal,
      Configurações, bandeja, relógio com data. Sem barra superior.
- [ ] Nenhuma superfície escura padrão (menus, notificações, configurações).
- [ ] Tempo de boot medido (`systemd-analyze`, vídeo): registrar o número
      real, sem prometer "alguns segundos" sem evidência.
- [ ] `cat /etc/os-release` mostra Nelex OS; hostname `nelex`.
- [ ] Área de pentest visível: pasta `Pentest`, cartão Pentest Lab, entrada
      no launcher; `nelex-pentest status` lista as ferramentas como não
      instaladas (camada 0 não infla a ISO).

## 3. Instalação (disco virtual, depois hardware real)

- [ ] Instalador Anaconda abre a partir do live, em tema claro.
- [ ] Instalação completa em disco vazio (UEFI; repetir BIOS se suportado).
- [ ] Primeiro boot do sistema instalado: Plymouth branco com logo, login
      claro do Plasma Login Manager, desktop idêntico ao live.
- [ ] Usuário criado pelo instalador tem `Documents`, `README.txt`, `Pentest`,
      painel flutuante e home do Brave (skel aplicado).
- [ ] Rede, áudio, suspensão e atualização (`dnf upgrade`) funcionam; após
      atualizar, a identidade Nelex permanece (risco conhecido do overlay —
      se quebrar, priorizar o pacote `nelex-release`).
- [ ] Secure Boot ligado boota (shim do Fedora).

## 4. Comparação visual com a referência

Screenshot final lado a lado com a imagem do Joe, conferindo item a item da
`VISUAL-SPEC.md`. Divergências esperadas e aceitáveis: relógio/data reais,
ícone genérico da referência omitido, cartão Pentest Lab adicional.
Qualquer outra divergência vira correção de config — em especial, o
`plasma-org.kde.plasma.desktop-appletsrc` do scaffold é best-effort e deve
ser substituído pelo diff de uma sessão de referência real no Fedora 45.

## 5. Itens a verificar no primeiro build (hipóteses do scaffold)

- [ ] Nome do pacote do plugin script do Plymouth no Fedora 45
      (`plymouth` basta ou é preciso pacote extra?).
- [ ] Caminho/formato de config do Plasma Login Manager
      (`/etc/plasmalogin.conf.d/` é hipótese herdada do SDDM).
- [ ] `livemedia-creator --kernel-args` existe no lorax do Fedora 45
      (o preflight já confere).
- [ ] Política gerenciada do Brave em `/etc/brave/policies/managed/` é lida
      pelo `brave-browser` do repo oficial.
- [ ] `anaconda-live` e `@kde-desktop` resolvem sem conflito com as exclusões
      (`-firefox`, `-sddm`, `-libreoffice*`).
- [ ] Quanto do visual claro o Anaconda Web UI herda do sistema.
