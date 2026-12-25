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
- K: disparar magia (consome MP)
- Q: trocar arma
- E: interagir
- M: abrir/fechar o mapa de Valdora

## Conteúdo implementado no repositório
- Movimento, pulo, esquiva e ataque corpo a corpo, com feedback visual procedural de corrida, salto, golpe, esquiva e dano.
- Tremor de câmera determinístico e amortecido para aterrissagens e dano, com intensidade e duração distintas e retorno suave ao enquadramento.
- Esquiva com aceleração suavizada por curva temporal e direção travada durante o movimento, evitando inversões bruscas no meio da evasão.
- Inimigos com perseguição, dano de contato e vida.
- Experiência, níveis, força, defesa e aumento de vida.
- Moedas, inventário básico, arma equipada, coleta e relíquias.
- Habilidade de mobilidade e barreiras de progressão.
- Mapa de Valdora com regiões, registro automático das áreas visitadas e acompanhamento dos chefes derrotados.
- Progresso do mapa persistido no arquivo de salvamento.
- Regiões conectadas: Vila dos Animais, Floresta Sombria, Montanhas Rochosas, Mansão Abandonada, Pântano dos Gambás e Fortaleza Negra.
- Floresta Gagongo, área secreta acessada por interação com um marco escondido após desbloquear Investida; arena de sobrevivência infinita contra macacos duelistas.
- Cenário exclusivo de Gagongo em SVG pixelado, sprites de macacos, acessórios individuais, placas com nomes, barras de vida e animação ociosa, deslocamento animado, reação ao dano e animação curta de derrota.
- Onze rivais macacos com aparências, velocidades, resistência e estilos diferentes: Rafa, Andrey, Gabriel, Well, Champola, Ed, Somz, Niquinho, Bida, Ló e KK.
- Hordas progressivamente mais numerosas e fortes; bônus a cada cinco ondas e recorde pessoal salvo.
- Laika oferece missão de patrulha; Meg dá dicas e antecipa a conspiração.
- Cadeia de chefes: Sargento, Capitão, Tenente, Comandante, General e Lorde dos Gambás.
- O Lorde derrotado aciona a cena da traição e leva ao Santuário do Exílio.
- Coelho Exilado como chefe final em duas fases.
- Desfecho com recompensa, habilidade Passo das Sombras e estado de campanha concluída salvo em `user://tobi_save.cfg`.

## Floresta Gagongo
A entrada fica escondida na Floresta Sombria e exige a habilidade Investida. Os macacos são rivais amigáveis: o objetivo é sobreviver ao máximo de ondas, sem transformar os habitantes em vilões. Cada onda aumenta a pressão; a cada cinco ondas há bônus de experiência e moedas. O melhor número de onda fica registrado no save e aparece no mapa.

## Direção visual — revisão SOTN
- A Vila dos Animais, Floresta Sombria, Montanhas Rochosas, Pântano dos Gambás, Mansão Abandonada, Fortaleza Negra e Santuário do Exílio receberam uma revisão de cenário inspirada na leitura visual de Castlevania: Symphony of the Night: fachadas de madeira, vegetação em camadas, montanhas, árvores retorcidas, paredes de pedra em blocos, estantes, vitrais, estandartes, pisos modulares e iluminação atmosférica.
- Os elementos são desenhados em coordenadas alinhadas a uma grade visual para preservar a leitura de pixel art; cada região mantém sua própria paleta e identidade.
- Esta revisão substitui os fundos geométricos provisórios das regiões principais. Ainda é uma primeira passagem de cenário feita por código, não substitui tilesets e spritesheets finais desenhados quadro a quadro.

## Arte e estado do desenvolvimento
Os chefes possuem sprites dedicados. A direção de arte e os cenários ainda precisam de refinamento para alcançar o acabamento pixel art desejado; as cenas e scripts atuais são uma base em desenvolvimento, não uma versão final polida.
A sequência narrativa final, o mapa e a arena secreta foram adicionados ao projeto. Foi feita revisão estática dos arquivos de Gagongo, referências de recursos e contagem de recursos das cenas alteradas. O protagonista agora recebe feedback visual procedural de movimento e combate; os rivais de Gagongo também têm movimento, reação ao dano e desaparecimento animado ao serem derrotados. O ambiente desta etapa não possui o executável Godot; portanto, sintaxe carregada pelo engine, colisões em execução, balanceamento e apresentação visual ainda precisam ser confirmados ao abrir o projeto no Godot 4.3+.


