class_name Balance
## Todos os preços e valores do jogo ficam aqui.

const JOGADOR := {
	"anda": 4.2,              # m/s
	"corre": 6.8,
	"elevador": 12.0,         # m/s da cabine
	"escorrega": 9.0,         # m/s descendo pela corda
	"escada": 3.4,            # m/s subindo; correndo, 1,7 vez mais
	"pulo": 4.9,
	"olhos": 1.65,            # m
	"alcance_uso": 2.6,       # distância para apertar E (m)
	"queda_ruim": 11.0,       # m/s ao bater no chão para ficar tonto
	"tonto": 1.1,             # s
	"perde_queda": 0.1,       # parte da carga
	"perde_resgate": 0.3,     # parte da carga ao segurar R
	"segura_resgate": 1.5,    # s segurando R
}

## "forca" é o quanto cada golpe desgasta em material de dureza 1 (1 = arranca tudo no centro).
## "impacto" é a fração do golpe em que a ferramenta acerta o chão. "nivel" diz o que ela consegue cavar. "continua": encosta e fica.
const FERRAMENTAS := {
	"colher": {"nome": "colher", "nivel": 1, "alcance": 3.0, "raio": 0.62, "forca": 0.08, "golpe": 0.34, "impacto": 0.45, "tremor": 0.15},
	"pa": {"nome": "pá", "nivel": 1, "alcance": 3.5, "raio": 0.95, "forca": 0.2, "golpe": 0.62, "impacto": 0.5, "tremor": 0.55},
	"picareta": {"nome": "picareta", "nivel": 2, "alcance": 3.6, "raio": 1.05, "forca": 1.0, "golpe": 0.7, "impacto": 0.5, "tremor": 0.8},
	"marreta": {"nome": "marreta", "nivel": 2, "alcance": 3.6, "raio": 1.4, "forca": 1.9, "golpe": 0.95, "impacto": 0.5, "tremor": 1.0},
	"britadeira": {"nome": "britadeira", "nivel": 3, "alcance": 3.6, "raio": 1.25, "forca": 0.3, "golpe": 0.13, "impacto": 0.3, "tremor": 0.45, "continua": true},
	"macarico": {"nome": "maçarico", "nivel": 4, "alcance": 4.0, "raio": 1.35, "forca": 0.42, "golpe": 0.12, "impacto": 0.3, "tremor": 0.2, "continua": true},
	"laser": {"nome": "laser", "nivel": 5, "alcance": 5.0, "raio": 1.45, "forca": 0.7, "golpe": 0.1, "impacto": 0.3, "tremor": 0.25, "continua": true},
}

const CAMADAS := [
	{"nome": "terra", "de": 0.0, "fala": ""},
	{"nome": "pedra", "de": 15.0, "fala": "Pedra. Um buraquinho normal pararia aqui"},
	{"nome": "cavernas", "de": 45.0, "fala": "Cavernas. O quintal vem com porão, ninguém avisou"},
	{"nome": "geleira", "de": 80.0, "fala": "Uma geleira embaixo do quintal. A cerveja agradece"},
	{"nome": "selva", "de": 120.0, "fala": "Uma selva aqui embaixo. Quem rega isso?"},
	{"nome": "cidade perdida", "de": 160.0, "fala": "Uma cidade perdida. O IPTU deve estar atrasado"},
]

