# GDD — Documento de Design do Jogo · v0.1

> Documento **vivo**: muda a cada sprint. Itens marcados **[ABERTO]** ainda não foram decididos (ver `05-perguntas.md`). Nomes marcados *(provisório)* serão trocados quando definirmos a lore.

## 1. Resumo
Ação em 3ª pessoa. O jogador usa um **arnês de ganchos** *(provisório)*: dois ganchos de cabo e um propulsor a gás. Com eles, voa entre árvores colossais, prédios e muralhas, e derruba **gigantes** acertando o **ponto fraco** deles.

O mundo se divide entre a **Ilha murada**, onde a humanidade se protege, e as **Terras Exteriores**, onde os gigantes dominam. Todo mês, os jogadores que mais se destacam concorrem a herdar o poder de um **Colosso** *(provisório)*: um gigante jogável e único no servidor.

O jogo sai em **português e inglês** desde o início (decisão 0007).

## 2. Os ciclos do jogo
| Escala | O que o jogador faz |
|---|---|
| **30 segundos** | Achar o gigante → ancorar os ganchos → ganhar embalo → cortar o ponto fraco → buscar o próximo |
| **5–15 minutos** | Uma missão: limpar uma área, resgatar, escoltar — gerenciando gás e lâminas |
| **Uma sessão** | Treino na cidade → expedição com o esquadrão → defesa num ataque surpresa |
| **Um mês (temporada)** | Subir no ranking → sorteio dos Colossos → a guerra muda de lado |

## 3. Mecânicas

### 3.1 Arnês de ganchos (movimento) — prioridade nº 1
- **Dois ganchos independentes** (esquerdo e direito). Cada um prende em superfícies sólidas dentro do alcance.
- **Cabo:** enquanto preso, o jogador balança como um pêndulo e pode **recolher** o cabo para acelerar em direção ao ponto.
- **Gás:** dá impulso em qualquer direção e ajuda a recolher o cabo. É **limitado** e se recarrega em postos e carroças de suprimento.
- **Embalo:** a velocidade se conserva. O bom jogador quase não toca o chão.
- **Câmera:** 3ª pessoa, com mira que mostra onde cada gancho vai prender.
- **Parâmetros a calibrar no protótipo** (o dono ajusta num painel dentro do jogo): alcance do gancho, força do cabo, velocidade máxima, consumo e força do gás, gravidade, controle no ar.
- **Controles (decisão 0008):** Q e E disparam os ganchos esquerdo e direito (segurar = preso) · mouse mira · botão esquerdo corta · Espaço: gás · Shift: recolher cabos · WASD: direção no chão e no ar.

### 3.2 Combate
- **Lâminas:** o corte só mata no **ponto fraco**. O dano depende da **velocidade** no momento do golpe: é o movimento que mata.
- **Ponto fraco fixo** (P13): sempre no mesmo lugar, em todos os gigantes. O local é decidido na P19; a recomendação é um núcleo brilhante nas costas, entre os ombros, e não a nuca (decisão 0006).
- **Mutilar para controlar:** cortar tornozelos derruba; cortar braços impede agarrões. É a base do jogo em equipe.
- **Desgaste:** as lâminas quebram depois de alguns cortes, e repor faz parte da gestão.
- **Perigo:** ser agarrado é morte quase certa, a menos que um aliado corte a mão a tempo.

### 3.3 Gigantes (inimigos)
| Tipo | Altura | Comportamento |
|---|---|---|
| Pequeno | 4–6 m | Rápido, anda em grupos |
| Médio | 7–10 m | O padrão |
| Grande | 11–15 m | Lento, alcance enorme |
| Anormal | variável | Imprevisível: corre, pula, ignora iscas |

- IA em estados: vagar → perceber → perseguir → atacar/agarrar → atordoado (se mutilado).
- **Arte barata e variada:** todos usam o **mesmo esqueleto humano** com proporções distorcidas (cabeça, braços, barriga), além de variações de cor e textura.
- Lore de fantasia sombria (decisão 0006). Aparência [ABERTO — P20]. Origem e motivação ficam na página de lore escrita pelo dono.

### 3.4 Colossos *(provisório)* — os gigantes herdáveis
- **Quantidade: 5** (P12). Um entra no Alpha e os outros 4 chegam um por temporada.
- Cada Colosso tem **um poder único** (a inventar) e é jogado como um **chefe jogável**: forte, mas caçável.
- **Transformação** com duração e tempo de recarga. Fora dela, o portador luta como humano.
- **Só existe um de cada por servidor.**

