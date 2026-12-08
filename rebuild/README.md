# Nelex OS — reconstrução do zero (scaffold)

Distribuição própria montada a partir de pacotes oficiais de uma base mínima
(Fedora 45 + KDE Plasma), **não** um remaster da ISO antiga. Este repositório
local contém a definição completa da imagem: kickstart, overlay de identidade,
assets, script de build com preflight e plano de testes.

> **Estado atual: scaffold verificável. Nenhuma ISO foi gerada ou testada ainda.**
> O build exige um host Fedora com `lorax`/`livemedia-creator` (ver
> `docs/ARCHITECTURE.md` §6). Nada aqui foi publicado.

## Requisitos do produto (Joe, 2026-12-08)

1. **Tudo branco/light** — boot, login, desktop, navegador, instalador.
2. **Boot rápido e silencioso** — sem letreiros/textos de Linux rolando; apenas
   a logo Nelex no centro da tela branca por alguns segundos e depois a área
   de trabalho clara da imagem de referência.
3. **Sistema leve** — ISO idealmente entre **1,5 e 2 GB**; **2 GB é o teto de
   projeto** (trade-offs em `docs/ARCHITECTURE.md` §5).
4. Desktop abre como na referência: fundo branco/cinza com circuitos,
   `Documents` e `README.txt` à esquerda, Brave aberto na home do Nelex
   (logo N com circuitos, busca, cartões Documentation/Downloads/Community) e
   barra inferior flutuante com launcher em N, Brave, arquivos, terminal,
   configurações, bandeja e relógio — incluindo a **área de pentest**
   (pasta `Pentest` + cartão Pentest Lab; ferramentas sob demanda, para não
   estourar o teto de 2 GB).

## Estrutura

```
docs/ARCHITECTURE.md     decisão de arquitetura, justificativas e trade-offs
docs/VISUAL-SPEC.md      especificação visual fiel à imagem de referência
docs/TEST-PLAN.md        boot/instalação/comparação visual, critérios de aceite
docs/PENTEST.md          área de pentest em camadas e impacto de tamanho
docs/GITHUB-BUILD.md     workflow do GitHub: validação hoje, ISO só com host Fedora 45
.github/workflows/       build-iso.yml (manual; nunca publica release)
packaging/               metapacotes opcionais nelex-pentest-*
docs/SOURCES.md          fontes oficiais consultadas (2026-12-08)
kickstart/nelex-os.ks.tmpl   definição da imagem (template; overlay é embutido no build)
overlay/                 identidade: os-release, Plymouth, KDE, Brave, skel
scripts/build.sh         preflight seguro + render do kickstart + livemedia-creator
scripts/validate.py      validação local do scaffold (sem baixar ISO)
scripts/generate_assets.py   gera logo/wallpaper provisórios (PIL)
```

## Uso

```bash
python3 scripts/validate.py          # valida o scaffold neste host
scripts/build.sh --check-only        # preflight + render do kickstart (não builda)
scripts/build.sh --boot-iso /caminho/boot.iso --boot-iso-sha256 <hash> \
    --accept-brave-repo              # build real (somente host Fedora adequado)
```

O script de build **nunca publica nada**, recusa sobrescrever saída existente
e aborta no preflight se qualquer requisito faltar.

## Bloqueios conhecidos

- Logo oficial transparente ainda não recebida — os assets atuais são
  **provisórios** gerados por script (ver `overlay/usr/share/nelex/branding/`).
- Domínio `nelexos.org`: propriedade/DNS não confirmados; a home local não
  depende dele.
- Brave vem do repositório RPM oficial da Brave (não está nos repos do
  Fedora); redistribuição dentro da ISO precisa de decisão/confirmação.
- Identidade via overlay em `%post` é transitória; o caminho correto é um
  pacote RPM `nelex-release` próprio (ver ARCHITECTURE §4).