## Quilos por m³, preço por quilo e nível de ferramenta exigido. A ordem é a de Terrain.KINDS.
const MATERIAIS := {
	"terra": {"dureza": 1.0, "peso": 1000.0, "preco": 0.12, "nivel": 1},
	"argila": {"dureza": 1.5, "peso": 1200.0, "preco": 0.2, "nivel": 1},
	"pedra": {"dureza": 6.0, "peso": 1600.0, "preco": 0.15, "nivel": 2},
	"carvão": {"dureza": 5.0, "peso": 1300.0, "preco": 0.5, "nivel": 2},
	"cobre": {"dureza": 7.0, "peso": 2200.0, "preco": 0.85, "nivel": 2},
	"rocha": {"dureza": 12.0, "peso": 1800.0, "preco": 0.24, "nivel": 3},
	"ferro": {"dureza": 13.0, "peso": 2600.0, "preco": 0.9, "nivel": 3},
	"cristal": {"dureza": 10.0, "peso": 1500.0, "preco": 2.2, "nivel": 3},
	"calcário": {"dureza": 48.0, "peso": 1800.0, "preco": 0.7, "nivel": 5},
	"ladrilho": {"dureza": 48.0, "peso": 1800.0, "preco": 1.1, "nivel": 5},
	"ouro": {"dureza": 45.0, "peso": 4000.0, "preco": 5.0, "nivel": 5},
	"gelo": {"dureza": 26.0, "peso": 900.0, "preco": 0.45, "nivel": 4},
	"safira": {"dureza": 28.0, "peso": 2400.0, "preco": 2.8, "nivel": 4},
	"musgo": {"dureza": 32.0, "peso": 1100.0, "preco": 0.6, "nivel": 4},
	"âmbar": {"dureza": 34.0, "peso": 1600.0, "preco": 4.4, "nivel": 4},
}

## Tralhas enterradas: preço de cada uma, quantas existem e entre quais profundidades.
const TRALHAS := {
	"minhoca": {"nome": "Minhoca", "preco": 2, "qtd": 60, "de": 0.5, "ate": 14.5},
	"latinha": {"nome": "Latinha", "preco": 5, "qtd": 50, "de": 0.5, "ate": 14.5},
	"garrafa": {"nome": "Garrafa", "preco": 9, "qtd": 24, "de": 0.5, "ate": 14.5},
	"trilobita": {"nome": "Trilobita", "preco": 90, "qtd": 50, "de": 16.0, "ate": 44.0},
	"geodo": {"nome": "Geodo", "preco": 500, "qtd": 40, "de": 46.0, "ate": 79.0},
	"cogumelo": {"nome": "Cogumelo que brilha", "preco": 250, "qtd": 26, "de": 48.0, "ate": 78.0},
	"picolé": {"nome": "Picolé pré-histórico", "preco": 1200, "qtd": 44, "de": 82.0, "ate": 119.0},
	"fruta": {"nome": "Fruta que pisca", "preco": 2400, "qtd": 44, "de": 122.0, "ate": 158.0},
	"relíquia": {"nome": "Relíquia", "preco": 5000, "qtd": 44, "de": 161.0, "ate": 198.0},
	"galão": {"nome": "Galão de gasolina", "preco": 0, "qtd": 40, "de": 40.0, "ate": 196.0, "litros": 6.0},
}

## Cada mochila leva de 20 a 60 s para encher com a ferramenta da mesma fase; `tests/run.sh ritmo` mostra.
const MOCHILA := 4000.0        # kg no começo

## Escavadora: kg por segundo, kg que guarda até alguém buscar, nível do que ela fura, litros do tanque e litros por segundo de trabalho.
## Sem gasolina ela não para: vai no pedal, com `pedal` da velocidade.
const BROCA := {"kg_por_s": 90.0, "deposito": 6000.0, "nivel": 2, "tanque": 20.0, "gasta": 0.04, "pedal": 0.3}
const CABINE := 40000.0      # kg que o elevador sobe por viagem; o resto fica na mochila

## Montar ou mudar uma máquina de lugar custa isto, toda vez. A esteira acompanha o elevador de graça.
const OBRA := {"elevador": 1500.0, "esteira": 3500.0, "broca": 2500.0}
const FRETE := 0.3           # parte que o elevador cobra da carga enquanto não há esteira

## Com amigos na sala, cada pessoa além da primeira encarece as melhorias nesta parte do preço.
const POR_PESSOA := 0.5

