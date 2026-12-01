# Projeto Muralha *(codinome)*

Jogo de ação 3D online, leve e focado em mecânica: você voa entre árvores colossais e muralhas usando um arnês de ganchos e propulsão a gás, e derruba gigantes acertando o ponto fraco deles — sozinho, em esquadrão ou contra outros jogadores.

Mundo, nomes, personagens e história são **100% originais** (ver [decisão 0002](docs/decisoes/0002-ip-original.md)).

> **Status:** Fase 0 · Pré-produção — Sprint 0 (01–06/dez/2026). Veja o [roadmap](docs/02-roadmap.md).

## ▶️ Jogar a versão mais recente

**https://katyuru.github.io/Teste/** — no navegador do PC (Chrome, Edge ou Firefox), com teclado e mouse.

Cada atualização na branch `main` gera e publica uma nova versão automaticamente (leva alguns minutos). O número da versão aparece no canto da tela: use-o ao mandar feedback.

## ✅ Painel do projeto

O andamento do dia a dia (fases, tarefas, perguntas e feedback de teste) fica num painel interativo no claude.ai, visível só para o dono do projeto. O código dele está em [`painel/`](painel/).

## 📚 Documentos

| Documento | Para quê |
|---|---|
| [Visão do projeto](docs/00-visao.md) | O que o jogo é, para quem, e o que ele **não** é |
| [GDD — design do jogo](docs/01-gdd.md) | Como o jogo funciona (documento vivo) |
| [Roadmap](docs/02-roadmap.md) | Fases, portões de decisão e datas |
| [Backlog](docs/03-backlog.md) | O que vamos fazer, em ordem de prioridade |
| [Riscos](docs/04-riscos.md) | O que pode dar errado e como nos protegemos |
| [Perguntas em aberto](docs/05-perguntas.md) | Decisões que dependem do dono do projeto |
| [Como trabalhamos](docs/06-como-trabalhamos.md) | Rotina, sprints, testes e feedback |
| [Diário de bordo](docs/diario.md) | O que foi feito, dia a dia |
| [Decisões](docs/decisoes/) | Registro das decisões importantes e seus motivos |

## 🗂️ Estrutura

```
game/       projeto Godot (o jogo)
docs/       planejamento, design e decisões
tools/      scripts de apoio (instalação, validação, exportação, testes)
.github/    validação e publicação automáticas da versão web
```

## 🛠️ Tecnologia

Godot 4.7.2 (GDScript) · exportação Web (WebGL 2) · GitHub Actions + GitHub Pages.
