# Plant & Hunt • Porto de Cima 0.5.5

Leia [Primeiros passos](Primeiros-passos.txt). O protótipo parte do Lume 1.6. Porto.gd simula a vila e Chronicle.gd guarda o roteiro. View.gd desenha a superfície com arte/porto.png. O gerador opcional tools/porto.js usa Node e @napi-rs/canvas. Testes da vila com godot --headless -- --test --porto e da caverna com godot --headless -- --test. Os testes de finais aceleram o calendário e injetam recursos.

## 0.5.5 • Animações dos personagens e ferramentas

Caminhe pela praça e observe os braços, as botas e a respiração dos moradores. Quem está parado pode acenar quando você se aproxima e se vira para você durante uma conversa. A cadência dos passos acompanha a distância percorrida. Ao encontrar um obstáculo, os pés param. Essas mudanças se aplicam à superfície. O combate e as poses do Lume permanecem como na versão anterior.

Na fazenda, mire na casa vizinha com o mouse ou caminhe na direção desejada e use **F / X**. O contorno da casa se apaga durante o gesto. O som e o efeito no mundo acontecem quando a ferramenta alcança o alvo.

| Ferramenta | Gesto |
| --- | --- |
| Machado | As duas mãos levantam o cabo e o corpo acompanha a lâmina até o tronco. |
| Picareta | Elevação acima da cabeça, impacto na pedra e pequeno recuo. |
| Foice | Varredura curta, rente ao mato. |
| Enxada | O corpo se inclina e puxa a terra depois do contato. |
| Regador | O recipiente inclina e a água sai do bico. |
| Sementes | A mão vira o pacote da espécie selecionada e espalha os grãos. |
| Cesta | O personagem se agacha e recolhe a colheita. |

Mudar a seleção durante a preparação deixa a nova ferramenta pronta para a ação seguinte. Se duas pessoas tentarem semear ou colher no mesmo canteiro, só a primeira ação válida consome sementes ou entrega a colheita. Desativar **Efeitos de tela** remove partículas, rastros e acenos. O movimento das ferramentas continua visível.

### Desenvolvimento e próximos passos

- **0.5.4** · Clima, chuva e efeitos sazonais. Aprovada.
- **0.5.5** · Animações dos personagens e ferramentas. Aprovada em 01/01/2027.
- **0.6.0** · Interiores acessíveis das construções. Planejada.

`Movimento.gd` define os gestos e o instante de contato. `Porto.gd` valida o alvo uma segunda vez antes de aplicar a ação. A arte das 48 orientações de cada um dos 14 desenhos do cinto já está incluída. Para regenerá-la a partir de `arte/cinto.png`, rode `node tools/gestos.js` e depois `godot --headless --import`.

Para registrar a demonstração com as ferramentas em câmera lenta, rode `godot --headless --fixed-fps 60 -- --test --porto --frames --gestos`. Os 324 registros de desenho `gesto000` a `gesto323` e as poses `rumo00` a `rumo71` ficam em `user://`. A sequência inclui a caminhada, os dois pacotes de sementes e uma inspeção da enxada nas oito direções.

## 0.5.4 • Clima, chuva e efeitos sazonais

Abra **Caderno → Gazeta** para planejar a rega. O relógio mostra o tempo atual. Garoa, chuva, temporal e neve molham os cultivos, inclusive os que você plantar no mesmo dia. A neblina aparece em algumas manhãs secas e se dissipa até 8h25.

| Estação | Chance diária de precipitação | O que observar |
| --- | ---: | --- |
| Primavera | 29% | A garoa predomina nos dias úmidos. |
| Verão | 21% | Há mais temporais entre os dias de chuva. |
| Outono | 24% | A neblina é mais frequente nas manhãs secas. |
| Inverno | 18% | A neve substitui a chuva. Cada jogador deixa pegadas por alguns segundos. |

