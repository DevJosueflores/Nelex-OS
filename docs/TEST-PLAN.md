# Plano de testes do Nelex OS 45.0

Estado atual: ISO gerada com sucesso; **boot real ainda não validado**.

## Antes do teste

- [ ] Baixar o artefato `NelexOS-45.0-x86_64-ISO` da página do build.
- [ ] Conferir o SHA256 da ISO com o arquivo `SHA256SUMS`.
- [ ] Gravar a ISO em um pendrive bootável, sobrescrevendo o conteúdo
      anterior do pendrive.
- [ ] Confirmar no firmware do computador que o boot será pelo pendrive.

## Boot e área de trabalho

- [ ] Menu de boot mostra a entrada do Nelex OS 45.
- [ ] Tela branca com a logo Nelex no centro, sem textos rolando.
- [ ] Login gráfico claro ou entrada direta na sessão live.
- [ ] Área de trabalho clara com fundo de circuitos.
- [ ] `Documents` e `README.txt` visíveis à esquerda.
- [ ] Barra inferior flutuante com launcher em N, Brave, arquivos, terminal,
      configurações, bandeja e relógio.
- [ ] Brave abre na home local do Nelex OS 45.0.
- [ ] Pasta e cartão Pentest Lab visíveis.

## Sistema e instalador

- [ ] Rede, áudio, brilho e suspensão funcionam no hardware testado.
- [ ] `nelex-pentest status` e `nelex-pentest list` funcionam.
- [ ] Instalador abre com identidade Nelex e conclui uma instalação de teste
      em disco descartável ou máquina virtual.
- [ ] Sistema instalado reinicia com a mesma identidade visual.

## Critério para release estável

Só publicar release estável depois de registrar o resultado do boot real,
corrigir bloqueios encontrados e confirmar que a ISO testada é exatamente a
mesma que será distribuída.
