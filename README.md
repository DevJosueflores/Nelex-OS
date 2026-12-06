# Nelex OS

Sistema operacional baseado no **Fedora 45 KDE**, remasterizado por Josué Flores.

- **Nome:** Nelex OS
- **Base:** Fedora 45, KDE Plasma
- **Tema:** claro (light), branco, tecnológico, luxuoso
- **Logo:** N preto com trilhas de circuito, "NELEX OS" abaixo
- **Boot:** tela branca, logo em destaque no centro, sem texto do Fedora

## Visual

- Fundo: branco puro `#FFFFFF`
- Texto: preto `#111111` / cinza `#555555`
- Acento: preto e prata, trilhas de circuito da logo
- Ícones: Breeze Light, com acento escuro
- Janelas: cantos arredondados, sombra suave, sem exagero
- Papel de parede: branco, com a logo N discreta no centro e trilhas finas

## Inicialização — estilo Windows, rápida e limpa

- Sem texto do kernel, sem monte de letras na tela
- Boot silencioso: `quiet splash`, Plymouth branco com a logo Nelex OS
- Depois de alguns segundos, entra direto na área de trabalho
- Para ficar rápido: serviços desnecessários desligados, `systemd-analyze` para medir o boot

- Removidos da base: **todos os jogos**, apps duplicados, serviços que não usa
- Navegador padrão: **Brave** (Firefox sai)
- Mantidos: Brave, arquivos, terminal, loja de apps, configurações
- KDE Plasma no modo leve: sem efeitos pesados, sem blur excessivo

## Área de Pentest / Wi-Fi — estilo Wifislax

Pasta própria no menu, com as ferramentas no estilo Wifislax, para testar **a própria rede, com autorização**:

- **Wi-Fi:** aircrack-ng, reaver, wifite, pixiewps, bully, mdk4, hcxdumptool, hcxtools, cowpatty, iw, wireless-tools
- **Rede:** nmap, Wireshark, tcpdump, net-tools
- **Senhas / auditoria:** hashcat, John, Hydra
- **Web:** sqlmap, nikto

Nunca usar essas ferramentas na rede de outra pessoa sem autorização — isso é invasão.

## Estrutura

```
branding/        logo oficial
plymouth/        tema de boot (tela branca + logo)
sddm/            tela de login branca
wallpaper/       papel de parede oficial
kickstart/       fedora-nelex.ks — receita da ISO
```

## Como gerar a ISO

1. Num PC com Fedora 45, instale: `sudo dnf install livecd-tools spin-kickstarts`
2. Rode: `sudo livecd-creator --config=kickstart/fedora-nelex.ks --fslabel=Nelex-OS`
3. A ISO sai em `/tmp/Nelex-OS.iso` — grave num pendrive com o Fedora Media Writer ou Balena Etcher
4. Boot pelo pendrive: tela branca com a logo Nelex OS
