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
## "impacto" é a fração do golpe em que a ferramenta acerta o chão. "nivel" diz o que ela consegue cavar.
const FERRAMENTAS := {
	"colher": {"nome": "colher", "nivel": 1, "alcance": 3.0, "raio": 0.62, "forca": 0.08, "golpe": 0.34, "impacto": 0.45, "tremor": 0.15},
	"pa": {"nome": "pá", "nivel": 1, "alcance": 3.5, "raio": 0.95, "forca": 0.2, "golpe": 0.62, "impacto": 0.5, "tremor": 0.55},
	"picareta": {"nome": "picareta", "nivel": 2, "alcance": 3.6, "raio": 1.15, "forca": 1.3, "golpe": 0.7, "impacto": 0.5, "tremor": 0.8},
	"britadeira": {"nome": "britadeira", "nivel": 3, "alcance": 3.6, "raio": 1.3, "forca": 0.28, "golpe": 0.13, "impacto": 0.3, "tremor": 0.45},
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
	"pedra": {"dureza": 6.0, "peso": 1600.0, "preco": 0.12, "nivel": 2},
	"carvão": {"dureza": 5.0, "peso": 1300.0, "preco": 0.4, "nivel": 2},
	"cobre": {"dureza": 7.0, "peso": 2200.0, "preco": 0.7, "nivel": 2},
	"rocha": {"dureza": 8.0, "peso": 1800.0, "preco": 0.16, "nivel": 3},
	"ferro": {"dureza": 9.0, "peso": 2600.0, "preco": 0.6, "nivel": 3},
	"cristal": {"dureza": 6.0, "peso": 1500.0, "preco": 1.6, "nivel": 3},
	"calcário": {"dureza": 9.0, "peso": 1800.0, "preco": 0.6, "nivel": 3},
	"ladrilho": {"dureza": 9.0, "peso": 1800.0, "preco": 1.0, "nivel": 3},
	"ouro": {"dureza": 8.0, "peso": 4000.0, "preco": 5.0, "nivel": 3},
	"gelo": {"dureza": 5.0, "peso": 900.0, "preco": 0.35, "nivel": 3},
	"safira": {"dureza": 7.0, "peso": 2400.0, "preco": 2.6, "nivel": 3},
	"musgo": {"dureza": 4.0, "peso": 1100.0, "preco": 0.45, "nivel": 3},
	"âmbar": {"dureza": 6.0, "peso": 1600.0, "preco": 4.2, "nivel": 3},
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

const MOCHILA := 1500.0        # kg no começo

## Broca automática: quanto cava e quanto guarda até alguém buscar.
const BROCA := {"kg_por_s": 1100.0, "deposito": 60000.0}

## Montar ou mudar uma máquina de lugar custa isto, toda vez. A esteira acompanha o elevador de graça.
const OBRA := {"elevador": 1500.0, "esteira": 3500.0, "broca": 18000.0}
const FRETE := 0.3           # parte que o elevador cobra da carga enquanto não há esteira

## Loja da banca: o que se usa e acaba. Cada pessoa carrega até `leva` de cada.
const USOS := {
	"dinamite": {"nome": "Dinamite", "efeito": "Abre um rombo em qualquer material, até no que a sua ferramenta não quebra", "custo": 600, "leva": 5, "raio": 2.3},
	"energetico": {"nome": "Energético", "efeito": "Fúria por 25 segundos: cavar rende o dobro", "custo": 350, "leva": 5},
	"rojao": {"nome": "Rojão", "efeito": "Confete no céu. Não serve para nada, e é lindo", "custo": 80, "leva": 9},
}

## Mochila a jato: litros no tanque, litros por segundo, m/s para cima e R$ por litro na bomba.
const JATO := {"tanque": 10.0, "gasta": 0.8, "sobe": 8.0, "litro": 60.0}

## Embalo: cavar sem parar enche em `enche` s e dá até `bonus` a mais de força. Sorte: golpes por segundo cavando, em média.
const RECOMPENSA := {"enche": 14.0, "bonus": 0.4, "sorte": 0.07, "furia": 25.0, "recorde": 10.0}


## Dinheiro de um baú a `depth` metros.
static func chest_value(depth: float) -> float:
	return snappedf(0.6 * pow(depth, 2.4), 10.0) + 60.0


## Prêmio por chegar a uma marca nova de profundidade.
static func record_value(depth: float) -> float:
	return snappedf(0.12 * pow(depth, 2.4), 10.0) + 20.0


const RAMOS := {"escavacao": "Escavação", "carga": "Carga", "automacao": "Automação", "exploracao": "Exploração", "voo": "Voo e sorte"}   # o ramo "loja" fica na banca

## Árvore de melhorias. "efeitos" multiplicam atributos; "mochila" é a capacidade em kg.
const MELHORIAS := {
	"pa": {"ramo": "escavacao", "nome": "Pá", "efeito": "Tira sete vezes mais terra por golpe que a colher", "custo": 120},
	"fio": {"ramo": "escavacao", "nome": "Fio afiado", "efeito": "Cada golpe tira 50% a mais", "custo": 800, "requer": "pa", "efeitos": {"forca": 1.5}},
	"picareta": {"ramo": "escavacao", "nome": "Picareta", "efeito": "Quebra pedra, carvão e cobre", "custo": 2000, "requer": "pa"},
	"cabo": {"ramo": "escavacao", "nome": "Cabo reforçado", "efeito": "Golpes 30% mais rápidos", "custo": 4400, "requer": "picareta", "efeitos": {"ritmo": 1.3}},
	"britadeira": {"ramo": "escavacao", "nome": "Britadeira", "efeito": "Tritura rocha sem parar, até no fundo de tudo", "custo": 16000, "requer": "picareta"},
	"diamante": {"ramo": "escavacao", "nome": "Ponta de diamante", "efeito": "Cada golpe tira 60% a mais", "custo": 130000, "requer": "britadeira", "efeitos": {"forca": 1.6}},
	"turbo": {"ramo": "escavacao", "nome": "Britadeira turbo", "efeito": "Golpes 50% mais rápidos. Os vizinhos que lutem", "custo": 600000, "requer": "diamante", "efeitos": {"ritmo": 1.5}},
	"largo": {"ramo": "escavacao", "nome": "Ponta de trator", "efeito": "Cada golpe abre um rombo 20% mais largo", "custo": 80000, "requer": "britadeira", "efeitos": {"raio": 1.2}},
	"mochila": {"ramo": "carga", "nome": "Mochila maior", "efeito": "Carrega 5 toneladas por viagem", "custo": 280, "mochila": 5000.0},
	"mochila2": {"ramo": "carga", "nome": "Mochila enorme", "efeito": "Carrega 14 toneladas por viagem", "custo": 1300, "requer": "mochila", "mochila": 14000.0},
	"labia": {"ramo": "carga", "nome": "Boa lábia", "efeito": "Tudo vale 25% a mais na venda", "custo": 2700, "requer": "mochila2", "efeitos": {"preco": 1.25}},
	"mochila3": {"ramo": "carga", "nome": "Mochila absurda", "efeito": "Carrega 45 toneladas por viagem", "custo": 6000, "requer": "mochila2", "mochila": 45000.0},
	"mochila4": {"ramo": "carga", "nome": "Mochila ilegal", "efeito": "Carrega 130 toneladas por viagem", "custo": 52000, "requer": "mochila3", "mochila": 130000.0},
	"mochila5": {"ramo": "carga", "nome": "Mochila infinita", "efeito": "Carrega 350 toneladas. É quase infinito", "custo": 360000, "requer": "mochila4", "mochila": 350000.0},
	"fama": {"ramo": "carga", "nome": "Fama no bairro", "efeito": "Tudo vale 40% a mais na venda", "custo": 700000, "requer": "labia", "efeitos": {"preco": 1.4}},
	"elevador": {"ramo": "automacao", "nome": "Elevador de carga", "efeito": "Aperte E perto dele e a terra sobe sozinha. Montar com B custa R$ 1.500", "custo": 3600},
	"esteira": {"ramo": "automacao", "nome": "Esteira", "efeito": "Leva do elevador à venda, sem os 30% de frete. Montar custa R$ 3.500", "custo": 8500, "requer": "elevador"},
	"broca": {"ramo": "automacao", "nome": "Broca automática", "efeito": "Cava sozinha enquanto você olha. Montar com B custa R$ 18.000", "custo": 52000, "requer": "esteira"},
	"broca2": {"ramo": "automacao", "nome": "Broca nervosa", "efeito": "A broca cava três vezes mais rápido", "custo": 190000, "requer": "broca", "efeitos": {"broca": 3.0}},
	"motor": {"ramo": "automacao", "nome": "Motor de avião", "efeito": "O elevador anda duas vezes mais rápido", "custo": 40000, "requer": "elevador", "efeitos": {"elevador": 2.0}},
	"rolete": {"ramo": "automacao", "nome": "Rolete de patins", "efeito": "A esteira corre três vezes mais rápido", "custo": 23000, "requer": "esteira", "efeitos": {"esteira": 3.0}},
	"deposito": {"ramo": "automacao", "nome": "Caçamba extra", "efeito": "A broca guarda 180 toneladas em vez de 60", "custo": 100000, "requer": "broca", "efeitos": {"deposito": 3.0}},
	"broca3": {"ramo": "automacao", "nome": "Broca furiosa", "efeito": "A broca cava mais duas vezes mais rápido", "custo": 480000, "requer": "broca2", "efeitos": {"broca": 2.0}},
	"lanterna": {"ramo": "exploracao", "nome": "Lanterna", "efeito": "Ilumina o escuro. Liga e desliga com F", "custo": 480},
	"luvas": {"ramo": "exploracao", "nome": "Luvas de corda", "efeito": "Sobe e desce a escada duas vezes mais rápido", "custo": 1700, "requer": "lanterna", "efeitos": {"escada": 2.0}},
	"botas": {"ramo": "exploracao", "nome": "Botas com mola", "efeito": "Anda 25% mais rápido e pula mais alto", "custo": 3200, "requer": "luvas", "efeitos": {"anda": 1.25, "pulo": 1.25}},
	"farol": {"ramo": "exploracao", "nome": "Farol de caminhão", "efeito": "A lanterna ilumina o dobro da distância", "custo": 10000, "requer": "lanterna", "efeitos": {"luz": 2.0}},
	"faro": {"ramo": "exploracao", "nome": "Faro para tralha", "efeito": "Tralhas valem o dobro", "custo": 21000, "requer": "farol", "efeitos": {"tralha": 2.0}},
	"corda": {"ramo": "exploracao", "nome": "Corda de segurança", "efeito": "Voltar com R perde só 10% da carga", "custo": 7000, "requer": "luvas", "efeitos": {"resgate": 0.34}},
	"joelheira": {"ramo": "exploracao", "nome": "Joelheira de skate", "efeito": "Queda não deixa tonto nem espalha a carga", "custo": 5200, "requer": "botas", "efeitos": {"queda": 0.0}},
	"ima_tralha": {"ramo": "exploracao", "nome": "Ímã de geladeira", "efeito": "Puxa tralhas a 3 m, mesmo enterradas", "custo": 34000, "requer": "faro"},
	"jato": {"ramo": "voo", "nome": "Mochila a jato", "efeito": "Voe segurando Espaço no ar. Já vem com o tanque cheio", "custo": 27000},
	"tanque": {"ramo": "voo", "nome": "Tanque de caminhão", "efeito": "Leva 25 litros em vez de 10", "custo": 95000, "requer": "jato", "tanque": 25.0},
	"turbina": {"ramo": "voo", "nome": "Turbina de avião", "efeito": "Sobe 60% mais rápido com a mesma gasolina", "custo": 280000, "requer": "tanque", "efeitos": {"jato": 1.6}},
	"trevo": {"ramo": "voo", "nome": "Trevo de plástico", "efeito": "O dobro de golpes de sorte", "custo": 18000, "efeitos": {"sorte": 2.0}},
	"ima": {"ramo": "voo", "nome": "Faro para baú", "efeito": "Avisa de baús a 12 m, em vez de 6", "custo": 60000, "requer": "trevo", "efeitos": {"bau": 2.0}},
	"pe_cabra": {"ramo": "voo", "nome": "Pé de cabra", "efeito": "Baús pagam 50% a mais", "custo": 85000, "requer": "ima", "efeitos": {"premio": 1.5}},
	"ferradura": {"ramo": "voo", "nome": "Ferradura usada", "efeito": "Mais 50% de golpes de sorte", "custo": 150000, "requer": "trevo", "efeitos": {"sorte": 1.5}},
	"mistura": {"ramo": "voo", "nome": "Gasolina batizada", "efeito": "O jato gasta 35% menos", "custo": 45000, "requer": "jato", "efeitos": {"gasta": 0.65}},
	"flamingo": {"ramo": "loja", "nome": "Trio de flamingos", "efeito": "De plástico. Vigiam o gramado", "custo": 300},
	"caramelo": {"ramo": "loja", "nome": "Cachorro caramelo", "efeito": "Apareceu e ficou. O preço é a ração", "custo": 1200},
	"luzes": {"ramo": "loja", "nome": "Varal de luzes", "efeito": "Festa junina o ano inteiro", "custo": 3500},
	"piscina": {"ramo": "loja", "nome": "Piscina de plástico", "efeito": "O vizinho já está com a sunga", "custo": 9000},
}

## Onde a moeda para, em metros. Cada vez que você a alcança, ela cai para a próxima.
const MOEDA := [0.7, 1.8, 3.2, 5.0, 7.5, 10.5, 14.0, 18.0, 23.0, 29.0, 36.0, 43.0, 50.0, 58.0, 67.0, 76.0, 86.0, 97.0, 108.0, 119.0, 131.0, 144.0, 158.0, 171.0, 184.0, 195.8]