O primeiro dia é seco. A previsão usa a semente do mundo e o dia, preservando o estado do tempo já salvo. O clima da superfície é compartilhado na vila e na fazenda. Em tela dividida, as duas câmeras veem as mesmas gotas em cada local e ouvem uma única mistura de vento, chuva e trovão.

Procure os reflexos dos lampiões ao anoitecer, as gotas dos beirais e os círculos no rio. Para remover as partículas, a neblina em movimento, as pegadas e os clarões dos temporais, desligue **Opções → Efeitos de tela**. A previsão e a rega continuam funcionando.

A lógica está em `Clima.gd`. Os recursos acompanham o projeto. Para regenerá-los, rode `node tools/clima.js` com @napi-rs/canvas e `node tools/chuva.js` com FFmpeg e libvorbis, depois `godot --headless --import`. Para registrar cinco cenas e a Gazeta em `user://`, rode `godot --headless --fixed-fps 60 -- --test --porto --frames --clima`.

## 0.5.3 • Vegetação, vento e vida ambiente

As rajadas percorrem a vila e a fazenda. As copas, os pinheiros e os tufos de capim respondem com sete poses, preservando as raízes. As folhas dos cultivos se inclinam conforme o estágio de crescimento. A vegetação rasteira se abre à passagem de qualquer jogador. Arar um trecho oculta as flores decorativas do local. Cortar uma árvore ou uma touceira solta folhas, pétalas ou lascas.

Procure sabiás na ponte e perto do galinheiro. A aproximação de qualquer jogador os espanta por alguns segundos. Nos dias secos, borboletas e abelhas visitam as flores e libélulas passam sobre a água. Ao anoitecer, os vaga-lumes iluminam a relva. Os insetos se abrigam no inverno e na chuva. Flores, espigas, bagas, pétalas e folhas acompanham a estação.

Em **Opções → Efeitos de tela**, desligue os movimentos e a fauna ambiente para manter a vegetação estática. A simulação visual é compartilhada entre as câmeras e não modifica a economia, os caminhos ou o formato dos salvamentos.

A lógica fica em `Brisa.gd`. Para gerar os sprites, rode `node tools/bosque.js` e `node tools/brisa.js`. Se o terreno mudar, `node tools/vale.js` também recria `Prado.gd` a partir do gramado, além dos mapas e desses sprites. Os PNGs acompanham o projeto. Use `godot --headless --import` depois da geração. Para reproduzir a sequência de inspeção, use `godot --headless --fixed-fps 60 -- --test --porto --frames --brisa`. Os registros vento000 a vento269 ficam em `user://`.

## 0.5.2a • Contornos em pixel art

O cabelo e os telhados recebem um só traço de silhueta nos pontos já desenhados à mão. A parte iluminada da borda herda a cor do material. Olhos, óculos, portas e áreas sob os beirais mantêm contraste. A grade de pixels e a escala dos personagens foram preservadas.

Para reconstruir os desenhos das fachadas, rode `node tools/fachadas.js` antes de `node tools/entorno.js`. Os dois conjuntos de luz compartilham a mesma silhueta. Em `Avatar.gd`, a cor do traço é calculada e armazenada com cada pose.

## 0.5.2 • Fundações e acessos

Os 11 pontos da vila e da fazenda têm acessos próprios. O cartório ganhou uma escadaria de pedra, a Casa Fio usa tijolos e a taverna se abre para o deque. Na fazenda, as estacas da futura banca dão lugar aos calços da carroça quando a obra fica pronta. O relevo do portal do Lume acompanha o arco da entrada.

O piso de **patios.png** recebe as marcas de passagem. **beirais.png** integra o rodapé e a soleira à fachada. **varandas.png** contém objetos ordenados pela altura dos pés na tela. Cada câmera consulta as silhuetas dos prédios e dos objetos laterais para manter seu personagem visível. A mudança é visual e preserva os pontos de interação, as colisões e o formato dos salvamentos.

