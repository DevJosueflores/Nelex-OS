# Fontes consultadas (2026-12-08)

Somente documentação pública oficial foi usada para decisões de
disponibilidade. Itens de terceiros estão marcados e servem apenas como
estimativa, nunca como garantia.

## Fedora / Lorax / KDE (oficial)

- Lorax — `livemedia-creator`: cria mídia bootável (ISO live) com Anaconda,
  kickstart e Lorax; entradas mínimas `--make-iso`, `--iso` (boot ISO do
  Anaconda) e `--ks`; modo virtualizado usa QEMU, `--no-virt` exige
  componentes TUI do Anaconda.
  https://weldr.io/lorax/f38-branch/livemedia-creator.html
- Fedora Packages — `lorax` disponível para Fedora 45 (45.4-1.fc45 no índice),
  incluindo `livemedia-creator`; também `lorax-lmc-novirt`/`lorax-lmc-virt`.
  https://packages.fedoraproject.org/pkgs/lorax/lorax/
- Fedora Packages — `livesys-scripts` 0.9.7-2.fc45 no Fedora 45 (scripts de
  autoconfiguração de mídia live, incluindo sessão KDE).
  https://packages.fedoraproject.org/pkgs/livesys-scripts/livesys-scripts/
- Fedora Packages — `fedora-release-kde-desktop` 45-0.10 no Fedora 45.
  https://packages.fedoraproject.org/pkgs/fedora-release/fedora-release-kde-desktop/
- Fedora Wiki — repositórios: mirrorlist `repo=fedora-45&arch=x86_64` e
  `repo=updates-released-f45&arch=x86_64`.
  https://fedoraproject.org/w/index.php?title=Repositories&oldid=388825
- Fedora — downloads diversos: Fedora Everything 45 Network Install x86_64
  (1,2 GiB) existe; é a boot ISO do Anaconda para o build.
  https://fedoraproject.org/misc/
- Fedora Wiki — Plasma Login Manager substitui o SDDM nas variantes KDE;
  pacote `plasma-login-manager`, serviço `plasmalogin.service`.
  https://fedoraproject.org/wiki/Changes/PlasmaLoginManager
- Fedora package-announce — `plasma-login-manager` 6.8.1-1.fc45 no Fedora 45.
  https://lists.fedoraproject.org/archives/list/package-announce@lists.fedoraproject.org/message/VIZ4WGJGQM2VZ5GFJUPTZJUCL5ZVG5QZ/
- Image Builder/osbuild — ISO `generic-iso` é para containers bootáveis
  (bootc); base da decisão de não usar nesta fase.
  https://osbuild.org/docs/developer-guide/projects/image-builder/advanced/bootc/isos/

## Brave

- Brave não está nos repos do Fedora; o caminho é o repositório RPM oficial da
  Brave com pacote `brave-browser` (DNF5 no Fedora 41+:
  `config-manager addrepo --from-repofile=https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo`).
  Confirmado em guias de terceiros que reproduzem as instruções oficiais da
  Brave; **reconfirmar na página oficial da Brave antes do primeiro build**:
  https://computingforgeeks.com/install-brave-web-browser-on-fedora/
- Tamanho do Brave no Fedora 45 (terceiro, medido): download ~144 MiB,
  instalado ~465 MiB. Usado só na estimativa de tamanho.

## Pacotes de pentest verificados no Fedora 45 (oficial, 2026-12-08)

- `nmap` 7.92-12.fc45 e `nmap-ncat` — https://packages.fedoraproject.org/pkgs/nmap/nmap/
- `tcpdump` 4.99.7-1.fc45 — https://packages.fedoraproject.org/pkgs/tcpdump/tcpdump/
- `hydra` 9.7-5.fc45 — https://packages.fedoraproject.org/pkgs/hydra/hydra/
- `whatweb` 0.6.4-1.fc45 (índice Fedora Packages)
- `wireshark` 4.6.8-3.fc45 — https://packages.fedoraproject.org/pkgs/wireshark/wireshark/
- `aircrack-ng` 1.7 snapshot fc45 — https://packages.fedoraproject.org/pkgs/aircrack-ng/aircrack-ng-doc/
- `hashcat` 7.1.2-6.fc45 — https://packages.fedoraproject.org/pkgs/hashcat/hashcat
- `nikto`: apenas EPEL (não Fedora 45). `sqlmap`: não encontrado no Fedora.
  Ambos fora do conjunto oficial até decisão sobre fonte de terceiros.

## Estimativas de terceiros (não oficiais)

- Grupo `@kde-desktop` no Fedora 45: 474 pacotes / ~2 GiB instalados;
  `@kde-desktop-environment`: 705 pacotes / ~3 GiB (dry-runs de terceiro).
  https://computingforgeeks.com/install-kde-plasma-environment-on-fedora/
- `anaconda-live` existe como pacote de instalação live (depende de
  `anaconda-webui`). Índice de terceiros; confirmar no host de build com
  `dnf repoquery anaconda-live`.