## Revisão de qualidade — biblioteca e combate
- A Mansão Abandonada recebeu uma nova passagem de cenário: janelas ogivais com vitrais, colunas com capitéis e bases, frisos, quadros, estantes com lombadas variadas, lustre, arandelas, mesa, poltrona, tapete ornamental, primeiro plano e partículas de poeira animadas.
- O protagonista recebeu melhorias de resposta de controle: buffer de pulo, tolerância curta ao sair de plataformas (coyote time), salto variável ao soltar o botão e buffer de ataque.
- O combate agora encadeia uma sequência de três golpes, com alcance e dano crescentes no golpe final e efeito visual distinto.
- Esta etapa altera arquivos do projeto, mas ainda precisa de execução e inspeção no Godot 4.3+ para validar a apresentação, o carregamento e o balanceamento. Não representa a conclusão do acabamento visual ou da jogabilidade.

## Segunda etapa de reconstrução — protagonista, inimigos e HUD
- Tobi recebeu uma nova arte original em SVG com resolução interna maior, manchas e pelagem mais definidas, capa vinho em camadas, cinto, botas e espada; a escala na cena foi ajustada para preservar a proporção de jogo.
- Gambás comuns agora usam estados de patrulha, perseguição, preparação de ataque, golpe e recuperação. O ataque é anunciado antes de acertar, permitindo leitura e esquiva; os inimigos também recebem reação de dano e recuo.
- HUD recebeu barras de vida e experiência com molduras e cores temáticas, além de sombras nos textos.
- HUD agora exibe valores numéricos de vida, experiência e magia diretamente sobre as barras, facilitando a leitura dos recursos durante o combate e a exploração.
- As mudanças foram publicadas, mas não foram executadas no Godot nesta sessão. É necessário validar scripts, escalas, colisões e sensação de combate no runtime antes de aprovar esta etapa.

## Reconstrução visual — Vila dos Animais
- O fundo da vila foi separado em um recurso SVG dedicado de 640×360, com céu atmosférico, lua, serras distantes, silhuetas de pinheiros, fachadas em madeira, telhados, janelas iluminadas e lanternas.
- O cenário agora é composto em painéis repetidos para acompanhar a exploração horizontal, com elementos de primeiro plano, pedras, vegetação e pulsação sutil da iluminação.
- A mudança substitui o desenho anterior de casas e montanhas por poucos polígonos e retângulos. É uma etapa de reconstrução do cenário, não uma alegação de acabamento final ou de equivalência visual com SOTN.
- Arquivos desta etapa: `assets/village_background.svg` e `scripts/world.gd`.
## Combate — janela ativa do golpe
- A detecção de acerto da espada permanece ativa durante os quadros do golpe, em vez de depender apenas do instante em que o botão é pressionado. Cada alvo continua protegido contra múltiplos acertos dentro do mesmo golpe.

## Sistemas de RPG e combate — expansão
- GameState agora mantém catálogo de armas com dano, alcance, velocidade e categoria; armas adquiridas e arma equipada são persistidas no save.
- Adicionada troca rápida de arma com Q. A arma equipada altera alcance, dano e intervalo de ataque.
- Adicionado recurso de magia (MP), barra própria no HUD e ataque mágico de projétil com K, consumindo 12 MP por disparo.
- Criada cena reutilizável de projétil mágico, com colisão contra inimigos, dano e tempo de vida.
- Coletáveis agora aceitam armas por identificador do catálogo e restauração de MP.
- Armas iniciais de catálogo: Espada enferrujada, Lâmina da Vila, Chicote de Raízes, Machado Rochoso e Adagas Sombrias. Elas já têm atributos distintos; a distribuição delas como recompensas precisa ser configurada nas cenas e balanceada em jogo.
- Controles atualizados: K magia; Q troca arma.

## Equipamentos e progressão de build
- Equipamentos agora têm três slots independentes: arma, armadura e relíquia.
- Armaduras modificam defesa; relíquias modificam força e capacidade máxima de magia por seus atributos catalogados.
- O jogador pode alternar armas com Q, armaduras com R e relíquias com F.
- Armaduras e relíquias são persistidas junto do save e exibidas no HUD.
- Novos achados opcionais: Colete do Patrulheiro nas Montanhas, Amuleto Lunar na Mansão, Malha Rochosa no Pântano e Totem Gagongo na Fortaleza.
- A defesa efetiva e força efetiva agora consideram o equipamento ativo; o sistema continua compatível com saves antigos por valores padrão.