As imagens prontas acompanham o projeto. Para recriá-las, execute `node tools/entorno.js` na raiz do projeto com `@napi-rs/canvas` instalado. Os desenhos dos acessos estão em `tools/fundacoes.js`. Reimporte com `godot --headless --import`. Para gerar os registros de desenho das 12 configurações nas quatro estações, use `godot --headless -- --test --porto --frames --bases`. As cenas de inspeção isolam as fachadas dos pedestres.

## 0.5.1d • Cinto de ferramentas

A paisagem no relógio acompanha a luz e a chuva. A moeda mostra o saldo da família e a estrela mostra a fama. No canto direito, o diário e a seta abrem o caderno e o mapa. As informações saem de cima dos personagens. O cinto muda de posição perto da borda inferior da fazenda. No Lume, a barra de itens e os medidores ganham acabamentos de madeira e latão.

### Trabalhar na fazenda

Use **E**, clique direito ou **A** para conversar, entrar e atravessar. Se uma porta e um morador estiverem juntos, use **X no teclado** ou **B no controle** para falar diretamente com a pessoa.

Escolha um espaço com **1–8**, **Q/R**, a roda do mouse, clique na barra ou **LB/RB**. **F** e **X do controle** aplicam a ferramenta uma casa à frente. O clique esquerdo também permite apontar diretamente para uma casa ao lado. **H** ou o clique no analógico direito abre o guia ilustrado. O guia também fica no caderno.

| Espaço | Item | Função |
| --- | --- | --- |
| 1 | Machado | Derrubar árvores, retirar tocos e galhos e recolher madeira |
| 2 | Picareta | Quebrar pedras para a mochila do Lume |
| 3 | Foice | Roçar mato alto |
| 4 | Enxada | Preparar a terra |
| 5 | Regador | Regar as mudas em dias secos |
| 6 e 7 | Pacotes sazonais | Semear um canteiro vazio com a variedade escolhida |
| 8 | Cesta | Recolher apenas os cultivos maduros |

Cada viajante tem o seu cinto permanente, com a última seleção salva por mundo. A equipe continua trabalhando nos canteiros abertos. As sementes e a produção ficam no estoque compartilhado. A ferramenta errada preserva o alvo e o estoque. Ao abrir um mundo anterior, cada personagem começa com a enxada selecionada.

A arte em `arte/cinto.png` inclui o relógio, as ferramentas, as sementes e os quadros de movimento. Para regenerar, use `node tools/cinto.js` com `@napi-rs/canvas`. Os testes de superfície aceitam `--test --porto --frames --kit-demo` para registrar a sequência de preparo, plantio e rega.

## 0.5.1c • Sombras de nuvens

Em dias de sol, sombras de bordas suaves atravessam a vila e a fazenda. Os feixes abrem pequenas clareiras de luz no chão e ganham contraste ao passar por áreas sombreadas. O vento e as nuvens coincidem para os dois jogadores na mesma posição do mapa.

A sombra aparece gradualmente entre 7h05 e 8h22 e se dissipa entre 15h49 e 16h40. A chuva, a noite e o Lume mantêm a iluminação anterior. A opção “Tremor e brilho extra” controla também as sombras de nuvens.

A grade diurna usa uma amostra a cada dez píxeis do mundo, com interpolação linear, ruído procedural e origem alinhada ao mapa. A interface fica acima da luz. O modo de teste `--test --porto --frames` registra a fazenda em `meiodia` e o centro em `centro`.

## 0.5.1b • Sol e luar

Ao anoitecer, o campo e as ruas assumem tons de azul profundo. As janelas e os lampiões desenham áreas quentes no chão. A fornalha tem reflexos de brasa, e a luz do portal acompanha o tom dos cristais. Longe das entradas, uma luz suave ao redor do personagem ajuda a enxergar o caminho e o local de plantio.

