# Plano de desenvolvimento — marco de 80%

Este documento separa sistemas implementados de acabamento efetivamente validado. A meta de 80% é um marco de versão jogável avançada, não a declaração de que o jogo já alcançou o acabamento final de Castlevania: Symphony of the Night.

## Base funcional já construída

- [x] Estrutura Metroidvania e regiões principais de Valdora.
- [x] Cadeia de sete chefes e progressão de habilidades/recompensas.
- [x] Inventário, armas, armaduras, relíquias, XP, moedas e magia.
- [x] Missão de Laika, arena secreta de Gagongo e recorde de ondas.
- [x] Salvamento com validação, versionamento e proteção contra sobrescrita incompatível.
- [x] Combate com combo, esquiva, magia, telegráficos e feedback de impacto. Diferenciar o impacto confirmado por arma: espada (marfim), chicote (verde), machado (âmbar, maior massa visual) e adagas (violeta, menor perfil); finalizadores ampliam o efeito. O efeito é transitório e puramente visual, sem alterar dano, colisões ou deslocar chefes. Tornar explícita e testável a janela ativa do golpe do Tobi: antecipação e recuperação não causam dano, apenas o intervalo central da animação consulta colisões.
- [x] Mapa ilustrado com regiões, exploração e marcadores de chefes.
- [x] Teste headless de integridade e carregamento das oito cenas de campanha.
- [x] Checkpoint persistente: região e posição do último santuário, retomada de sessão e retorno após derrota, preservando posições de chegada dos portais.
- [x] Diário de pausa com controles, equipamento, habilidades, missão e progresso dos chefes.
- [x] Suporte inicial a gamepad: analógico esquerdo, botões de salto/esquiva/ataque/interação, magia, troca de arma e pausa.
- [x] Câmera com antecipação suave na direção de movimento e leitura vertical de saltos/descidas.
- [x] Refinar a antecipação da câmera para combinar direção de Tobi com o momentum horizontal real, prever subida/queda e limitar o deslocamento em dash ou reversões; adicionar regressões para direção, leitura vertical e limites de segurança.
- [x] Arena de Gagongo com recorde pessoal visível, intervalo de ondas e bônus de marco.

## Trabalho necessário para chegar a 80%

### 1. Protagonista e animação
- [x] Integrar a arte oficial aprovada do Tobi no diário de pausa, com recorte transparente otimizado e proporção preservada.
- [ ] Criar spritesheets consistentes a partir do Tobi aprovado (coelho Lionhead, pelagem clara volumosa, marcas castanho-acinzentadas e capa vinho).
- [x] Refinar poses procedurais direcionais de corrida, salto, queda, esquiva, ataque e dano sem alterar a colisão do personagem.
- [x] Separar caminhada e corrida por velocidade e adicionar pulsos de transição de baixa amplitude para aceleração, salto, queda e aterrissagem; regressões cobrem as deformações de cada mudança de estado sem alterar a colisão. As animações quadro a quadro continuam pendentes.
- [x] Refinar a leitura de movimento com inclinação/shear direcional sutil por estado (idle, caminhada, corrida, salto, queda, esquiva, ataque e dano), preservando a textura, o pivô e a colisão; regressões verificam intensidade e inversão conforme a direção.
- [ ] Implementar ciclos reais quadro a quadro: idle, caminhada, corrida, salto, queda, esquiva, dano, ataques e derrota.
- [ ] Validar pivô, escala, colisão e leitura da silhueta em movimento.

