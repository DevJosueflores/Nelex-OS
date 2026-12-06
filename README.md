# Nelex OS

<p align="center">
  <img src="branding/nelex-os-logo-v2.jpg" alt="Nelex OS" width="520">
</p>

<p align="center">
  <strong>Sistema operacional leve, bonito e luxuoso, baseado no Fedora 45 KDE Plasma.</strong><br>
  Tema claro, boot limpo estilo Windows, navegador Brave e área de pentest Wi-Fi.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Base-Fedora_45_KDE-51A2DA?style=flat-square">
  <img src="https://img.shields.io/badge/Tema-Claro_Luxuoso-white?style=flat-square">
  <img src="https://img.shields.io/badge/Navegador-Brave-FB542B?style=flat-square">
  <img src="https://img.shields.io/badge/Boot-Branco_com_logo-111111?style=flat-square">
</p>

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

- **Layout:** exatamente o Fedora 45 KDE Plasma, só refinado para mais luxuoso
- **Tema:** claro, branco puro `#FFFFFF`, texto preto `#111111`
- **Acento:** preto e prata, seguindo as trilhas de circuito da logo
- **Janelas:** Breeze Light, cantos arredondados leves, sombra suave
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

### Opção 1 — ISO pronta (recomendado)

1. Abra a aba **Actions** deste repositório
2. Clique no workflow **Build Nelex OS ISO**
3. Clique na última execução com sucesso
4. Baixe o artefato **NelexOS-ISO**
5. O arquivo dentro é a ISO do Nelex OS, pronta para gravar no pendrive

### Opção 2 — Gerar a ISO no seu PC com Fedora

1. Instale o Fedora 45 no seu PC
2. Instale as ferramentas de build:
   ```bash
   sudo dnf install -y livecd-tools spin-kickstarts git
   ```
3. Baixe este repositório:
   ```bash
   git clone https://github.com/DevJosueflores/Nelex-OS.git
   cd Nelex-OS
   ```
4. Gere a ISO:
   ```bash
   sudo livecd-creator --config=kickstart/fedora-nelex.ks --fslabel=Nelex-OS
   ```
5. A ISO sai em `/tmp/Nelex-OS.iso`

## 💾 Criar o pendrive bootável

1. Baixe a ISO (Opção 1 ou Opção 2 acima)
2. Use o **Fedora Media Writer** ou o **Balena Etcher**
3. Selecione a ISO e o pendrive (mínimo 8 GB)
4. Grave e espere terminar
5. Reinicie o PC, entre na BIOS/UEFI e escolha boot pelo pendrive
6. Vai aparecer a tela branca com a logo Nelex OS, e depois a área de trabalho

## 📁 Estrutura do repositório

```
Nelex-OS/
├── branding/
│   ├── nelex-os-logo.jpg      # Logo oficial
│   └── boot-screen.jpg        # Tela de boot
├── wallpaper/
│   └── nelex-os-wallpaper.jpg # Papel de parede oficial
├── plymouth/
│   ├── nelex-os.plymouth      # Tema de boot
│   └── nelex-os.script        # Script do boot branco
├── kickstart/
│   └── fedora-nelex.ks        # Receita da ISO
├── .github/workflows/
│   └── build-iso.yml          # Build automático da ISO
└── README.md
```

## 📬 Contato

- **GitHub:** [github.com/DevJosueflores](https://github.com/DevJosueflores)
- **Instagram:** [@josueflores.oficial](https://instagram.com/josueflores.oficial)

---

<p align="center"><strong>Nelex OS — leve, bonito e luxuoso.</strong></p>
