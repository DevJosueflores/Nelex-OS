# Nelex OS 45.0

<p align="center">
  <img src="branding/nelex-os-logo-v2.jpg" alt="Identidade visual do Nelex OS" width="420">
</p>

Sistema operacional leve, claro e com identidade própria. O Nelex OS abre com
uma tela branca e a logo Nelex, chega a uma área de trabalho clara com Brave
na página inicial do Nelex e mantém uma área de pentest visível, com
ferramentas instaladas sob demanda para preservar o tamanho da ISO.

> **Estado atual: build de teste.** A ISO do Nelex OS 45.0 foi gerada com
> sucesso, mas ainda **não foi validada em boot real**. Não trate este build
> como release estável e teste primeiro pelo pendrive, sem instalar.

## Baixar e testar a ISO 45.0

### Informações do build

- **Página do build:** [Nelex OS 45.0](https://github.com/DevJosueflores/Nelex-OS/actions/runs/48116229106)
- **Artefato:** `NelexOS-45.0-x86_64-ISO`
- **Disponibilidade do artefato:** até 22 de dezembro de 2026
- **Arquivo da ISO:** `NelexOS-45.0-x86_64.iso`
- **Tamanho:** 2.057.545.728 bytes (**2,06 GB / 1,92 GiB**)
- **SHA256:** `6551cfe7a5cf160859978bb848df4b5364c2b1c806b98d57c53e708fac622afb`

### O que você precisa

- Um computador x86_64 para testar.
- Um pendrive de pelo menos 4 GB. **Todos os dados do pendrive serão
  apagados durante a gravação**, então faça backup antes.
- O [balenaEtcher](https://etcher.balena.io/) ou outra ferramenta de gravação
  de ISO bootável.

### Passo a passo

1. Abra a [página do build do Nelex OS 45.0](https://github.com/DevJosueflores/Nelex-OS/actions/runs/48116229106).
2. Na seção **Artifacts**, baixe `NelexOS-45.0-x86_64-ISO`.
3. Extraia o arquivo baixado. Dentro dele devem estar
   `NelexOS-45.0-x86_64.iso` e `SHA256SUMS`.
4. Opcional, mas recomendado: confira o SHA256 da ISO e compare com o valor
   acima.
   - Linux/macOS: `sha256sum NelexOS-45.0-x86_64.iso`
   - Windows PowerShell: `Get-FileHash .\NelexOS-45.0-x86_64.iso -Algorithm SHA256`
5. Abra o balenaEtcher e clique em **Flash from file**.
6. Selecione `NelexOS-45.0-x86_64.iso`.
7. Clique em **Select target** e escolha o pendrive correto. Confira a
   capacidade e o nome do dispositivo para não apagar outro disco.
8. Clique em **Flash!** e aguarde a gravação e a validação terminarem.
9. Ejete o pendrive com segurança, conecte-o ao computador de teste e
   reinicie.
10. Abra o menu de boot do computador — a tecla varia por fabricante, como
    F12, F11, F8, Esc ou Del — e selecione o pendrive.
11. No menu do Nelex, escolha **Start Nelex OS 45** para testar sem instalar.
12. Confirme a tela branca com a logo, a área de trabalho clara, o Brave e a
    área **Pentest Lab**.

### Instalar depois do teste

Só instale depois que o teste pelo pendrive funcionar no seu hardware e após
fazer backup dos arquivos importantes. Na sessão de teste, abra o instalador
pelo launcher e siga as etapas na tela. Preste atenção especial à seleção do
disco: uma instalação pode apagar o sistema e os dados existentes.

Como este ainda é um build de teste sem boot validado, o caminho recomendado
é testar primeiro em um computador ou disco que possa ser apagado.

## O que está no Nelex OS 45.0

- Boot silencioso com tela branca e logo Nelex.
- Área de trabalho clara, com fundo de circuitos e barra inferior flutuante.
- Brave como navegador padrão, abrindo na home local do Nelex.
- Pasta e atalho **Pentest Lab**; ferramentas pesadas ficam fora da ISO e são
  instaladas sob demanda.
- Definição completa da imagem neste repositório: kickstart, overlay de
  identidade, scripts de build e validação.

## Estrutura do repositório

```text
.github/workflows/   build da ISO no GitHub Actions
branding/            imagens de identidade do Nelex OS
desktop/             imagens da área de trabalho
docs/                arquitetura, visual, pentest, fontes e plano de testes
kickstart/           definição da imagem
overlay/             identidade Nelex aplicada ao sistema
packaging/           metapacotes opcionais da área de pentest
scripts/             build, validação e geração de assets
wallpaper/           papéis de parede do Nelex OS
```

## Validação local

```bash
python3 scripts/validate.py
bash -n scripts/build.sh overlay/usr/bin/nelex-pentest
```

O build completo é executado pelo workflow do GitHub Actions e publica apenas
um artefato temporário de teste; ele não cria uma release estável.

## Contribua com o Nelex OS

As portas estão abertas: qualquer pessoa pode fazer fork e abrir um pull
request sem autorização prévia; o merge depende da revisão e aprovação do
mantenedor.

- Leia o [guia de contribuição](CONTRIBUTING.md).
- Escolha uma issue
  [`help wanted`](https://github.com/DevJosueflores/Nelex-OS/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22)
  ou
  [`good first issue`](https://github.com/DevJosueflores/Nelex-OS/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22).
- Converse nas
  [Discussions](https://github.com/DevJosueflores/Nelex-OS/discussions).
- Ajude com teste de boot, screenshots reais, wallpapers, ícones/tema,
  documentação, acessibilidade, hardware e área de pentest.


---

# Nelex OS 45.0 — English

Nelex OS is a light, bright operating system with its own identity. It starts
with a white screen and the Nelex logo, opens a clear desktop with Brave on
the Nelex home page, and includes a visible pentest area whose tools are
installed on demand to keep the ISO lean.

> **Current status: test build.** The Nelex OS 45.0 ISO was built
> successfully, but it has **not yet been validated in a real boot test**. Do
> not treat this build as a stable release; test it from USB before installing.

## Download and test the 45.0 ISO

### Build information

- **Build page:** [Nelex OS 45.0](https://github.com/DevJosueflores/Nelex-OS/actions/runs/48116229106)
- **Artifact:** `NelexOS-45.0-x86_64-ISO`
- **Artifact availability:** until December 22, 2026
- **ISO file:** `NelexOS-45.0-x86_64.iso`
- **Size:** 2,057,545,728 bytes (**2.06 GB / 1.92 GiB**)
- **SHA256:** `6551cfe7a5cf160859978bb848df4b5364c2b1c806b98d57c53e708fac622afb`

### What you need

- An x86_64 computer for testing.
- A USB drive of at least 4 GB. **All data on the USB drive will be erased
  while flashing**, so back it up first.
- [balenaEtcher](https://etcher.balena.io/) or another bootable ISO flashing
  tool.

### Step by step

1. Open the [Nelex OS 45.0 build page](https://github.com/DevJosueflores/Nelex-OS/actions/runs/48116229106).
2. Under **Artifacts**, download `NelexOS-45.0-x86_64-ISO`.
3. Extract the downloaded file. It should contain
   `NelexOS-45.0-x86_64.iso` and `SHA256SUMS`.
4. Optional but recommended: verify the ISO SHA256 against the value above.
   - Linux/macOS: `sha256sum NelexOS-45.0-x86_64.iso`
   - Windows PowerShell: `Get-FileHash .\NelexOS-45.0-x86_64.iso -Algorithm SHA256`
5. Open balenaEtcher and click **Flash from file**.
6. Select `NelexOS-45.0-x86_64.iso`.
7. Click **Select target** and choose the correct USB drive. Check its name
   and capacity so you do not erase another disk.
8. Click **Flash!** and wait for writing and validation to finish.
9. Safely eject the USB drive, connect it to the test computer, and restart.
10. Open the computer boot menu — the key varies by manufacturer, such as
    F12, F11, F8, Esc, or Del — and select the USB drive.
11. In the Nelex menu, choose **Start Nelex OS 45** to test without
    installing.
12. Confirm the white logo screen, clear desktop, Brave, and **Pentest Lab**
    area.

### Install after testing

Install only after the USB test works on your hardware and after backing up
important files. In the test session, open the installer from the launcher
and follow the on-screen steps. Pay close attention to disk selection: an
installation can erase the existing system and data.

Because this is still a test build without validated boot, the recommended
path is to test first on a computer or disk that can be erased.

## Included in Nelex OS 45.0

- Quiet boot with a white screen and the Nelex logo.
- Clear desktop with a circuit background and floating bottom bar.
- Brave as the default browser, opening the local Nelex home page.
- **Pentest Lab** folder and shortcut; heavy tools stay outside the ISO and
  are installed on demand.
- Complete image definition in this repository: kickstart, identity overlay,
  build scripts, and validation.

## Contribute to Nelex OS

The doors are open: anyone can fork the repository and open a pull request
without prior authorization; merging requires maintainer review and approval.

- Read the [contributing guide](CONTRIBUTING.md).
- Pick a
  [`help wanted`](https://github.com/DevJosueflores/Nelex-OS/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22)
  or
  [`good first issue`](https://github.com/DevJosueflores/Nelex-OS/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22).
- Join the
  [Discussions](https://github.com/DevJosueflores/Nelex-OS/discussions).
- Help with boot testing, real screenshots, wallpapers, icons/theme,
  documentation, accessibility, hardware, and the pentest area.