### 2. Vila dos Animais — elenco e interação
- [x] Criar sprites pixel-art individuais para Huskar, Bolota, Amarelinha e Branquinha, preservando silhuetas e paletas próprias.
- [x] Integrar Huskar, Bolota, Amarelinha, Branquinha, Laika e Meg como NPCs na cena principal da Vila.
- [x] Separar diálogo de moradores comuns da lógica de missão da Laika, evitando que todos compartilhem o mesmo estado de quest.
- [x] Adicionar segredo de exploração na Vila: esconderijo sob raízes antigas, acessível após desbloquear dash, interação contextual e recompensa única de 45 moedas + 55 XP com salvamento persistente.
- [x] Integrar progresso de exploração ao mapa: contagem de regiões visitadas e chefes derrotados, com registro de segredos descobertos sem revelar sua localização antes da descoberta.
- [x] Transformar Huskar em ferreiro funcional: oferta da Lâmina da Vila por 85 moedas, compra validada pelo saldo e equipamento automático.
- [x] Transformar Bolota em comerciante funcional: Colete do Patrulheiro por 120 moedas, validação de saldo, registro no inventário e equipamento automático.
- [x] Refinar sprites de Laika e Meg para a mesma escala/densidade dos novos moradores.
- [ ] Criar animações quadro a quadro e retratos de diálogo para os seis NPCs.
- [x] Adicionar animação procedural sutil de idle (flutuação/respiração) e caixa de diálogo com moldura dourada e painel escuro para os moradores, incluindo Meg.\n- [x] Adicionar indicação persistente de interação por proximidade, removida ao sair do alcance, incluindo Meg.
- [x] Preservar a escala-base dos sprites durante a respiração procedural e adicionar verificações de regressão para os seis moradores e Meg.

