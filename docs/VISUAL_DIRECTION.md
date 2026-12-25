# Direção visual — Tobi e os Gambás

## Princípio de arte
A referência de qualidade é o retrato aprovado do Tobi: pixel art de fantasia 16/32-bit com silhueta limpa, volume de pelagem, clusters de pixels intencionais, luz e sombra legíveis e materiais distintos. A inspiração em Castlevania: Symphony of the Night orienta atmosfera, composição e riqueza de cenário; não autoriza copiar personagens, mapas ou identidade visual.

## Regras de consistência
- Personagens jogáveis e inimigos devem compartilhar escala de pixel, densidade de detalhe, contraste e acabamento.
- Silhueta e animação devem comunicar função de combate antes da leitura de detalhes.
- Não usar modulação escura global que apague o trabalho de cor da arte-base.
- Efeitos de ataque devem ter antecipação, janela ativa e recuperação visualmente separáveis.
- Cenários devem ter plano de fundo, plano jogável e primeiro plano, sem sacrificar a leitura das plataformas.
- Ornamentos e partículas nunca podem competir com Tobi, inimigos ou perigos.

## Tobi — identidade bloqueada
Coelho macho Lionhead, pequeno e robusto, juba branca/creme volumosa, marcas castanho-acinzentadas na cabeça e orelhas, olhos escuros, capa vinho, cinto de couro com detalhes dourados, espada e botas. Não redesenhar a identidade aprovada para encaixá-la em assets genéricos.

## Gambá brasileiro — linguagem de forma
O inimigo comum deve ser reconhecível como gambá brasileiro, não rato ou doninha humanoide: corpo baixo e alongado, focinho pontudo, orelhas rosadas, máscara clara, faixa dorsal clara e cauda nua comprida. Armaduras e roupas devem acompanhar a anatomia quadrúpede/semiereta sem ocultar a espécie.

### Classes de combate
- Batedor: leve, mantém distância e anuncia disparo venenoso com linha verde. (implementado na Floresta Sombria)\n- Escudeiro: gambá blindado, mais resistente, avanço lento, defesa frontal reduz dano e possui antecipação de golpe mais longa. (implementado na Floresta Sombria)
- Bruto: curto alcance, avanço pesado e recuperação longa.
- Atirador: projétil com trajetória e tempo de reação claros.
- Escudeiro: defesa frontal e abertura após bloqueio.
- Assassino: mobilidade alta, investida e reposicionamento.

As classes acima são uma direção de expansão; só marcar como implementadas quando cada uma tiver arte, comportamento e testes próprios.

## Chefes
Cada patente precisa de escala, postura, equipamento e linguagem de ataque próprios. A hierarquia de dificuldade é preservada: Sargento, Capitão, Tenente, Comandante, General, Lorde dos Gambás e Coelho Exilado. O antagonista final é um coelho e deve contrastar com os gambás, sem parecer mais uma variante deles.

## Paleta por região
- Vila dos Animais: âmbar, madeira, verde musgo e luz acolhedora.
- Floresta Sombria: azul-petróleo, verde profundo, névoa e pontos bioluminescentes.
- Montanhas Rochosas: ardósia, cinza frio, gelo e ocre mineral.
- Mansão Abandonada: índigo, ameixa, vinho, dourado envelhecido e luz de vela.
- Pântano dos Gambás: oliva, turquesa sujo, terra escura e veneno verde ácido usado com moderação.
- Fortaleza Negra: carvão, aço, vermelho escuro e luz ritual.
- Santuário do Exílio: violeta, prata fria e contrastes mágicos.
- Floresta Gagongo: verdes vivos, dourado quente e formas orgânicas, mantendo leitura de área secreta.

## Padrão de qualidade para cada sala
1. Silhueta e rota principal legíveis em escala de gameplay.
2. Um foco visual dominante e no máximo alguns focos secundários.
3. Profundidade em pelo menos três planos quando a composição permitir.
4. Luz local coerente com a fonte (vela, lua, fungo, magia).
5. Plataformas, inimigos, projéteis e interações distinguíveis do fundo.
6. Nenhum elemento decorativo pode esconder hitbox ou telegráfico.

## Estado de implementação
Este documento define direção e critérios, não certifica que todos os assets, animações, cenários ou sons já existam. A validação continua dependente do Godot 4.3, dos testes automatizados e de uma passagem manual de gameplay.