## Exploração vertical e habilidades
- Salto Duplo foi adicionado como habilidade desbloqueável. Depois de obtê-lo nas Montanhas Rochosas, Tobi pode executar um segundo salto no ar.
- O salto extra reinicia ao tocar o chão e respeita o buffer de salto já existente.
- O novo desbloqueio é persistido no sistema de habilidades do save.


## Revisão de sensação de jogo e consistência de atributos
- Movimento refinado com aceleração separada no solo e no ar, frenagem mais responsiva e squash visual no pouso.
- Esquiva agora tem janela curta de invulnerabilidade, interrompe o golpe em andamento e possui intervalo de recuperação para evitar repetição ilimitada.
- Ataques respeitam a categoria da arma: chicote cobre uma área vertical maior e adagas têm uma área mais concentrada; o sistema mantém combo e prevenção de acertos repetidos no mesmo golpe.
- Inimigos comuns só entram em perseguição quando Tobi está em uma faixa vertical próxima, evitando perseguições horizontais sem sentido entre plataformas; a preparação do golpe recebeu um indicador visual pulsante.
- Golpes dos gambás comuns agora verificam também o lado para o qual o inimigo anunciou o ataque. Se Tobi atravessar o adversário durante a preparação e ficar atrás dele, o golpe pode errar, valorizando esquiva, posicionamento e leitura do telégrafo.
- Vida máxima efetiva considera bônus de armadura, MP máximo considera relíquias, cura e evolução respeitam esses limites, e a HUD exibe a vida máxima efetiva.
- Santuários de salvamento agora restauram a vida até o limite efetivo calculado com os bônus da armadura equipada, evitando cura incompleta ou inconsistência com os atributos ativos.
- Estas alterações foram publicadas por revisão de código. Ainda não foram executadas no Godot nesta sessão; validação de runtime e ajuste de valores continuam pendentes.

## Reconstrução visual — primeira passagem da Vila dos Animais
- O panorama da vila foi reconstruído como uma única composição horizontal de 1800×360, eliminando a repetição visível do mesmo painel a cada 640 pixels.
- O cenário ganhou silhuetas de montanhas em profundidade, casas com fachadas e telhados distintos, janelas iluminadas, lanternas, cercas, vegetação em planos e pavimento de pedra.
- A ambientação recebe pequenos vaga-lumes e brilho discreto na linha do chão, sem depender de efeitos pesados.
- Tobi recebeu um novo sprite SVG de maior resolução interna, com orelhas, marcas faciais, pelagem, capa vinho, cinto, botas e espada redesenhados. Escala e colisão foram reajustadas para alinhar os pés ao chão.
- A HUD foi reorganizada em um painel com moldura, barras de vida/experiência/magia e texto de controles mais legível.
- Arquivos alterados nesta etapa: `assets/village_background.svg`, `scripts/world.gd`, `assets/tobi.svg`, `scenes/player.tscn`, `scenes/hud.tscn` e `scripts/hud.gd`.
- Esta é a primeira passagem de reconstrução e precisa ser aberta no Godot para validar alinhamento, legibilidade e renderização em execução. Ainda não é a reformulação completa, nem uma afirmação de equivalência visual com SOTN.

## Feedback de impacto e aterrissagem
- A câmera agora aplica tremor curto e amortecido ao receber dano, reforçando o impacto sem manter a tela tremendo continuamente.
- Aterrissagens mais fortes geram um pequeno pulso de câmera, combinado ao squash visual e às partículas de poeira já existentes.
- O deslocamento da câmera retorna suavemente ao offset original, preservando o acompanhamento do personagem.
- Arquivo alterado: `scripts/player.gd`.
- Esta alteração foi revisada estaticamente no código; ainda precisa de execução no Godot para calibrar intensidade e confirmar o comportamento em diferentes resoluções.