## Loja da banca: o que se usa e acaba. Cada pessoa carrega até `leva` de cada.
const USOS := {
	"dinamite": {"nome": "Dinamite", "tecla": "8", "efeito": "Abre um rombo em qualquer material, até no que a sua ferramenta não quebra", "custo": 600, "leva": 5, "raio": 2.3},
	"energetico": {"nome": "Energético", "tecla": "9", "efeito": "Fúria por 25 segundos: cavar rende o dobro", "custo": 350, "leva": 5},
	"rojao": {"nome": "Rojão", "tecla": "0", "efeito": "Confete no céu. Não serve para nada, e é lindo", "custo": 80, "leva": 9},
}

## Mochila a jato: litros no tanque, litros por segundo, m/s para cima e R$ por litro na bomba.
const JATO := {"tanque": 10.0, "gasta": 0.8, "sobe": 8.0, "litro": 60.0}

## Embalo: cavar sem parar enche em `enche` s e dá até `bonus` a mais de força. Sorte: golpes por segundo cavando, em média.
const RECOMPENSA := {"enche": 14.0, "bonus": 0.4, "sorte": 0.07, "furia": 25.0, "recorde": 10.0}


## Dinheiro de um baú a `depth` metros.
const SUBORNO := 1200.0       # o que o vizinho paga pelo seu silêncio


static func chest_value(depth: float) -> float:
	return snappedf(0.6 * pow(depth, 2.4), 10.0) + 60.0


## Prêmio por chegar a uma marca nova de profundidade.
static func record_value(depth: float) -> float:
	return snappedf(0.12 * pow(depth, 2.4), 10.0) + 20.0


const RAMOS := {"ferramentas": "Ferramentas", "golpe": "Golpe", "carga": "Carga", "exploracao": "Exploração", "voo": "Voo e sorte",
	"elevador": "Elevador", "esteira": "Esteira", "broca": "Escavadora", "apoio": "Tanque e caçamba"}   # o ramo "loja" fica na banca
const PAGINAS := {"Você": ["ferramentas", "golpe", "carga", "exploracao", "voo"], "Máquinas": ["elevador", "esteira", "broca", "apoio"]}