- A luz muda gradualmente a partir das 16h40 e atinge a intensidade noturna às 19h20. O dia começa às 6h com a claridade da manhã.
- Feixes dourados atravessam as clareiras durante o dia e ficam azulados ao luar. A chuva reduz a intensidade e suspende as partículas.
- O menu de pausa permite ajustar o brilho. Desative “Tremor e brilho extra” para retirar os feixes e as partículas mantendo a iluminação básica.
- A iluminação é independente por câmera no cooperativo local. A interface e a mira ficam acima dessas camadas. A caverna mantém a iluminação própria.

### Implementação

`Atmosphere.gd` monta um mapa de luz local com uma amostra a cada cinco píxeis do mundo. A camada multiplicativa controla a iluminação ambiente e a aditiva desenha halos, feixes e partículas. A malha e as texturas são reaproveitadas por câmera. Os feixes se movem com o relógio e ficam ancorados no cenário durante o deslocamento.

O atlas está incluído em `arte/feixes.png`. Para regenerá-lo, use `node tools/feixes.js` na raiz com `@napi-rs/canvas`. A opção de teste `--test --porto --frames --light-film` registra uma passagem acelerada do dia à noite. As opções de teste são voltadas ao desenvolvimento.

## 0.5.1 • Sombras e oclusão ambiente

Observe a casa da fazenda de manhã, ao meio-dia e no fim da tarde. A projeção muda de lado e encolhe quando o sol está alto. Na chuva, as sombras do sol perdem contraste, mas a base das paredes, os cantos e os beirais conservam profundidade. À noite, caminhe junto aos postes com efeitos ativados para ver a sombra se afastar da luz.

- Cada construção usa a base da própria fachada para calcular o contato com o chão. Os degraus e as luminárias têm reforços locais.
- Árvores, rochas, vegetação, placas, plantios, moradores, visitantes, galinhas e jogadores compartilham o relógio solar. Personagens usam uma silhueta humana comum. Cada espécie cultivada tem três estágios de sombra.
- As luzes das construções respeitam a ordem de desenho dos personagens. O cooperativo recorta os objetos para a câmera de cada jogador.
- O atlas de sombras usa uma máscara local por forma. A transformação inclina apenas a sombra e mantém o ponto de contato fixo. Os mapas de colisão, os salvamentos e a caverna continuam os mesmos da versão 0.5.

## Fachadas e arredores • 0.5

A luz muda ao longo do dia e projeta as silhuetas dos telhados, das copas e dos postes. O efeito diminui na chuva. Folhas secas, neve, musgo, pingos dos beirais e reflexos nas soleiras acompanham as condições da vila e da fazenda.

| Destino | Detalhes do entorno |
| --- | --- |
| Cartório | Banco, jardim florido e degraus de pedra |
| Casa Fio | Carretéis coloridos, trepadeiras e caminho até a porta lateral |
| Barlavento | Caixaria, cordas enroladas e marcas de transporte |
| Taverna | Deque sobre estacas, mesa, bancos e barris na margem |
| Armazém | Engradados com frutas e marcas de rodas |
| Equipamentos | Carvão, ferramentas e luz da fornalha |
| Casa da fazenda | Lenha empilhada, arbustos e flores junto à varanda |
| Banca rural | Pranchas na fase de projeto e caixas de produtos após a abertura |
| Galinheiro | Palha, penas, pegadas e bebedouro |
| Portal do Lume | Cristais menores, musgo, lajes e reflexos turquesa |
| Gazeta | Floreiras e sombra sobre o mosaico da praça |

Os detalhes são cenográficos e conservam as colisões, as entradas e o plantio da versão 0.4. A transparência da fachada acompanha o jogador de cada câmera.

### Como regenerar os arredores

Na raiz do projeto, com Node e `@napi-rs/canvas`, rode em ordem `node tools/vale.js`, `node tools/fachadas.js` e `node tools/entorno.js`. O último gera os pátios, o acabamento sazonal, as máscaras de projeção e contato por meio de `tools/sombras.js` e os reflexos. O jogo usa as texturas prontas. O gerador é opcional.

