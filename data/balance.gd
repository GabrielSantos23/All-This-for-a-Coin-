class_name Balance
## Todos os preços e valores do jogo ficam aqui.

const JOGADOR := {
	"anda": 4.2,              # m/s
	"corre": 6.8,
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

## "forca" é o quanto cada golpe desgasta em terra de dureza 1 (1 = arranca tudo no centro).
## "impacto" é a fração do golpe em que a ferramenta acerta o chão.
const FERRAMENTAS := {
	"colher": {"nome": "Colher", "alcance": 3.0, "raio": 0.62, "forca": 0.08, "golpe": 0.34, "impacto": 0.45, "tremor": 0.15},
	"pa": {"nome": "Pá", "alcance": 3.5, "raio": 0.95, "forca": 0.2, "golpe": 0.62, "impacto": 0.5, "tremor": 0.55},
}

## Quilos por m³ e preço por quilo.
const MATERIAIS := {
	"terra": {"nome": "terra", "dureza": 1.0, "peso": 1000.0, "preco": 0.12},
	"argila": {"nome": "argila", "dureza": 1.5, "peso": 1200.0, "preco": 0.2},
	"pedra": {"nome": "pedra", "dureza": 6.0, "peso": 1600.0, "preco": 0.3},
}

## Tralhas enterradas: preço de cada uma e quantas existem na camada de terra.
const TRALHAS := {
	"minhoca": {"nome": "Minhoca", "preco": 2, "qtd": 60},
	"latinha": {"nome": "Latinha", "preco": 5, "qtd": 50},
	"garrafa": {"nome": "Garrafa", "preco": 9, "qtd": 24},
}

const MOCHILA := 400.0        # kg no começo

## Ordem em que a bancada oferece as compras.
const MELHORIAS := [
	{"id": "pa", "nome": "Pá", "efeito": "Tira muito mais terra por golpe", "custo": 80},
	{"id": "mochila", "nome": "Mochila maior", "efeito": "Carrega 1200 kg por viagem", "custo": 150, "mochila": 1200.0},
	{"id": "mochila2", "nome": "Mochila enorme", "efeito": "Carrega 3000 kg por viagem", "custo": 500, "mochila": 3000.0},
]

## Onde a moeda para, em metros. Cada vez que você a alcança, ela cai para a próxima.
const MOEDA := [0.7, 1.8, 3.2, 5.0, 7.5, 10.5, 14.0]