## Árvore de melhorias. "efeitos" multiplicam atributos; "mochila", "tanque", "ponta" e "cabine" valem pelo maior que você tem.
const MELHORIAS := {
	"pa": {"ramo": "ferramentas", "nome": "Pá", "efeito": "Tira sete vezes mais terra por golpe que a colher", "custo": 120},
	"picareta": {"ramo": "ferramentas", "nome": "Picareta", "efeito": "Quebra pedra, carvão e cobre", "custo": 2600, "requer": "pa"},
	"marreta": {"ramo": "ferramentas", "nome": "Marreta", "efeito": "Lenta e pesada: cada golpe abre um rombo bem maior na pedra", "custo": 9500, "requer": "picareta"},
	"britadeira": {"ramo": "ferramentas", "nome": "Britadeira", "efeito": "Tritura a rocha das cavernas sem parar", "custo": 26000, "requer": "picareta"},
	"macarico": {"ramo": "ferramentas", "nome": "Maçarico", "efeito": "Derrete a geleira e queima o musgo da selva", "custo": 58000, "requer": "britadeira"},
	"laser": {"ramo": "ferramentas", "nome": "Laser", "efeito": "Corta tudo, até a cidade perdida. Não olhe para a ponta", "custo": 165000, "requer": "macarico"},
	"fio": {"ramo": "golpe", "nome": "Fio afiado", "efeito": "Cada golpe tira 50% a mais", "custo": 900, "requer": "pa", "efeitos": {"forca": 1.5}},
	"cabo": {"ramo": "golpe", "nome": "Cabo reforçado", "efeito": "Golpes 30% mais rápidos", "custo": 7000, "requer": "fio", "efeitos": {"ritmo": 1.3}},
	"largo": {"ramo": "golpe", "nome": "Ponta de trator", "efeito": "Cada golpe abre um rombo 20% mais largo", "custo": 150000, "requer": "cabo", "efeitos": {"raio": 1.2}},
	"diamante": {"ramo": "golpe", "nome": "Ponta de diamante", "efeito": "Cada golpe tira 60% a mais", "custo": 640000, "requer": "largo", "efeitos": {"forca": 1.6}},
	"turbo": {"ramo": "golpe", "nome": "Punho turbo", "efeito": "Golpes 50% mais rápidos. Os vizinhos que lutem", "custo": 2080000, "requer": "diamante", "efeitos": {"ritmo": 1.5}},
	"mochila": {"ramo": "carga", "nome": "Mochila maior", "efeito": "Carrega 20 toneladas por viagem", "custo": 280, "mochila": 20000.0},
	"mochila2": {"ramo": "carga", "nome": "Mochila enorme", "efeito": "Carrega 60 toneladas por viagem", "custo": 1500, "requer": "mochila", "mochila": 60000.0},
	"labia": {"ramo": "carga", "nome": "Boa lábia", "efeito": "Tudo vale 25% a mais na venda", "custo": 5500, "requer": "mochila2", "efeitos": {"preco": 1.25}},
	"mochila3": {"ramo": "carga", "nome": "Mochila absurda", "efeito": "Carrega 150 toneladas por viagem", "custo": 16000, "requer": "mochila2", "mochila": 150000.0},
	"mochila4": {"ramo": "carga", "nome": "Mochila ilegal", "efeito": "Carrega 600 toneladas por viagem", "custo": 195000, "requer": "mochila3", "mochila": 600000.0},
	"mochila5": {"ramo": "carga", "nome": "Mochila infinita", "efeito": "Carrega 1.500 toneladas. É quase infinito", "custo": 1200000, "requer": "mochila4", "mochila": 1500000.0},
	"fama": {"ramo": "carga", "nome": "Fama no bairro", "efeito": "Tudo vale 40% a mais na venda", "custo": 1760000, "requer": "labia", "efeitos": {"preco": 1.4}},
	"elevador": {"ramo": "elevador", "nome": "Elevador de carga", "efeito": "Leve a terra até a cabine e aperte E: sobem 40 toneladas por viagem. Montar com B custa R$ 1.500", "custo": 4500},
	"motor": {"ramo": "elevador", "nome": "Motor de avião", "efeito": "O elevador anda duas vezes mais rápido", "custo": 30000, "requer": "elevador", "efeitos": {"elevador": 2.0}},
	"motor2": {"ramo": "elevador", "nome": "Motor de foguete", "efeito": "O elevador anda mais duas vezes mais rápido", "custo": 480000, "requer": "motor", "efeitos": {"elevador": 2.0}},
	"cabine": {"ramo": "elevador", "nome": "Cabine reforçada", "efeito": "Sobe 120 toneladas por viagem, em vez de 40", "custo": 20000, "requer": "elevador", "cabine": 120000.0},
	"cabine2": {"ramo": "elevador", "nome": "Cabine de navio", "efeito": "Sobe 400 toneladas por viagem", "custo": 220000, "requer": "cabine", "cabine": 400000.0},
	"cabine3": {"ramo": "elevador", "nome": "Cabine sem limite", "efeito": "Sobe 1.500 toneladas por viagem. O cabo prefere não comentar", "custo": 895000, "requer": "cabine2", "cabine": 1500000.0},
	"arremesso": {"ramo": "elevador", "nome": "Braço de goleiro", "efeito": "Joga a carga na cabine a até 5 m, em vez de 2,4", "custo": 13000, "requer": "elevador", "efeitos": {"alcance": 2.0}},
	"esteira": {"ramo": "esteira", "nome": "Esteira", "efeito": "Leva do elevador à venda, sem os 30% de frete. Montar com B custa R$ 3.500", "custo": 11000, "requer": "elevador"},
	"rolete": {"ramo": "esteira", "nome": "Rolete de patins", "efeito": "A esteira corre três vezes mais rápido", "custo": 18000, "requer": "esteira", "efeitos": {"esteira": 3.0}},
	"peneira": {"ramo": "esteira", "nome": "Peneira", "efeito": "O que passa pela esteira vale 15% a mais", "custo": 46000, "requer": "esteira", "efeitos": {"preco_esteira": 1.15}},
	"lavadora": {"ramo": "esteira", "nome": "Lava-terra", "efeito": "Terra limpinha: a esteira rende mais 20%", "custo": 510000, "requer": "peneira", "efeitos": {"preco_esteira": 1.2}},
	"polidora": {"ramo": "esteira", "nome": "Embalagem de presente", "efeito": "Com laço e tudo: a esteira rende mais 25%", "custo": 1520000, "requer": "lavadora", "efeitos": {"preco_esteira": 1.25}},
	"broca": {"ramo": "broca", "nome": "Escavadora", "efeito": "Cava sozinha, bem devagar e só até a pedra. Usa gasolina. Montar com B custa R$ 2.500", "custo": 12000, "requer": "picareta"},
	"broca2": {"ramo": "broca", "nome": "Motor de moto", "efeito": "A escavadora cava três vezes mais rápido", "custo": 32000, "requer": "broca", "efeitos": {"broca": 3.0}},
	"broca3": {"ramo": "broca", "nome": "Motor de trator", "efeito": "Cava mais três vezes mais rápido", "custo": 280000, "requer": "broca2", "efeitos": {"broca": 3.0}},
	"broca4": {"ramo": "broca", "nome": "Motor de navio", "efeito": "Cava mais três vezes mais rápido. A rua inteira treme", "custo": 1040000, "requer": "broca3", "efeitos": {"broca": 3.0}},
	"ponta": {"ramo": "broca", "nome": "Ponta de aço", "efeito": "A escavadora fura a rocha das cavernas", "custo": 90000, "requer": "broca", "ponta": 3},
	"ponta2": {"ramo": "broca", "nome": "Ponta de tungstênio", "efeito": "A escavadora fura a geleira e a selva", "custo": 560000, "requer": "ponta", "ponta": 4},
	"ponta3": {"ramo": "broca", "nome": "Ponta de meteorito", "efeito": "A escavadora fura até a cidade perdida", "custo": 1360000, "requer": "ponta2", "ponta": 5},
	"deposito": {"ramo": "apoio", "nome": "Caçamba extra", "efeito": "A escavadora guarda 30 toneladas em vez de 6", "custo": 22000, "requer": "broca", "efeitos": {"deposito": 5.0}},
	"deposito2": {"ramo": "apoio", "nome": "Caçamba de mina", "efeito": "A escavadora guarda 180 toneladas", "custo": 415000, "requer": "deposito", "efeitos": {"deposito": 6.0}},
	"reserva": {"ramo": "apoio", "nome": "Tanque reserva", "efeito": "Um tanque cheio dura 25 minutos em vez de 8", "custo": 20000, "requer": "broca", "efeitos": {"tanque_broca": 3.0}},
	"mangueira": {"ramo": "apoio", "nome": "Mangueira comprida", "efeito": "A escavadora se abastece sozinha e só manda a conta", "custo": 130000, "requer": "reserva"},
	"lanterna": {"ramo": "exploracao", "nome": "Lanterna", "efeito": "Ilumina o escuro. Liga e desliga com F", "custo": 480},
	"luvas": {"ramo": "exploracao", "nome": "Luvas de corda", "efeito": "Sobe e desce a escada duas vezes mais rápido", "custo": 2000, "requer": "lanterna", "efeitos": {"escada": 2.0}},
	"botas": {"ramo": "exploracao", "nome": "Botas com mola", "efeito": "Anda 25% mais rápido e pula mais alto", "custo": 5000, "requer": "luvas", "efeitos": {"anda": 1.25, "pulo": 1.25}},
	"farol": {"ramo": "exploracao", "nome": "Farol de caminhão", "efeito": "A lanterna ilumina o dobro da distância", "custo": 15000, "requer": "lanterna", "efeitos": {"luz": 2.0}},
	"faro": {"ramo": "exploracao", "nome": "Faro para tralha", "efeito": "Tralhas valem o dobro", "custo": 36000, "requer": "farol", "efeitos": {"tralha": 2.0}},
	"corda": {"ramo": "exploracao", "nome": "Corda de segurança", "efeito": "Voltar com R perde só 10% da carga", "custo": 9000, "requer": "luvas", "efeitos": {"resgate": 0.34}},
	"joelheira": {"ramo": "exploracao", "nome": "Joelheira de skate", "efeito": "Queda não deixa tonto nem espalha a carga", "custo": 8000, "requer": "botas", "efeitos": {"queda": 0.0}},
	"ima_tralha": {"ramo": "exploracao", "nome": "Ímã de geladeira", "efeito": "Puxa tralhas a 3 m, mesmo enterradas", "custo": 105000, "requer": "faro"},
	"jato": {"ramo": "voo", "nome": "Mochila a jato", "efeito": "Voe segurando Espaço no ar. Já vem com o tanque cheio", "custo": 42000},
	"tanque": {"ramo": "voo", "nome": "Tanque de caminhão", "efeito": "Leva 25 litros em vez de 10", "custo": 300000, "requer": "jato", "tanque": 25.0},
	"turbina": {"ramo": "voo", "nome": "Turbina de avião", "efeito": "Sobe 60% mais rápido com a mesma gasolina", "custo": 770000, "requer": "tanque", "efeitos": {"jato": 1.6}},
	"trevo": {"ramo": "voo", "nome": "Trevo de plástico", "efeito": "O dobro de golpes de sorte", "custo": 28000, "efeitos": {"sorte": 2.0}},
	"ima": {"ramo": "voo", "nome": "Faro para baú", "efeito": "Avisa de baús a 12 m, em vez de 6", "custo": 175000, "requer": "trevo", "efeitos": {"bau": 2.0}},
	"pe_cabra": {"ramo": "voo", "nome": "Pé de cabra", "efeito": "Baús pagam 50% a mais", "custo": 250000, "requer": "ima", "efeitos": {"premio": 1.5}},
	"ferradura": {"ramo": "voo", "nome": "Ferradura usada", "efeito": "Mais 50% de golpes de sorte", "custo": 450000, "requer": "trevo", "efeitos": {"sorte": 1.5}},
	"mistura": {"ramo": "voo", "nome": "Gasolina batizada", "efeito": "O jato gasta 35% menos", "custo": 115000, "requer": "jato", "efeitos": {"gasta": 0.65}},
	"flamingo": {"ramo": "loja", "nome": "Trio de flamingos", "efeito": "De plástico. Vigiam o gramado", "custo": 300},
	"caramelo": {"ramo": "loja", "nome": "Cachorro caramelo", "efeito": "Apareceu e ficou. O preço é a ração", "custo": 1200},
	"luzes": {"ramo": "loja", "nome": "Varal de luzes", "efeito": "Festa junina o ano inteiro", "custo": 3500},
	"piscina": {"ramo": "loja", "nome": "Piscina de plástico", "efeito": "O vizinho já está com a sunga", "custo": 9000},
	"planta": {"ramo": "casa", "nome": "Planta de sala", "efeito": "De verdade. A anterior era de plástico e morreu", "custo": 350},
	"abajur": {"ramo": "casa", "nome": "Abajur", "efeito": "Para ler o manual da pá", "custo": 400},
	"tapete": {"ramo": "casa", "nome": "Tapete", "efeito": "Limpe os pés. Todos eles", "custo": 600},
	"sofa": {"ramo": "casa", "nome": "Sofá", "efeito": "Para olhar o buraco de longe", "custo": 900},
	"cama": {"ramo": "casa", "nome": "Cama de casal", "efeito": "Você e a sua lombar", "custo": 1500},
	"teve": {"ramo": "casa", "nome": "Tevê", "efeito": "Quatro canais. Todos falam de você", "custo": 2500},
	"geladeira": {"ramo": "casa", "nome": "Geladeira", "efeito": "Tem um iogurte. O da colher", "custo": 3200},
	"cozinha": {"ramo": "casa", "nome": "Fogão e pia", "efeito": "A água sai marrom. É a sua terra", "custo": 4000},
	"retrato": {"ramo": "casa", "nome": "Retrato do Edemilson", "efeito": "Ele mesmo mandou. Já veio com o prego", "custo": 5000},
	"aquario": {"ramo": "casa", "nome": "Aquário", "efeito": "O peixe se chama Fundo", "custo": 8000},
	"vitrola": {"ramo": "casa", "nome": "Vitrola de bar", "efeito": "Aperte E nela para trocar a música do jogo", "custo": 12000},
	"banheira": {"ramo": "casa", "nome": "Banheira na sala", "efeito": "Não coube no banheiro. Ninguém mediu", "custo": 25000},
	"lustre": {"ramo": "casa", "nome": "Globo de espelhos", "efeito": "Para as noites de terça", "custo": 60000},
	"pato": {"ramo": "casa", "nome": "Pato de ouro", "efeito": "Não serve para nada. É de ouro", "custo": 250000},
}

