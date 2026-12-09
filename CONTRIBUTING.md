# Contribuindo com o Nelex OS / Contributing to Nelex OS

Obrigado por querer ajudar. **Qualquer pessoa pode fazer fork e abrir um pull
request sem autorização prévia.** O merge continua dependendo da revisão e da
aprovação do mantenedor.

Thank you for helping. **Anyone can fork the repository and open a pull
request without prior authorization.** Merging still requires maintainer
review and approval.

## Por onde começar / Where to start

- Veja as issues marcadas com
  [`help wanted`](https://github.com/DevJosueflores/Nelex-OS/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22)
  e
  [`good first issue`](https://github.com/DevJosueflores/Nelex-OS/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22).
- Use as
  [Discussions](https://github.com/DevJosueflores/Nelex-OS/discussions)
  para ideias, dúvidas e relatos de hardware.
- Frentes abertas incluem teste de boot, screenshots reais, wallpapers,
  ícones/tema, documentação, acessibilidade, compatibilidade de hardware e a
  área de pentest.
- Browse `help wanted` and `good first issue`, or use Discussions for ideas,
  questions, and hardware reports.

## Estado do projeto / Project status

O Nelex OS 45.0 é um **build de teste**: a ISO foi gerada, mas o boot real
ainda não foi validado. Não apresente o build como release estável nem afirme
que algo foi testado sem evidência. Teste primeiro pelo pendrive e faça backup
antes de qualquer instalação.

Nelex OS 45.0 is a **test build**: the ISO was built, but real-hardware boot
has not yet been validated. Do not present it as a stable release or claim
testing without evidence. Test from USB first and back up before installing.

## Regras importantes / Important rules

- Não remova nem modifique as imagens de identidade do Nelex OS sem aprovação
  explícita do mantenedor.
- Mantenha a identidade clara/leve do Nelex e não copie a identidade visual de
  outro sistema.
- Envie apenas trabalho original ou material com licença compatível e crédito.
- Não inclua senhas, tokens, chaves ou dados pessoais em issues, commits ou
  capturas de tela.
- Ferramentas de pentest devem ser apresentadas apenas para uso autorizado e
  defensivo/educacional.
- Do not remove or modify Nelex identity images without explicit maintainer
  approval. Submit original or properly licensed work only, and never include
  credentials or personal data.

## Fluxo de pull request / Pull request flow

1. Faça fork e crie uma branch descritiva.
2. Faça uma mudança pequena e focada; atualize a documentação quando necessário.
3. Rode as validações locais:

   ```bash
   python3 scripts/validate.py
   bash -n scripts/build.sh overlay/usr/bin/nelex-pentest
   ```

4. Abra o PR explicando o problema, a mudança, como testou e qualquer limite
   conhecido. Capturas reais ajudam em mudanças visuais.
5. Responda à revisão. O mantenedor decide o merge.

Fork, create a focused branch, run the local checks above, explain what
changed and how you tested it, and respond to review. The maintainer decides
whether to merge.