As camadas usam a soleira como origem. A base é desenhada antes do cultivo. A sombra é projetada sobre o chão e a fachada acompanha a ordenação vertical dos personagens. A opção de teste `--test --porto --frames --timelapse` também registra uma passagem acelerada do dia na fazenda para revisão.

## Solo e caminhos • 0.4

Em Volta do Rio, a trilha de tábuas passa pelo galinheiro e as pedras marcam a entrada da casa. Os barrancos contornam os lagos. Em Porto de Cima, procure a rosa dos ventos na praça e siga o calçamento até as pontes. O relevo é visual. Os atalhos, as entradas e os locais de plantio permanecem iguais.

- Abra um canteiro com a enxada. As parcelas vizinhas formam uma faixa contínua. A cor mais escura indica umidade e os sulcos claros mostram a terra seca.
- Sob chuva aparecem pequenas poças. As sombras das árvores somem quando elas são retiradas. As quatro estações mudam as cores do terreno e do mapa de destinos.
- A atualização usa os dados de plantio e limpeza já registrados no mundo, inclusive no cooperativo local.

### Arte do terreno

O gerador `tools/vale.js` chama `tools/solo.js` para pintar oito mapas sazonais em coordenadas contínuas e `tools/canteiros.js` para criar o atlas dos canteiros, sombras e poças. Rode `node tools/vale.js` na raiz com `@napi-rs/canvas` disponível. Os PNGs prontos estão em `arte/`. Não é necessário instalar Node para jogar ou abrir o projeto.

Cada coluna do atlas corresponde a uma das 16 combinações de parcelas vizinhas. Os bits 1, 2, 4 e 8 representam norte, leste, sul e oeste. As quatro primeiras linhas têm terra seca e as quatro seguintes, úmida. A superfície usa a mesma grade lógica da versão 0.3.1.

## Portais e personagens • 0.3.1

O portal da Praia do Farol e os portais regionais usam o mesmo arco de cristais da fazenda em escala subterrânea. Aproxime-se, pressione E ou A e escolha **Voltar à fazenda**. A lista continua permitindo viagens entre regiões conhecidas. V ou LB + RB, com os menus fechados, continua disponível como atalho. Em dupla, os dois jogadores confirmam a travessia.

A primeira visita de um personagem sempre começa na vila. Se o mundo já tem uma fazenda adquirida, o jogo mantém a compra e o progresso. O jogo passa a salvar o andar por visitante em cada mundo. Na abertura de um save 0.3, os visitantes já registrados herdam o último andar conhecido daquele mundo. Quando uma dupla inicia com um perfil novo ou com os personagens em andares diferentes, ambos entram na superfície. A posição subterrânea é mantida para a próxima descida.

## Arquitetura de Porto de Cima

Os onze destinos ganharam silhuetas próprias. Uma prancha de obra ocupa o terreno da banca antes da compra. A arte da versão 0.3 usa as mesmas posições e os mesmos dados de mundo da 0.2.

| Local | Como reconhecer |
| --- | --- |
| Cartório | Cúpula de cobre, bandeira e relógio que acompanha o horário local |
| Casa Fio | Sobrado com carretel, toldo listrado e flores |
| Barlavento | Depósito de vidro e metal com turbina e emblema de barco |
| Taverna | Telhas ameixa, barris e caneca de cobre |
| Armazém | Celeiro verde com espiga e caixas de frutas |
| Equipamentos | Torre de tiragem, bigorna e fornalha acesa |
| Casa da fazenda | Varanda, girassóis e porta de madeira verde |
| Banca rural | Carro com rodas, lona de açafrão e caixas de frutas |
| Galinheiro | Abrigo elevado, rampa, ovos e cata-vento |
| Lume | Arco de basalto e cristais azuis |
| Praça | Quiosque da Gazeta com exemplares no balcão |