### 3.5 Herança: o sorteio mensal (especificação v0)
1. **Elegibilidade:** conta com pelo menos N dias de jogo e M abates válidos na temporada.
2. **Peso:** raiz quadrada dos abates válidos, mais bônus por defesa de eventos e missões, com teto. O retorno decrescente evita que só ganhe quem joga 12 h por dia (ou usa bot).
3. **Validação:** todo abate é conferido pelo servidor, e o topo do ranking é revisado antes do sorteio.
4. **Transparência:** a semente do sorteio é publicada depois, para qualquer um conferir.
5. **Regra das 48 h:** se o portador passar 48 h sem nenhum abate, o Colosso é sorteado de novo.
6. **Portador caçável:** quem derrota o portador ganha peso extra no próximo sorteio. A guerra nasce dos jogadores.
7. **Consolação:** títulos e cosméticos para o topo do ranking.
8. **Nunca à venda:** chance não se compra (decisão 0005).
- [ABERTO]: o que conta como abate na regra das 48 h (gigante? jogador?) e como evitar "abate combinado" entre amigos.

## 4. Mundo
| Região | Papel | Por que é boa para o jogo |
|---|---|---|
| **Ilha murada** (cidade) | Base: treino, quartel, mercado, eventos de defesa | Prédios e muralhas são ótimos pontos de gancho |
| **Terras Exteriores** | Expedições e caça | Florestas de árvores colossais (paraíso dos ganchos) e planícies (perigosas: sem onde prender) |
| **O Império** *(provisório)* | Facção rival, dona dos Colossos | Base para a guerra e o PvP, numa fase posterior |

Tamanho inicial: **1 distrito da cidade + 1 floresta + 1 planície**. O mapa cresce por temporadas.

## 5. Modos
| Modo | Descrição | Fase |
|---|---|---|
| **Treino** | Percursos com cronômetro, alvos de madeira, ranking de tempo | 1–2 |
| **Expedição** | 1 a 4 jogadores saem da muralha, cumprem um objetivo e voltam | 2–3 |
| **Ataque surpresa** | Alarme com ~10 min de aviso; gigantes invadem um distrito; todos defendem | 4 |
| **Missões esporádicas** | Caçar um gigante específico, resgatar, escoltar | 4 |
| **PvP** | Duelos e arenas; depois, guerra entre facções | 5 |

## 6. Personagem e customização
- Criador no estilo *Just Volleyball*: corpo, rosto, olhos, cabelo, cores, roupas e acessórios.
- O visual vira um **código curto compartilhável**, para a comunidade trocar visuais.
- **Sem presets** que imitem personagens de outras obras (decisão 0002).
- Peças de cabelo e roupa: assets prontos (CC0 ou comprados) ou encomendados, já que ninguém do time modela.

## 7. Progressão
- Patentes por mérito, títulos e cosméticos.
- Melhorias do equipamento apenas **laterais**: estilos diferentes, não mais fortes [ABERTO].

## 8. Direção de arte
- 3D estilizado *low poly*, com sombreamento de desenho (*toon*) e contorno. Combina com o navegador e com o criador de personagem.
- **Violência estilizada** (P09): sem sangue; o gigante derrotado se desfaz em vapor ou cinza.
- Referências: Just Volleyball para os personagens (P14). Cenário, gigantes e clima: P21.
- Meta de desempenho: **60 fps no PC do dono**, pelo navegador (ver P03).

## 9. Áudio
- Prioridade: o "som do movimento" (gás, cabo e corte).
- Música épica licenciada ou encomendada. Nada gerado por IA.

## 10. Monetização
Princípios em `00-visao.md`. Detalhes na Fase 5.

## 11. Glossário
| Termo | Significado |
|---|---|
| Gigante | Inimigo comum |
| Colosso *(provisório)* | Gigante herdável e jogável |
| Arnês de ganchos *(provisório)* | O equipamento de movimento |
| Ponto fraco | O único lugar onde o corte mata |
| Ilha murada, Terras Exteriores, Império *(provisórios)* | Regiões do mundo |

## 12. Fora do escopo por enquanto
Mobile · Steam · guerra de facções em grande escala · história com cenas animadas · dublagem.
