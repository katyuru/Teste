# Como trabalhamos

## Rotina de uma sprint (1 semana, segunda a domingo)
| Quando | O quê | Seu tempo |
|---|---|---|
| **Segunda** | Planejamento: eu proponho as metas da semana, você ajusta e aprova | ~15 min |
| **Todo dia** | Eu implemento, valido e publico. Você joga o link e manda feedback | 15–60 min |
| **Domingo** | Revisão (o que ficou pronto?) e retrospectiva (o que melhorar?) | ~20 min |

## Como continuar o trabalho comigo
Abra uma sessão do Claude Code na nuvem com o repositório **katyuru/Teste** e diga, por exemplo:
> "Vamos continuar a Sprint 1."

Eu leio o `CLAUDE.md`, o diário, o roadmap e o backlog, e sigo de onde paramos. Eu **não lembro** de conversas anteriores. Por isso tudo fica registrado aqui no repositório.

## Como testar
1. Abra **https://katyuru.github.io/Teste/** no navegador do PC.
2. Confira a versão no canto da tela (ex.: `v0.0.1 · a1b2c3d · 2026-12-01`).
3. Jogue o que a última entrada do [diário](diario.md) pede para testar.

## Painel do projeto
O dia a dia acontece no painel interativo (claude.ai): você marca tarefas, responde perguntas e manda feedback de teste por lá, e eu leio tudo no começo de cada sessão. O "Recado do Claude", no topo, diz o que mudou e o que testar.

## Como mandar feedback
O melhor caminho é a aba **Feedback de teste** do painel. Se preferir o chat, copie, preencha e cole:
```
Versão:
O que eu fiz:
O que eu esperava:
O que aconteceu:
Diversão (1 a 5):
FPS (aparece no canto):
```
Print ou vídeo curto ajudam muito.

## Definição de Pronto
Uma tarefa só está pronta quando:
1. A validação automática passou: o projeto abre e roda sem erros.
2. A versão web foi gerada, publicada e testada num navegador automatizado.
3. O diário diz o que mudou e o que você deve testar.

## Git
- Cada versão publicada fica no histórico. Se algo quebrar, voltamos para a anterior.
- Se a validação automática falhar, nada é publicado: o link continua com a última versão boa.
- Fluxo (resposta da P07): eu publico direto na `main` depois que a validação automática passa. Você só joga o link.
- Ao fim de cada fase, marcamos uma versão (tag), por exemplo `fase-1`.

## Uso do plano do Claude
- O limite é compartilhado entre o chat e o Claude Code.
- Se o limite acabar no meio de uma tarefa, eu paro num ponto estável e anoto no diário onde parei.