## Enfeites não ajudam a cavar: preço fixo, fora da árvore e não se perdem quando se tapa o buraco.
static func is_decor(id: String) -> bool:
	return MELHORIAS[id].ramo in ["loja", "casa"]


## Quem tapa o buraco e recomeça escolhe um destes, para sempre. Repetir soma: `vezes` multiplica de novo.
const HERANCA := {
	"forca": {"nome": "Mão pesada", "efeito": "Cada golpe tira 35% a mais", "vezes": 1.35},
	"preco": {"nome": "Lábia de família", "efeito": "Tudo vale 35% a mais na venda", "vezes": 1.35},
	"mochila": {"nome": "Costas largas", "efeito": "Toda mochila carrega 50% a mais", "vezes": 1.5},
}

## Encomendas: quanto pagam sobre o preço da banca, e a gorjeta em parte do prêmio de profundidade.
const ENCOMENDA := {"vezes": 2.5, "gorjeta": 0.8, "minimo": 240.0}   # minimo: s de prazo
## Material de encomenda -> metros em que começa a aparecer.
const PEDIDOS_KG := {"argila": 3.0, "carvão": 18.0, "cobre": 18.0, "ferro": 50.0, "cristal": 50.0, "gelo": 84.0, "safira": 84.0, "musgo": 125.0, "âmbar": 125.0, "ouro": 165.0}

