# Nelex OS 45.0

Sistema operacional leve, claro e com identidade própria. O Nelex OS abre com
uma tela branca e a logo Nelex, chega a uma área de trabalho clara com Brave
na página inicial do Nelex e mantém uma área de pentest visível, com
ferramentas instaladas sob demanda para preservar o tamanho da ISO.

> **Estado atual: build de teste.** A ISO do Nelex OS 45.0 foi gerada com
> sucesso, mas ainda **não foi validada em boot real**. Não trate este build
> como release estável.

## Download de teste

- **Build:** [Nelex OS 45.0 — página do build](https://github.com/DevJosueflores/Nelex-OS/actions/runs/48116229106)
- **Artefato:** `NelexOS-45.0-x86_64-ISO`
- **Disponibilidade do artefato:** até 22 de dezembro de 2026
- **Arquivo da ISO:** `NelexOS-45.0-x86_64.iso`
- **Tamanho:** 2.057.545.728 bytes (2,06 GB)

Baixe o artefato na página do build, extraia a ISO e grave-a em um pendrive
bootável para testar. O próximo marco é confirmar em hardware real a tela
branca com a logo, a área de trabalho clara, o Brave e a área de pentest.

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
docs/                arquitetura, visual, pentest, fontes e plano de testes
kickstart/           definição da imagem
overlay/             identidade Nelex aplicada ao sistema
packaging/           metapacotes opcionais da área de pentest
scripts/             build, validação e geração de assets
```

## Validação local

```bash
python3 scripts/validate.py
bash -n scripts/build.sh overlay/usr/bin/nelex-pentest
```

O build completo é executado pelo workflow do GitHub Actions e publica apenas
um artefato temporário de teste; ele não cria uma release estável.

---

# Nelex OS 45.0 — English

Nelex OS is a light, bright operating system with its own identity. It starts
with a white screen and the Nelex logo, opens a clear desktop with Brave on
the Nelex home page, and includes a visible pentest area whose tools are
installed on demand to keep the ISO lean.

> **Current status: test build.** The Nelex OS 45.0 ISO was built
> successfully, but it has **not yet been validated in a real boot test**. Do
> not treat this build as a stable release.

## Test download

- **Build:** [Nelex OS 45.0 — build page](https://github.com/DevJosueflores/Nelex-OS/actions/runs/48116229106)
- **Artifact:** `NelexOS-45.0-x86_64-ISO`
- **Artifact availability:** until December 22, 2026
- **ISO file:** `NelexOS-45.0-x86_64.iso`
- **Size:** 2,057,545,728 bytes (2.06 GB)

Download the artifact from the build page, extract the ISO, and write it to a
bootable USB drive for testing. The next milestone is confirming the white
logo screen, clear desktop, Brave, and pentest area on real hardware.

## Included in Nelex OS 45.0

- Quiet boot with a white screen and the Nelex logo.
- Clear desktop with a circuit background and floating bottom bar.
- Brave as the default browser, opening the local Nelex home page.
- **Pentest Lab** folder and shortcut; heavy tools stay outside the ISO and
  are installed on demand.
- Complete image definition in this repository: kickstart, identity overlay,
  build scripts, and validation.