Para regenerar apenas as fachadas, rode `node tools/fachadas.js` na raiz com `@napi-rs/canvas` disponível. O jogo usa o PNG já incluído em `arte/fachadas.png`. Os 12 desenhos de 144 × 160 pixels têm âncora em (72, 146). Quatro colunas por três linhas formam a versão diurna. As três linhas seguintes guardam a arte noturna. Na última faixa há doze quadros do rotor. O desenho e o mapa usam as mesmas imagens. O relógio, a fumaça, as brasas e os brilhos são desenhados em View.gd.

## Superfície
Vila de 88 × 68 e fazenda de 84 × 68 casas. A tecla M ou View abre o mapa e marca um dos 11 destinos. As duas áreas compartilham relógio, progresso e economia. Cada jogador tem sua posição e transição. A edição de aparência inclui 10 cabelos, 5 opções de rosto e 4 de acessório.

Os PNGs e a grade de navegação já estão incluídos. Para regenerar, execute `node tools/porto.js` e `node tools/vale.js` na raiz do projeto com `@napi-rs/canvas` disponível. O segundo script gera Terrain.gd, os mapas, a vegetação, os pontos de nado e as máscaras de acesso. Preserve as posições existentes se alterar o gerador para manter os saves.

## Base subterrânea • Lume 1.6

Importe project.godot no Godot 4.8 estável. O arquivo jogar.bat desta pasta procura o editor em GODOT_EXE, na pasta do projeto ou no PATH. O ZIP de Windows inclui o motor. O Guia.txt explica o início da campanha, os controles e a mudança de salvamento.

## Colossos da maré

O controle usa a última direção do analógico esquerdo em oito sentidos. A marca verde aponta a casa vizinha para construir, colher, pescar e atacar. Flechas e magias seguem nessa direção. No modo misto o mouse continua livre para J1.

Os seis colossos ocupam os índices 73 a 78. As doze poses por criatura estão em arte/gigantes.png, com peças articuladas da serpente na última faixa. O gerador opcional tools/gigantes.cpp emite pixels RGBA de 1920 × 896. A arte pronta acompanha o projeto.

## Bestiário e ecos

As 79 fichas estão em [Bestiario.txt](Bestiario.txt) e no guia dentro da partida. Abra com H ou R3, avance com Q/R ou LB/RB e escolha uma criatura pelas setas. O pergaminho de pedidos oferece desafios extras depois que o guardião regional cai.

- Fauna.gd contém os nomes, comportamentos e grupos regionais. Os índices de 0 a 50 representam a fauna local, de 51 a 59 os guardiões e de 60 a 78 os ecos opcionais.
- World.gd controla os ataques, saltos, mergulhos, zonas persistentes, feixes, projéteis e invocações. O campo sid preserva a espécie. Criaturas de partidas antigas usam a família e a região como referência. O registro de ruínas reserva chaves negativas para os ecos vencidos.
- View.gd desenha avisos de ataque, luz, silhuetas, ícones e páginas do guia. O atlas arte/fauna.png contém quatro poses por criatura. O gerador de pixel art em tools/fauna.cpp é opcional.
- Os testes simulam cada espécie, as duas fases da campanha, a convocação compartilhada e a separação entre selos e ecos. Faça backup antes de voltar a uma versão antiga.

