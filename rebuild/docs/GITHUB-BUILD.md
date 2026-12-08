# Build pelo GitHub — o que dá e o que não dá

Workflow: `.github/workflows/build-iso.yml` (manual, `workflow_dispatch`).
Nada aqui publica release: ISO gerada vira **artefato de teste** (14 dias),
conforme `TEST-PLAN.md`. Publicar continua sendo decisão separada, depois
do teste de boot.

## Caminho A — validação no GitHub (funciona hoje, sem hardware novo)

Job `validate` em runner hospedado pelo GitHub:

- `python3 scripts/validate.py` (mesma validação feita localmente);
- `bash -n` nos scripts.

É só conferência da receita. **Não gera ISO.**

## Caminho B — ISO completa (precisa de host Fedora 45)

O build real (`scripts/build.sh` → `livemedia-creator`) exige, por preflight:

- Fedora 45+ x86_64 (lorax da mesma release do alvo);
- `lorax` + `lorax-lmc-virt` e QEMU/KVM;
- ≥ 25 GB livres; boot ISO oficial conferida por SHA256 (o workflow baixa
  a ISO Everything 45 e o `CHECKSUM` oficial e extrai o hash — nada fixo).

Por isso o job `build-iso` mira um **runner self-hosted** com as labels
`self-hosted, linux, nelex-fedora45`. Sem esse runner, o job nem roda —
não é limitação do workflow, é do lorax: runner hospedado do GitHub não
tem host Fedora nem os privilégios (KVM/loop) que o modo virtualizado
precisa. Tentar forçar build completo em runner hospedado gastaria tempo
para bater no mesmo preflight que protege o build local.

Para habilitar o Caminho B: registrar uma máquina/VM Fedora 45 como
self-hosted runner do repositório, com `lorax`, `lorax-lmc-virt` e
`qemu-system-x86_64` instalados e KVM disponível.

## Entradas do dispatch

- `accept_brave_repo` (padrão: falso) — equivale ao `--accept-brave-repo`
  do `build.sh`: só ligar quando a redistribuição do Brave dentro da ISO
  estiver decidida (ver `ARCHITECTURE.md` §8).
- `build_iso` (padrão: falso) — liga o job do Caminho B. Sem runner
  self-hosted Fedora 45, deixa desligado.

## Depois do build

1. Conferir tamanho ≤ 2 GB (gate no workflow; trade-offs em
   `ARCHITECTURE.md` §5) e o `SHA256SUMS` do artefato.
2. Baixar o artefato e rodar o `TEST-PLAN.md` (boot QEMU UEFI/BIOS,
   screenshots contra a referência, instalação em disco virtual).
3. Só depois discutir publicação. Este workflow não publica nada.