## Animação de inimigos — leitura de movimento e combate
- Gambás comuns agora têm ciclos visuais distintos para patrulha/perseguição, antecipação do golpe, investida, recuperação e dano.
- A locomoção recebe oscilação de passada e inclinação proporcionais à velocidade; a preparação comprime o corpo e a investida desloca o sprite para reforçar a intenção do ataque.
- As transições são suavizadas por interpolação para evitar mudanças visuais abruptas entre estados.
- Revisão estática do script publicada; ainda é necessário executar no Godot para validar o resultado visual, o ritmo e eventuais ajustes por sprite.

## Esquiva — rastro visual
- A esquiva de Tobi agora deixa breves imagens residuais azuladas do sprite, com transparência e expansão suaves. O rastro acompanha orientação, escala e pose atuais do personagem e desaparece automaticamente em poucos instantes.
- O efeito é limitado à janela de esquiva e usa sprites temporários removidos ao fim do tween, evitando acumular objetos na cena.
- É um reforço de leitura e impacto visual; não substitui a integração futura de animações quadro a quadro.

## Combate — confirmação de acerto
- Golpes corpo a corpo que realmente atingem um inimigo agora aplicam um pulso curto e discreto de câmera; o terceiro golpe do combo recebe intensidade ligeiramente maior.
- O feedback é disparado apenas no primeiro alvo atingido por golpe, evitando tremor excessivo ao atravessar grupos. Impactos mais fortes, como dano recebido, mantêm prioridade sobre esse efeito leve.
- O efeito reforça a confirmação do contato sem alterar dano, alcance, janela de ataque ou regras de invulnerabilidade.

## Chefes — leitura de ataques e janela de acerto
- O Capitão Gambá agora fixa a direção durante a preparação e a investida, anuncia a trajetória com um indicador frontal e só causa dano uma vez por investida.
- O golpe também exige alinhamento vertical e que Tobi permaneça à frente do chefe; saltar ou atravessar o adversário durante a preparação pode evitar o impacto.
- A mudança melhora a justiça do combate e reduz dano repetido por contato durante a mesma investida. Ainda requer teste manual de ritmo e colisões no Godot.

## Chefes — precisão de colisão em combate vertical
- Os ataques do Sargento, Tenente, Comandante, General, Lorde e Coelho Exilado agora verificam também a diferença de altura entre o chefe e Tobi antes de aplicar dano.
- A tolerância vertical varia conforme o tipo de golpe: ataques de contato exigem alinhamento mais preciso, enquanto explosões e impactos de área aceitam uma faixa maior.
- Isso evita que ataques horizontais atinjam Tobi de forma injusta quando ele está claramente em outra plataforma ou no ar. A calibragem final ainda depende de teste manual em jogo.

## IA dos chefes e robustez dos saves
- Os chefes de patente agora mantêm a direção escolhida durante a preparação e execução de ataques comprometidos, evitando correções instantâneas de mira quando Tobi cruza o adversário.
- O carregamento de equipamento valida IDs salvos contra os catálogos atuais, remove referências desconhecidas e garante que os itens iniciais permaneçam disponíveis.
- Se um nome de equipamento salvo não corresponder a um item realmente possuído, o jogo retorna ao equipamento inicial correspondente, evitando referências inválidas em atributos e HUD.
- A validação automática de projeto não substitui testes manuais de combate, progressão e recuperação de saves no Godot.

## Integridade de carregamento de progresso
- A validação do equipamento equipado acontece depois de ler o nome salvo, evitando que um nome inválido seja reintroduzido após a checagem.
- Nível, experiência, moedas, vida, magia, força e defesa carregados são limitados a faixas seguras para impedir valores negativos ou estados impossíveis em arquivos de save danificados.
- Os limites de vida e magia preservam os bônus máximos previstos para armaduras e relíquias existentes.

## Proteção de dados da campanha
- O carregamento agora valida também coleções inteiras do save: inventário, habilidades, missões, chefes derrotados e regiões visitadas.
- Itens duplicados ou malformados são descartados; habilidades e regiões desconhecidas não são aceitas; missões recebem estado e progresso coerentes; chefes são filtrados pela lista oficial.
- O carregamento rejeita a estrutura principal do save quando ela não é um dicionário válido e limita valores extremos do recorde de Gagongo e dos atributos.
- Esta proteção reduz falhas causadas por arquivos de progresso danificados ou modificados, sem substituir testes de compatibilidade com saves reais no Godot.