Para o estudo dos estilos de ataque foram consultados os índices [Bosses](https://corekeeper.atma.gg/en/Bosses) e [Enemies](https://corekeeper.atma.gg/en/Enemies) e as fichas vinculadas da Core Keeper Wiki. As criaturas do Lume têm nomes e arte próprios. Os ataques interpretam ideias de combate e têm regras e valores específicos do jogo.

## Código

- Main.gd distribui dispositivos, controla a seleção de mundo e personagem e contém os testes de integração.
- Expeditions.gd salva perfis e visitas separadamente. O catálogo aponta para a geração de cada mapa. A primeira abertura importa cópias compatíveis da 1.1 sem escrever nos arquivos antigos.
- Avatar.gd compõe as camadas de aparência para a prévia e o personagem em movimento.
- World.gd mantém o terreno, as partidas, as origens, os golpes e as receitas. O mundo finito usa uma grade de 3.840 × 3.840 casas, com a borda reservada. Cada bloco de 32 × 32 é gerado sob demanda. O cache comporta 96 blocos. O save registra a semente e as alterações do terreno. Uma célula explicitamente vazia indica que o recurso foi removido.
- View.gd desenha as câmeras recortadas, a interface, as camadas de pernas e tronco, braços, ferramentas, efeitos de partículas e iluminação multiplicativa. Os sprites ficam em arte/mare.png e os recortes em Atlas.gd.
- As técnicas de efeitos foram estudadas na [documentação do PixelFX](https://github.com/BigTwoFly/PixelFx/blob/main/docs/AUTHORING.md). Os efeitos usam rotinas próprias em GDScript. O jogo não requer o PixelFX.
- Main.tscn inicia o projeto em OpenGL Compatibility. Não há dependências de servidor.

## Personagens

A arte dos viajantes fica em Avatar.gd. Cada camada combina padrões de pixels e cores da aparência salva. O desenho usa uma grade de 29 × 37 pixels, com o centro em x = 14, o pivô em y = 31 e as solas em y = 34. As camadas de pernas, braço posterior, tronco, mangas e cabeça são compostas nessa ordem no editor. As direções internas 0, 1, 2 e 3 correspondem a frente, esquerda, direita e costas. O editor percorre 0, 2, 3 e 1 ao girar.

O método shoulder fornece o encaixe das mangas de acordo com a direção e o tipo de corpo. Durante as ações, View.gd calcula o cotovelo e o pulso entre o tronco e a empunhadura. O mesmo ponto posiciona a mão e o item. O ciclo de passos tem oito quadros. Ocean.gd usa uma composição plana da aparência para desenhar o reflexo. O visual novo não altera alcance, colisão, bônus de classe nem dados do perfil.

Os testes de aparência conferem o encaixe dos ombros nos dois corpos, os seis estilos, o giro, o piscar, os limites das camadas e as sete opções de personalização.

## Marés e recifes

Ocean.gd compõe o fundo, o recorte de margem em oito direções, reflexos em faixas, recifes, peixes, espuma e ondulações. A câmera mantém em cache os contornos do terreno. Uma ponte conta como água para o cálculo das margens vizinhas e cobre os efeitos onde há tábuas. A iluminação e a névoa vêm da mesma câmera do jogador. Os efeitos transitórios compartilhados têm limite de 32 eventos e não integram o arquivo de salvamento.

O atlas em arte/recife.png já está pronto para o jogo. O gerador opcional está em tools/oceano.cpp com instruções no cabeçalho. A pasta tools é ignorada pelo importador. As duas camadas animadas têm 32 quadros cada e usam coordenadas do mundo. Os peixes decorativos não afetam a probabilidade de pesca.

Para testar somente água e pontes, use `godot --headless -- --test --coast` após importar. A opção adicional `--frames` registra as operações de desenho das duas câmeras, incluindo recortes do atlas marinho identificados pela letra o.

## Verificação

No diretório deste projeto, com o editor no PATH, use os comandos abaixo.

```
godot --headless --import
godot --headless -- --test
godot --headless --export-pack Windows ../Lume.pck
```

Os testes usam eventos simulados e nomes temporários com prefixo CheckLume12_. Cobrem migração, persistência de personagens em dois mundos, alternância solo e dupla, botões, estações e menus. Inclui kits iniciais, combate, mapas, luzes, geração por semente, coop local, fabricação, automação, descoberta, gravação e recuperação. Os encontros acelerados reposicionam a dupla, atribuem armas e usam invulnerabilidade para verificar as transições. Não medem dificuldade em tempo real. A opção adicional --frames registra comandos de desenho em JSON.

Para recompilar o executável, instale os modelos de exportação do Godot 4.8. Escolha Windows Desktop x86_64 e mantenha o pacote PCK junto ao executável de mesmo nome. Plant & Hunt usa um diretório de dados próprio. Não importe salvamentos do Lume.