## Eventos: s entre um e outro, s de cada um, e o prêmio em parte do que um baú daquela profundidade paga.
const EVENTOS := {"de": 170.0, "ate": 300.0, "fundo": 6.0}
const EVENTO := {
	"desabamento": {"dura": 11.0, "premio": 0.25},
	"gas": {"dura": 45.0, "raio": 2.6, "estouro": 3.4},
	"ouro": {"dura": 60.0, "premio": 0.7, "golpes": 14},
	"enchente": {"dura": 38.0, "sobe": 11.0},
	"toupeira": {"dura": 40.0, "premio": 0.15, "rouba": 0.25, "golpes": 3, "saidas": 9},
}

## Pedregulho: quanto paga sobre um baú da mesma profundidade, golpes em dupla e s entre um golpe e outro.
const PEDREGULHO := {"premio": 1.5, "golpes": 4, "junto": 1.0}
const CORRIDA := 120.0        # s
const LEMBRANCAS := 60000.0   # prêmio por ter uma tralha de cada na estante de casa


## Onde a moeda para, em metros. Cada vez que você a alcança, ela cai para a próxima.
const MOEDA := [0.7, 1.8, 3.2, 5.0, 7.5, 10.5, 14.0, 18.0, 23.0, 29.0, 36.0, 43.0, 50.0, 58.0, 67.0, 76.0, 86.0, 97.0, 108.0, 119.0, 131.0, 144.0, 158.0, 171.0, 184.0, 195.8]
