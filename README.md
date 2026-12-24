# Tobi e os Gambás

Projeto de um jogo 2D de ação e aventura em pixel art, desenvolvido em Godot 4. A direção de gameplay é Metroidvania, com inspiração em Castlevania: Symphony of the Night, mantendo universo e personagens originais.

## Abrir o projeto
1. Instale Godot 4.3 ou superior.
2. Clone ou baixe este repositório.
3. No Godot, importe a pasta do projeto e execute `project.godot`.

## Controles
- A / D ou setas: mover
- Espaço: pular
- Shift: esquivar
- J: atacar
- E: interagir

## Conteúdo implementado no repositório
- Movimento, pulo, esquiva e ataque corpo a corpo.
- Inimigos com perseguição, dano de contato e vida.
- Experiência, níveis, força, defesa e aumento de vida.
- Moedas, inventário básico, arma equipada, coleta e relíquias.
- Habilidade de mobilidade e barreiras de progressão.
- Regiões conectadas: Vila dos Animais, Floresta Sombria, Montanhas Rochosas, Mansão Abandonada, Pântano dos Gambás e Fortaleza Negra.
- Laika oferece missão de patrulha; Meg dá dicas e antecipa a conspiração.
- Cadeia de chefes: Sargento, Capitão, Tenente, Comandante, General e Lorde dos Gambás.
- Chefes possuem padrões próprios, recompensas e registro persistente de derrotas.
- O Lorde derrotado aciona a cena da traição e leva ao Santuário do Exílio.
- Coelho Exilado como chefe final em duas fases, com sigilos de energia, investidas sombrias e aumento de agressividade na segunda fase.
- Desfecho com recompensa, habilidade Passo das Sombras e estado de campanha concluída salvo em `user://tobi_save.cfg`.
- HUD e ponto de salvamento.

## Arte dos chefes
Os seis comandantes gambás e o Coelho Exilado possuem sprites dedicados. A direção de arte e os cenários ainda precisam de refinamento para alcançar o acabamento pixel art desejado; as cenas e scripts atuais são uma base jogável em desenvolvimento, não uma versão final polida.

## Estado do desenvolvimento
A sequência narrativa final e o chefe final foram adicionados ao projeto. Ainda é necessário abrir e executar no Godot 4.3+ para validar sintaxe, colisões, balanceamento, transições e apresentação visual. Não houve validação de runtime neste ambiente.
