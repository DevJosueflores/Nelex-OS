# Arquitetura do Nelex OS 45.0

O Nelex OS 45.0 é definido neste repositório por três camadas:

1. **Kickstart** (`kickstart/nelex-os.ks.tmpl`): pacotes, serviços, boot
   silencioso, login gráfico e instalador da imagem live.
2. **Overlay** (`overlay/`): identidade Nelex — logo, wallpaper, tema de
   boot branco, home local, configurações da área de trabalho, atalhos e a
   área de pentest.
3. **Build** (`scripts/build.sh` e `.github/workflows/build-nelex-iso.yml`):
   preflight, renderização do kickstart com o overlay embutido e geração da
   ISO com `livemedia-creator`.

## Decisões de produto

- Visual todo claro/branco, do boot à área de trabalho.
- Boot rápido e silencioso: apenas a logo Nelex no centro da tela branca.
- Brave como navegador padrão, abrindo a home local do Nelex.
- Área de pentest visível na ISO; ferramentas pesadas são opcionais e ficam
  fora da imagem para controlar o tamanho.
- Teto de projeto da ISO: 2,0 GB. O build de teste atual tem 2,06 GB, ou
  seja, 57,5 MB acima do teto; a redução final depende do teste de boot e de
  uma nova rodada de enxugamento sem remover o essencial.

## Estado de validação

O build do Nelex OS 45.0 foi concluído com sucesso e o artefato de teste está
disponível na página do build indicada no README. A ISO ainda **não foi
validada em boot real**. Antes de qualquer release estável, é obrigatório
confirmar em hardware real: menu de boot, tela branca com a logo, login,
área de trabalho, Brave, Pentest Lab e instalador.

## Limites conhecidos

- A identidade ainda é aplicada por overlay durante o build; um pacote
  próprio de release do Nelex é o caminho de longo prazo.
- O firmware para GPUs NVIDIA mais novas foi omitido do build atual para
  conter o tamanho; nesses equipamentos pode haver fallback gráfico básico.
- A home local não depende de domínio externo.
