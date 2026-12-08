# Nelex OS

## Download

**[Baixar a ISO do Nelex OS (Release v1.0.0)](https://github.com/DevJosueflores/Nelex-OS/releases/tag/v1.0.0)** — a ISO vai em três arquivos (limite de 2 GB por arquivo do GitHub); as instruções para juntar as partes estão na página da release.

<p align="center">
  <img src="branding/nelex-os-logo-v2.jpg" alt="Nelex OS" width="520">
</p>

<p align="center">
  <strong>Sistema operacional leve, bonito e luxuoso, baseado no Zorin OS 18 (Ubuntu 24.04 LTS).</strong><br>
  Tema claro, boot limpo estilo Windows, navegador Brave e área de pentest Wi-Fi.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Base-Zorin_OS_18-15A6F0?style=flat-square">
  <img src="https://img.shields.io/badge/Ubuntu-24.04_LTS-E95420?style=flat-square">
  <img src="https://img.shields.io/badge/Tema-Claro_Luxuoso-white?style=flat-square">
  <img src="https://img.shields.io/badge/Navegador-Brave-FB542B?style=flat-square">
  <img src="https://img.shields.io/badge/Boot-Branco_com_logo-111111?style=flat-square">
  <img src="https://img.shields.io/badge/ISO-%7E3_GB-2E7D32?style=flat-square">
</p>

## 🌍 In English

**Nelex OS** is a remaster of **Zorin OS 18 Core** (Ubuntu 24.04 LTS) with its own visual identity: a clean light theme, a white boot screen with the Nelex logo, **Brave** as the default browser, and a built-in **Wi-Fi pentest toolset**. The ISO is built automatically by GitHub Actions from the build script in this repository.

📥 **Download:** [Nelex OS v1.0.0](https://github.com/DevJosueflores/Nelex-OS/releases/tag/v1.0.0) — the ISO ships in parts (GitHub's 2 GB per-file limit); the release page explains how to join them and verify the checksum.

The full documentation below is in Portuguese. Contributions, testing reports and translations are very welcome!

---

## 👀 Visual

<p align="center">
  <img src="branding/boot-screen-v2.jpg" alt="Tela de boot do Nelex OS" width="800">
</p>

<p align="center"><em>Tela de boot: branca, com a logo Nelex OS em destaque no centro.</em></p>

### 🖥️ Área de trabalho

<p align="center">
  <img src="desktop/nelex-os-desktop-brave.jpg" alt="Área de trabalho do Nelex OS com o Brave" width="800">
</p>

<p align="center"><em>Área de trabalho com o Brave aberto — prévia de como o sistema fica instalado.</em></p>

<p align="center">
  <img src="desktop/nelex-os-desktop-menu.jpg" alt="Menu do Nelex OS com Área de Pentest" width="800">
</p>

<p align="center"><em>Menu inicial, com Brave, Arquivos, Terminal e a Área de Pentest — prévia.</em></p>

- **Layout:** Zorin OS 18, visual parecido com o Windows, só refinado para mais luxuoso
- **Tema:** claro, branco puro `#FFFFFF`, texto preto `#111111`
- **Acento:** preto e prata, seguindo as trilhas de circuito da logo
- **Janelas:** cantos arredondados leves, sombra suave
- **Papel de parede:** branco, com a logo Nelex OS

## ⚡ Inicialização

- Rápida, estilo Windows
- Sem texto do kernel, sem monte de letras na tela
- Só a tela branca com a logo, e depois direto para a área de trabalho
- Boot silencioso: `quiet splash`

## 🌐 Navegador padrão: Brave

O Brave já vem instalado e como padrão. Firefox não vem no sistema.

## 🎮 Jogos

Nenhum. Todos os jogos foram removidos para o sistema ficar leve.

## 🛡️ Área de Pentest

Pasta própria no menu, com ferramentas para testar **a sua própria rede Wi-Fi, com autorização**:

- **Wi-Fi:** aircrack-ng, reaver, wifite, pixiewps, bully, mdk4, hcxdumptool, hcxtools, cowpatty, iw
- **Rede:** nmap, Wireshark, tcpdump
- **Senhas / auditoria:** hashcat, John, Hydra
- **Web:** sqlmap, nikto

> Use essas ferramentas somente na sua própria rede, com autorização. Usar na rede de outra pessoa sem permissão é invasão.

## 📥 Baixar a ISO

**A única ISO para baixar aqui é a do Nelex OS** — não há opção de baixar a ISO do Zorin neste repositório.

A ISO do Nelex OS tem cerca de 3 GB e já vem com tudo: tema branco, Brave, sem jogos e com a Área de Pentest.

### ISO pronta (recomendado)

1. Abra a aba **Actions** deste repositório
2. Clique no workflow **Build Nelex OS ISO**
3. Clique na última execução com sucesso
4. Baixe o artefato **NelexOS-ISO**
5. O arquivo dentro é a ISO do Nelex OS (`Nelex-OS.iso`), pronta para gravar no pendrive

> Se preferir gerar a ISO no seu PC, siga a Opção 2 abaixo — ela também gera **só a ISO do Nelex OS** (`Nelex-OS.iso`), nada de baixar outra ISO.

### Opção 2 — Gerar a ISO do Nelex OS no seu PC com Ubuntu

1. Instale o Ubuntu 24.04 no seu PC
2. Instale as ferramentas de build:
   ```bash
   sudo apt-get update
   sudo apt-get install -y curl xorriso squashfs-tools imagemagick python3
   ```
3. Baixe este repositório:
   ```bash
   git clone https://github.com/DevJosueflores/Nelex-OS.git
   cd Nelex-OS
   ```
4. Gere a ISO (precisa de root, demora de 20 a 40 minutos):
   ```bash
   sudo ./build/build-zorin.sh
   ```
5. A ISO sai como `Nelex-OS.iso`, na raiz do repositório

## 💾 Criar o pendrive bootável

1. Baixe a ISO (Opção 1 ou Opção 2 acima)
2. Use o **Balena Etcher** ou o **Rufus**
3. Selecione a ISO e o pendrive (mínimo 8 GB)
4. Grave e espere terminar
5. Reinicie o PC, entre na BIOS/UEFI e escolha boot pelo pendrive
6. Vai aparecer a tela branca com a logo Nelex OS, e depois a área de trabalho

## 🔧 Como a ISO do Nelex OS é montada

A ISO do Nelex OS é montada a partir da base do Zorin OS 18 Core, que fica só dentro do processo de build — **não é uma opção de download para quem vai instalar**. O resultado final é sempre só a ISO do Nelex OS (`Nelex-OS.iso`):

1. O script `build/build-zorin.sh` parte da base do Zorin OS 18 Core, já pronta e comprovada, em vez de montar tudo do zero
2. Extrai a base e descompacta o `casper/filesystem.squashfs`
3. Dentro do sistema: instala o Brave (navegador padrão), as ferramentas da Área de Pentest e remove Firefox, jogos e LibreOffice — é isso que leva a ISO de 3,5 GB para cerca de 3 GB
4. Aplica o branding Nelex OS: papel de parede, tema claro, Plymouth branco com a logo e boot silencioso estilo Windows
5. Recria o initrd (para o Plymouth novo aparecer no boot) e o squashfs (xz)
6. Remonta a ISO híbrida BIOS+UEFI com `xorriso`, reaproveitando os arquivos de boot originais da base

## 📁 Estrutura do repositório

```
Nelex-OS/
├── build/
│   └── build-zorin.sh         # Script que monta a ISO (Zorin OS 18)
├── branding/
│   ├── nelex-os-logo-v2.jpg   # Logo oficial
│   └── boot-screen-v2.jpg     # Tela de boot
├── wallpaper/
│   └── nelex-os-wallpaper-v2.jpg # Papel de parede oficial
├── plymouth/
│   ├── nelex-os.plymouth      # Tema de boot
│   └── nelex-os.script        # Script do boot branco
├── desktop/
│   ├── nelex-os-desktop-brave.jpg # Prévia da área de trabalho
│   └── nelex-os-desktop-menu.jpg  # Prévia do menu
├── .github/workflows/
│   └── build-iso.yml          # Build automático da ISO
├── .gitignore                 # Ignora a pasta de build e a ISO gerada
├── LICENSE                    # Licença MIT do código do projeto
└── README.md
```

## 📬 Contato

- **GitHub:** [github.com/DevJosueflores](https://github.com/DevJosueflores)
- **Instagram:** [@josueflores.oficial](https://instagram.com/josueflores.oficial)

## 📄 Licença

O código deste projeto (script de build, branding e configurações) é distribuído sob a [Licença MIT](LICENSE).

O Nelex OS é um **remaster do Zorin OS 18 Core (Ubuntu 24.04 LTS)**: o sistema-base e todos os seus componentes (kernel, pacotes, temas e softwares incluídos) permanecem sob as licenças dos seus respectivos projetos e autores. As marcas Zorin OS, Ubuntu e demais marcas citadas pertencem aos seus respectivos donos. Este projeto **não tem afiliação** com o Zorin Group nem com a Canonical.

---

<p align="center"><strong>Nelex OS — leve, bonito e luxuoso.</strong></p>