## Ajustes de progressão e recompensa
- Ganhos de experiência agora atualizam a HUD mesmo quando não provocam subida de nível, evitando barras e números defasados durante a campanha.
- A recompensa da missão de Laika agora concede o Broche de Laika como relíquia equipável do catálogo, em vez de apenas registrar o nome no inventário.

## Compatibilidade das habilidades de chefes
- O catálogo de habilidades persistidas agora inclui também os emblemas e selos concedidos pelos chefes (Sargento, Capitão, Tenente, Comandante, General e Lorde), além de Investida, Salto Duplo e Passo das Sombras.
- A validação anterior reconhecia apenas as três habilidades de mobilidade; com isso, os distintivos de chefes podiam desaparecer após recarregar o save. A lista oficial agora preserva todos os desbloqueios legítimos e impede IDs desconhecidos.

## Missão de patrulha — encontro completo
- A missão de Laika solicita três gambás da Floresta Sombria. A cena tinha apenas dois inimigos marcados para essa missão, o que impedia concluir o objetivo sem depender de outro sistema.
- Foi adicionado um terceiro gambá identificado como inimigo da patrulha, mantendo o requisito narrativo de três derrotas.

## Tolerância a valores malformados no save
- Conversões numéricas e booleanas do arquivo de progresso agora passam por leitores seguros, com valores padrão quando o tipo ou o conteúdo não é válido.
- Isso complementa a validação de estrutura e de coleções, reduzindo o risco de falha ao carregar arquivos com tipos inesperados em atributos, progresso de missão ou estado de conclusão.

## Guardas adicionais de estado
- A rotina de cura ignora valores nulos ou negativos, evitando que uma chamada de cura malformada reduza a vida.
- O registro de chefes derrotados agora aceita somente IDs oficiais do catálogo, mantendo o mapa e o progresso de patentes consistentes.

## Testes automatizados de integridade
- Adicionado um teste executável do GameState para leitura segura de valores, lista permitida de habilidades, normalização de missões, validação de regiões e filtragem de equipamentos.
- O GitHub Actions agora executa esse teste entre a importação dos recursos e a inicialização headless da cena principal.
- Os testes também conferem se todos os selos de chefes continuam reconhecidos e se a Floresta Sombria contém os três inimigos exigidos pela missão de Laika.

## Versionamento do salvamento
- Os novos arquivos de progresso recebem uma versão explícita de formato.
- Saves antigos sem esse campo continuam sendo lidos como versão 1; saves com versão futura desconhecida são recusados sem sobrescrever automaticamente os dados.
- O teste automatizado cobre a compatibilidade com versões anteriores e a recusa de versões não suportadas.

- A experiência carregada também é normalizada para ficar abaixo do próximo limiar de nível, evitando barras acima de 100% em saves inconsistentes.

## Backup e recuperação do progresso
- Antes de gravar um novo save, o arquivo principal válido é copiado para `user://tobi_save.bak`.
- Se o arquivo principal não puder ser lido como ConfigFile, o jogo tenta carregar o backup e restaurá-lo como arquivo principal.
- Falhas de gravação e de cópia do backup agora geram mensagens de erro/aviso em vez de serem ignoradas silenciosamente.

## Santuários — salvamento e restauração
- Santuários agora exibem a interação de forma clara, confirmam visualmente o resultado do salvamento e informam quando a gravação falha.
- Interagir restaura vida e magia aos limites efetivos dos equipamentos antes de salvar, aproximando o ponto de descanso da função clássica de uma sala segura de Metroidvania.

## Lorde dos Gambás — proteção de recompensa final
- O Lorde agora entra imediatamente em estado de derrota ao chegar a zero de vida, interrompe sua IA e ignora novos golpes durante a cena de transição.
- Isso impede que ataques adicionais durante a espera da revelação concedam XP, moedas e desbloqueios repetidos ou iniciem várias transições para o Santuário do Exílio.
- A suíte automatizada verifica a normalização dos recursos após validar os equipamentos ativos; a recuperação de backup permanece coberta pela inicialização e pelo código de salvamento do projeto.

- A validação headless detectou uma declaração duplicada no estado de derrota do Lorde durante a primeira revisão; ela foi removida antes da nova execução de CI.
- Quando encontra um formato futuro não suportado ou uma estrutura principal inválida, o jogo bloqueia novas gravações para não sobrescrever silenciosamente o arquivo existente; o comportamento também é coberto pelos testes.
- Na leitura do save, vida e magia agora são limitadas aos máximos reais da armadura e relíquia validadas, não apenas aos maiores bônus possíveis do catálogo.
- Habilidades e regiões salvas agora usam conversão booleana estrita; textos como `"false"` não são interpretados incorretamente como verdadeiro.