### 3. Cenários e identidade das regiões
- [x] Integrar uma camada arquitetônica de média distância nas sete regiões, com fachadas, telhados, janelas, copas monumentais, picos, palafitas, torres e arcos próprios; filtragem nearest e testes de recurso/associação por cena.
- [x] Criar e integrar um atlas de pisos pixel-art artesanal (32×24 por bioma) para as sete regiões, com filtragem nearest e leitura de material própria; testes verificam o recurso e a integração.
- [x] Integrar detalhes de primeiro plano em pixel art para as sete regiões (vegetação, rochas, ruínas, juncos, tijolos e cristais), sem cobrir a área principal de combate; testes verificam os sete temas.
- [x] Adicionar atlas modular de paredes/face lateral (32×32 por bioma) e integrar a renderização das sete regiões com filtragem nearest; testes verificam o recurso.
- [x] Ativar os acentos de material regionais já definidos no renderer do piso, aplicando marcas de madeira, raízes, neve, rachaduras, turfa, basalto e runas sobre cada módulo superior; teste de integridade verifica a chamada no fluxo de desenho.
- [x] Variar deterministicamente as faces laterais dos pisos por região (juntas, raízes, fissuras, veios minerais, turfa, blocos e glifos), reduzindo a repetição do atlas sem ruído animado; teste de integridade verifica o renderer.
- [x] Introduzir uma subida escalonada nas Montanhas Rochosas (patamar e degrau de crista) que conduz à plataforma secreta, preservando o selo de Salto Duplo como requisito de progressão; cobrir nós, posições e colisões com testes automatizados.
- [x] Ajustar os três patamares da rota para colisão unidirecional com margem de tolerância, permitindo saltos ascendentes sem prender Tobi na face inferior; adicionar regressão para o comportamento das colisões.
- [x] Alinhar a barreira do Salto Duplo à superfície da plataforma secreta e verificar sua posição/colisão nos testes de integridade.
- [x] Dar às plataformas elevadas silhuetas de rocha estratificada e veios minerais próprios, preservando a superfície de colisão e verificando os detalhes no teste de cena.
- [x] Criar um afloramento secreto acima da crista, alcançável com Salto Duplo, com cache de 95 moedas + 110 XP salvo como descoberta única; validar geometria, requisito e persistência. A colisão do novo patamar também é coberta pela regressão de plataformas unidirecionais.
- [x] Esconder um cache na galeria da Mansão, próximo ao espelho rachado, acessível com Salto Duplo e recompensando 130 moedas + 150 XP; registrar descoberta única no save e validar cena, colisão, requisito e recompensa.
- [x] Abrir um arquivo secreto pós-Comandante atrás do retrato coberto, exigindo o Selo da Mansão; criar sala própria com retorno, pista narrativa sobre o coelho exilado e cache persistente de 180 moedas + 220 XP, com regressões de progressão e integração. A entrada recebe um sigilo de pedra discreto que pulsa em azul após a liberação.
- [x] Integrar o patamar celeste à formação montanhosa com rocha de sustentação, faceta e veio mineral em camada posterior; adicionar regressão para garantir que o suporte permaneça decorativo e não altere a colisão/plataforma.
- [x] Estender a base visual do afloramento até a borda da crista inferior, eliminando a fresta aparente entre as formações; cobrir o alcance da rocha com uma verificação geométrica.
- [x] Criar pistas ambientais de quartzo em três alturas da subida, conduzindo visualmente do primeiro patamar à crista e ao afloramento celeste sem alterar colisões; adicionar regressão para posições, função de desenho e brilho.
- [x] Corrigir a composição de camadas das Montanhas: remover o retângulo opaco que ocultava o céu regional e posicionar as silhuetas atrás da arquitetura, dos marcos, da iluminação e do piso; adicionar regressão para a ordem visual.
- [x] Validar matematicamente a cadeia de plataformas das Montanhas contra a largura real de colisão de Tobi e o alcance do salto simples/duplo, verificando lacunas horizontais e altura dos degraus.
- [x] Tornar a regressão da rota tolerante a nós de plataforma ausentes, registrando a falha sem interromper prematuramente a suíte.
- [x] Acrescentar dois focos frios de luz ambiental nos patamares superiores, reforçando a leitura de profundidade e a descoberta do afloramento sem iluminar excessivamente a rota; verificar os pontos de luz em regressão.
- [x] Criar atlas pixel-art modular de superfícies elevadas com variações visuais para os sete biomas e renderer reutilizável com filtragem nearest; integrar nas quatro plataformas da rota das Montanhas sem alterar colisões, mantendo veios minerais como detalhes superiores e cobrindo a integração com testes.
- [x] Reutilizar o atlas de superfícies elevadas também na Galeria Secreta da Mansão, com paleta de pedra rachada, colisão preservada e friso antigo mantido como acabamento superior; testes cobrem integração e camadas.
- [x] Refinar as superfícies elevadas com arremates laterais por bioma, filete superior de luz e sombra inferior em camadas; regressão verifica os recursos do renderer.
- [x] Criar renderer modular de escadaria arquitetônica com paletas dos sete biomas e integração decorativa na Mansão; manter colisões de gameplay independentes e cobrir recurso/associação por regressão.
- [x] Criar moldura gótica modular com arco, colunas, frisos e paletas regionais; enquadrar a entrada da Galeria Secreta da Mansão sem alterar colisões e cobrir a integração por regressão.
- [x] Integrar dois focos de luz âmbar nas laterais do arco da Galeria Secreta, com pulsação ambiental regional e regressão dos pontos de ancoragem.
- [x] Adicionar camada arquitetônica intermediária à Mansão com quatro vãos murais, janelas profundas, pilastras e frisos; manter o renderer atrás dos atores e sem colisões, com testes de integração.
- [x] Refinar a fachada intermediária da Mansão com contrafortes salientes, capitéis, bases e cornijas segmentadas; manter a composição decorativa sem colisões e cobrir os novos elementos por regressão.
- [x] Unificar os vãos da fachada com alvenaria de fundo e juntas discretas de pedra, evitando a leitura de painéis soltos; adicionar cobertura de regressão do renderer.
- [x] Animar a chama do lustre e das arandelas da Mansão com oscilação individual e halos âmbar localizados, preservando a leitura do combate; adicionar regressão dos pontos de luz e do flicker.
- [x] Acrescentar pistas narrativas ambientais à biblioteca: retratos familiares parcialmente apagados, um retrato coberto com silhueta de orelhas longas, tomos caídos e espelho rachado; cobrir recursos e posições por regressão, sem adicionar colisões.
- [ ] Expandir o conjunto modular para encontros de geometria; revisar repetição visual em gameplay.
- [x] Criar a primeira construção explorável da Vila: oficina do Huskar com interior próprio, forja animada, estantes, piso de pedra/madeira, HUD e portal de retorno preservando a posição do jogador.
- [x] Levar Huskar para dentro da oficina, mantendo a loja funcional no ambiente explorável; o jogador pode entrar, conversar e comprar a Lâmina da Vila sem depender do NPC externo.
- [x] Integrar a fachada da oficina à arquitetura da Vila, com letreiro e porta alinhada ao portal; exigir interação consciente (E) para entrar e sair, com indicação contextual e testes de regressão.
- [x] Transformar a forja em estação funcional de restauração: por 30 moedas, recupera até 35 pontos de vida, sem cobrar quando Tobi já está com a vida cheia; feedback contextual e cobertura de regressão.
- [x] Adicionar tempero persistente de armas na forja: até 3 níveis, +3 de dano por nível e custos crescentes (60/105/150 moedas); progresso validado no save e dano aplicado ao cálculo real de combate.
- [x] Refinar o interior da oficina com alvenaria em blocos, vigas, prateleiras, armas, chaminé, carvão, bigorna, martelo, tenazes e núcleo de brasas animado.
- [x] Integrar silhuetas de fundo específicas para Vila, Floresta, Montanhas, Mansão, Pântano, Fortaleza e Santuário, com paletas e camadas próprias; adicionar testes de associação por região.
- [x] Refinar o piso das sete regiões com módulos de 32 px alinhados à grade, bordas em camadas e marcas de material por bioma; integração coberta por verificações automatizadas. Ainda é desenho procedural, não tileset final em spritesheet.
- [x] Adicionar marcos decorativos próprios para as sete regiões (cercas e lanternas, árvores e fungos, rochas, colunas e vitrais, juncos, ameias e estandartes, obeliscos e runas), com verificações automatizadas de integração.
- [x] Adicionar partículas ambientais animadas e discretas, com cor, direção e velocidade próprias para cada região; integração coberta por verificações de cena.
- [x] Integrar acentos de luz ambiental pulsante e paleta específica nas sete regiões, atrás dos personagens; associação coberta por verificações de cena.
- [ ] Evoluir a iluminação procedural para fontes de luz com textura, sombras e integração visual em pixel art.
- [ ] Revisar plataformas, colisões, rotas alternativas e salas secretas.

