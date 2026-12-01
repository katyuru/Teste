# 0001 · Engine: Godot 4

- **Data:** 01/12/2026
- **Status:** aceita (o dono seguiu com o navegador como plataforma, P10)

## Contexto
O jogo precisa rodar no navegador primeiro e talvez na Steam depois. O dono não programa: quase todo o código será escrito pelo Claude, que trabalha melhor quando o projeto é texto (código e cenas legíveis).

## Decisão
**Godot 4.7.2**, linguagem **GDScript**, renderizador **Compatibility** (WebGL 2).

## Por quê
- Gratuita e de código aberto (licença MIT): sem royalties e sem surpresas de licença.
- O mesmo projeto exporta para o navegador **e** para Windows, Linux e Mac (Steam).
- Cenas e configurações são arquivos de texto, então o Claude lê e edita quase tudo.
- GDScript é a linguagem com suporte completo na exportação para Web.

## Alternativas consideradas
- **Unity:** mais assets prontos, mas depende muito do editor visual (que o dono não usa) e tem histórico de mudanças de licença.
- **Unreal:** pesada demais para o navegador.
- **Three.js / Babylon.js:** ótimas para web, mas sem caminho simples para a Steam e sem um conjunto completo de ferramentas de jogo.

## Consequências
- O visual se limita ao que o WebGL 2 roda bem: estilo simples, que já é o desejado.
- O multiplayer no navegador usará WebSocket/WebRTC (ver decisão 0004).
