# 0003 · Plataforma: navegador primeiro

- **Data:** 01/12/2026
- **Status:** aceita ("com o navegador mesmo"), a confirmar na pergunta P10

## Decisão
O jogo roda **no navegador do PC**, com teclado e mouse. A Steam fica como opção para depois do MVP online (Fase 3), reaproveitando o mesmo projeto Godot.

## Como funciona hoje
- A cada atualização da `main`, o GitHub Actions valida o projeto, gera a versão web e publica no GitHub Pages.
- O dono testa pelo link, sem instalar nada.

## Consequências
- Exportação Web sem threads: hospedagem simples (GitHub Pages hoje; outro serviço no lançamento).
- Orçamento de desempenho apertado: medimos o FPS no PC do dono a cada versão.
- Multiplayer via WebSocket/WebRTC.
- Contra trapaça, a identidade vem do login (ex.: Discord ou Google), e o ranking e o sorteio exigem conta verificada.