### 4. Combate e chefes
- [x] Isolar e cobrir com testes automatizados o cálculo de dano, progressão do combo, janela de encadeamento e buffer de entrada, perfis de hitbox por arma e janela direcional/vertical dos ataques inimigos.
- [x] Adicionar slots persistentes de luvas e botas, com quatro opções por categoria, equipamento inicial, salvamento/migração para versão 7, troca rápida por T/Y e bônus funcionais: luvas afetam força e velocidade de ataque; botas afetam defesa, velocidade de movimento e altura do salto. Bolota também vende o conjunto do Patrulheiro: luvas por 90 moedas e botas por 95 moedas, com compra, registro no inventário e equipamento automático.
- [x] Criar catálogo persistente de três escudos (Broquel da Vila, Escudo do Patrulheiro e Escudo da Fortaleza), com janelas de parry, mitigação e resistência distintas; o Broquel é o equipamento inicial e versões antigas do save são migradas para a versão 6. O comando de aparo está mapeado para L no teclado e gatilho esquerdo no gamepad; os outros dois escudos já estão no catálogo, mas ainda precisam de distribuição por lojas/recompensas e integração de seleção na interface.
- [x] Implementar janela ativa de parry, bloqueio direcional com gasto de resistência, regeneração gradual, impacto visual dourado e reação de stagger em inimigos comuns; classificar golpes comuns como aparáveis e golpes pesados dos guardas como aparáveis com maior custo. Ataques devastadores e especiais permanecem não aparáveis na tabela de classificação; integração dos chefes e projéteis especiais continua pendente.
- [ ] Testar manualmente alcance, recuperação, telegráficos e janelas de invulnerabilidade.
- [x] Aplicar o dano temperado da arma equipada diretamente no cálculo de ataque, sem alterar alcance, velocidade ou hitboxes.
- [x] Preservar e verificar automaticamente os arquétipos distintos dos sete chefes e suas fases. Refinar o Capitão com investida de distância comprometida e limite de avanço claramente telegráfico; dar ao Comandante guarda direcional que reduz dano frontal e recompensa flanqueamento, com arco defensivo visível. Regressões cobrem trajetória, limite, cálculo de dano e leitura visual. Dar ao General Gambá três zonas de esporos tóxicos posicionadas pela localização prevista do jogador, telegráficas antes da detonação, com dano apenas dentro das faixas e limpeza após o ataque; regressões cobrem marcação, renderização e colisão lógica. Completar o códice em ordem de campanha, incluindo o Coelho Exilado como sétimo e último alvo, exibir o próximo chefe/região no diário de pausa e reforçar a segunda fase do Lorde dos Gambás com ciclo próprio de finta, investida rápida, combo e impacto após metade da vida, com telegráficos visuais e janela de recuperação.
- [x] Adicionar barra de chefe na HUD, com identificação nominal e vida dinâmica para os sete confrontos.
- [ ] Testar manualmente telegráficos, recuperação e janelas de invulnerabilidade dos sete chefes.
- [x] Expandir os inimigos comuns com gambá batedor à distância e guarda blindado com defesa frontal/vulnerabilidade traseira; adicionar testes automatizados de comportamento e recursos.
- [x] Redesenhar Sargento, Capitão, Tenente, Comandante, General e Lorde dos Gambás com silhuetas, paletas e equipamentos próprios, animação procedural de estados e telegráficos visuais.
- [x] Redesenhar o Coelho Exilado como antagonista final e integrar animação procedural, leitura visual das duas fases e telegráficos de sigilo/avanço sombrio; adicionar verificações automatizadas de recursos e estados.