## Recompensas de combate — espólios
- Gambás comuns agora podem deixar pequenos espólios ao serem derrotados: moedas, recuperação de vida ou magia.
- A chance é distribuída em uma tabela simples e os valores são moderados, preservando as recompensas fixas de XP/moedas e evitando transformar cada combate em uma chuva de itens.

## Leitura visual dos coletáveis
- Armas, armaduras, relíquias e habilidades agora têm silhuetas e paletas próprias no chão, em vez de compartilharem o mesmo quadrado genérico.
- Moedas, vida, experiência e magia mantêm suas identidades visuais; o objetivo é reconhecer o tipo de recompensa antes de recolhê-la.

## Mapa de Valdora — acompanhamento da missão
- O mapa agora mostra também o estado da patrulha da Laika e o contador de gambás derrotados, permitindo acompanhar o objetivo sem voltar ao NPC.
- O teste de regressão confere a presença do progresso da missão no texto do mapa.
- O painel do mapa foi ajustado para acomodar o novo bloco de missão no viewport 640×360, com tipografia compacta e margens preservadas.
- A cobertura também percorre a lista completa dos sete chefes e dos seis desbloqueios de patente, para evitar divergências entre as recompensas e o catálogo persistido.


## Mapa ilustrado de Valdora
- O painel M agora combina um mapa de regiões conectadas com marcadores de exploração e estado dos chefes.
- Áreas visitadas, região atual e chefes derrotados recebem sinais visuais distintos; a ramificação de Gagongo permanece oculta até ser descoberta na Floresta Sombria.
- O painel usa rolagem para preservar a lista completa de regiões, chefes e progresso da missão em resoluções menores.
- A suíte headless foi ampliada para carregar e instanciar as oito cenas de campanha, verificando a presença do jogador e da HUD em cada região.
- A checagem ampliada encontrou e corrigiu a ordem inválida da declaração de recurso em `scenes/hud.tscn`. A correção ainda depende da execução final da CI para ser considerada validada.

- O mapa e a lista textual preservam o segredo de Gagongo: a região e seu recorde só aparecem depois que a área é descoberta; há teste de regressão para os dois estados.


## Santuários — ponto de retorno da campanha
- Ao salvar em um santuário, o jogo registra a região e a posição de Tobi como ponto de retorno, além de restaurar vida e magia.
- Ao iniciar novamente a campanha, o jogo retorna à última região salva, em vez de sempre começar na Vila dos Animais.
- Ao ser derrotado, Tobi retorna ao último santuário ativado; o progresso já salvo da campanha permanece preservado.
- O formato de save foi atualizado para a versão 3, mantendo compatibilidade de leitura com saves anteriores e validando a cena de checkpoint contra a lista oficial de regiões.
- A validação automatizada cobre as versões antigas, a lista permitida de cenas e os valores padrão do ponto de retorno. O comportamento completo ainda precisa de teste manual no Godot.


## Menu de pausa e retorno seguro
- A tecla ESC abre um painel de pausa com resumo de nível, moedas e vida, além dos controles essenciais.
- O menu oferece continuar a exploração ou retornar ao último santuário ativado.
- O painel continua processando entradas enquanto a árvore do jogo está pausada, evitando um menu que não possa ser fechado.
- A suíte de regressão verifica a presença do menu, seu modo de processamento e a ação de retorno ao checkpoint.


## Diário de pausa e arena de Gagongo
- ESC abre o diário de pausa com nível, vida, moedas, arma, armadura, relíquia, habilidades de movimento, chefes derrotados e estado da missão de Laika.
- A arena de Gagongo exibe o recorde pessoal persistente junto da onda atual e uma contagem regressiva durante o intervalo entre duelos.
- A cada cinco ondas, o bônus de marco é informado no intervalo; o recorde só é atualizado após a onda ser vencida.


## Controles por gamepad
- Analógico esquerdo: mover; A: saltar; B: esquivar; X: atacar; Y: interagir.
- RB: magia; LB: alternar arma; Start: abrir/fechar o diário de pausa.
- Teclado permanece disponível com os mesmos comandos documentados no menu.
