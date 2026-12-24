# Tobi e os Gambás

Projeto de um jogo 2D de ação e aventura em pixel art, desenvolvido em Godot 4. A direção de gameplay é Metroidvania, com inspiração em Castlevania: Symphony of the Night, mantendo universo e personagens originais.

## Abrir o projeto
1. Instale Godot 4.3 ou superior.
2. Clone ou baixe este repositório.
3. No Godot, importe a pasta do projeto e execute `project.godot`.

## Controles atuais
- A / D ou setas: mover
- Espaço: pular
- Shift: esquivar
- J: atacar
- E: interagir com pontos de salvamento

## Sistemas já implementados
- Movimento, pulo, esquiva e ataque corpo a corpo.
- Inimigo com perseguição, dano de contato e vida.
- Experiência, níveis, força, defesa e aumento de vida.
- Moedas, inventário básico e arma equipada.
- Coleta de moedas, cura, experiência e relíquias.
- Habilidade de mobilidade que remove uma barreira antiga.
- Áreas conectadas: Vila dos Animais, Floresta Sombria, Montanhas Rochosas, Mansão Abandonada, Pântano dos Gambás e Fortaleza Negra, com transições e acesso progressivo.
- NPC Laika com diálogo, missão de patrulha, objetivos de combate e recompensa.
- Chefes da Floresta Sombria: Sargento Gambá (mini-chefe com defesa, golpe telegrafado e recuperação) e Capitão Gambá (investida, recuperação e recompensas próprias).
- Tenente Gambá nas Montanhas Rochosas, com salto de ataque, impacto em área, janela de recuperação e recompensa exclusiva.
- Comandante Gambá na Mansão, com golpe de varredura e investidas.
- General Gambá no Pântano, com explosão de esporos e investida venenosa.
- Lorde dos Gambás na Fortaleza Negra, com combo de ataques e golpe de impacto em área.
- Comandante Gambá na Mansão Abandonada, com golpe de varredura, investida e defesa reforçada.
- Meg como conselheira na entrada da Mansão, com dicas de combate e pistas sobre o coelho exilado.
- Nova região com arquitetura gótica, sentinelas e saída selada para o Pântano dos Gambás.
- Patentes de chefes registradas no progresso salvo; derrotas do Sargento e do Capitão atualizam a hierarquia.
- Rastreamento de missão na HUD e persistência do progresso no arquivo de salvamento.
- HUD com vida, experiência, nível, moedas e arma.
- Ponto de salvamento com recuperação de vida e arquivo local.
- Estado persistente salvo em `user://tobi_save.cfg`.

## Identidade visual dos chefes
- Sargento, Capitão, Tenente, Comandante, General e Lorde agora possuem sprites próprios com armaduras, insígnias, paletas e silhuetas distintas.
- Os quatro primeiros sprites foram conectados às respectivas cenas de chefe; General e Lorde também possuem arte exclusiva.

## Estado do desenvolvimento
Esta é uma versão de desenvolvimento. O mapa, arte final, animações, conteúdo das regiões, chefes, missões, lojas e balanceamento ainda precisam ser construídos e integrados. O projeto ainda precisa ser aberto e validado no editor/runtime do Godot.


## Hierarquia dos chefes e arco principal
- Chefes organizados por patentes crescentes na cadeia de comando dos gambás.
- Registro persistente de chefes derrotados no salvamento.
- Codex de patentes em `scripts/boss_codex.gd`.
- O Lorde dos Gambás é o antagonista aparente; o verdadeiro manipulador é um coelho exilado da Vila dos Coelhos, que usa os gambás para executar sua vingança e trai o Lorde na reta final.
- Documento narrativo: `docs/arco_da_traicao.md`.

A hierarquia e o arco narrativo estão definidos, mas os chefes posteriores e a revelação final ainda não foram implementados como fases jogáveis.


### Novo conteúdo da Floresta Sombria
- Sargento Gambá integrado antes do Capitão Gambá, com padrão de combate próprio: aproximação, preparação defensiva, golpe de avanço e recuperação.
- Recompensas do Sargento: experiência, moedas, distintivo e desbloqueio registrado.
- O Sargento é o primeiro chefe da cadeia de patentes; o Capitão permanece como o próximo confronto da região.


### Montanhas Rochosas
- Nova região conectada à Floresta Sombria. A passagem só abre depois da derrota do Capitão Gambá.
- Cenário próprio de cordilheiras, picos nevados e pinheiros em camadas.
- Dois inimigos de patrulha e o chefe Tenente Gambá.
- O Tenente usa um salto telegrafado seguido de impacto em área, com janela de recuperação para contra-ataque.
- Derrotá-lo registra a patente, concede experiência, moedas, medalha e desbloqueia a habilidade Mountain Breaker.