### 5. Som e apresentação
- [ ] Adicionar efeitos sonoros de movimento, armas, magia, dano, coleta e interface.
- [ ] Criar identidade musical por região e encontros de chefe.
- [ ] Refinar transições, telas de pausa, vitória/derrota e feedback de interação.

### 6. Validação de versão jogável
- [ ] Executar uma campanha completa no Godot 4.3+.
- [ ] Testar todas as transições, progressão, segredos, chefes e saves em execução real.
- [ ] Ajustar dificuldade, recompensas, ritmo de exploração e desempenho.
- [ ] Fazer revisão visual comparativa com SOTN sem perder a identidade de Tobi e Valdora.

## Critério para declarar 80%

O marco só será declarado quando os sistemas principais estiverem integrados, as animações essenciais e a direção visual das regiões tiverem uma passagem consistente, o combate tiver sido revisado e a campanha puder ser percorrida com validação automatizada e teste manual no Godot. CI headless, isoladamente, não substitui o teste manual.
- [x] Aplicar hit-stop local de 0,04 s aos inimigos comuns e 0,055 s aos guardas após dano confirmado, sem congelamento global; regressão cobre a duração específica por arquétipo.
- [x] Diferenciar visualmente os golpes de espada, chicote, machado e adagas com perfis próprios de alcance, abertura e espessura; sincronizar a intensidade do rastro com a janela ativa de dano e cobrir os perfis com regressões automatizadas. Os ciclos quadro a quadro do protagonista continuam pendentes.
- [x] Renderizar o segundo rastro dos perfis de chicote e adagas (antes o perfil já declarava dois rastros, mas a camada secundária não era desenhada); manter menor opacidade e raio para preservar a leitura do golpe principal.
