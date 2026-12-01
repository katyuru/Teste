# 0004 · O servidor decide o que importa

- **Data:** 01/12/2026
- **Status:** aceita (vale a partir da Fase 3)

## Decisão
Quando houver multiplayer, o **cliente (o jogo no PC do jogador) nunca é autoridade** sobre dano, abates, gás e lâminas, recompensas, ranking e sorteio.
- O movimento é calculado no cliente, para ser responsivo, e **validado** pelo servidor: velocidade máxima, consumo de gás, alcance e ponto de ancoragem do gancho.
- O corte só vale se o servidor confirmar que a lâmina passou pelo ponto fraco naquele instante, com compensação de atraso.
- Abates por hora fora da curva geram alerta, e o topo do ranking é revisado antes do sorteio.

## Consequência já agora (Fase 1)
Separar a **lógica** (regras, física dos ganchos, dano) da **apresentação** (câmera, efeitos, interface), para que a mesma lógica rode depois no servidor, sem tela.
