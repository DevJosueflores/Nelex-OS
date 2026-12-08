# Build do Nelex OS no GitHub Actions

O workflow `.github/workflows/build-nelex-iso.yml` gera a ISO do Nelex OS
45.0 e publica um artefato temporário de teste. Ele não cria release estável.

## Build atual

- Página: https://github.com/DevJosueflores/Nelex-OS/actions/runs/48116229106
- Artefato: `NelexOS-45.0-x86_64-ISO`
- Arquivo: `NelexOS-45.0-x86_64.iso`
- Tamanho: 2.057.545.728 bytes (2,06 GB)
- Disponibilidade: até 22 de dezembro de 2026
- Estado: build concluído; boot real ainda não validado

## Como o workflow trabalha

1. Faz checkout da `main`.
2. Libera espaço em disco no runner.
3. Executa `scripts/build.sh --no-virt --accept-brave-repo` no ambiente de
   build compatível com a definição da imagem.
4. Gera `SHA256SUMS`, inspeciona a estrutura da ISO e o conteúdo principal
   da identidade Nelex.
5. Publica a ISO e o checksum como artefato temporário, além dos logs.

Novos builds são disparados manualmente pela aba Actions. Depois de cada
build, baixe o artefato, confira o checksum e faça o teste de boot em
pendrive antes de considerar qualquer publicação estável.
