class_name Texts
## Falas do vizinho e do morador, e as seis descobertas.

## Em ordem. "fundo" = metros já cavados; "tem" = melhoria comprada.
const VIZINHO := [
	{"fundo": 1.2, "fala": "Bom dia! Perdeu alguma coisa aí?"},
	{"fundo": 3.0, "fala": "Se for piscina, eu já trouxe a sunga"},
	{"tem": "pa", "fala": "Trocou a colher pela pá? Agora ficou sério"},
	{"fundo": 6.0, "fala": "Sua colher está fazendo falta no almoço, viu?"},
	{"fundo": 10.0, "fala": "Minha varanda inclinou um tiquinho. Coisa de umidade"},
	{"fundo": 15.0, "fala": "Chegou na pedra! Meu cunhado parou bem antes"},
	{"tem": "elevador", "fala": "Um elevador no quintal. O síndico vai adorar"},
	{"fundo": 24.0, "fala": "O carteiro perguntou se pode jogar as contas aí dentro"},
	{"fundo": 34.0, "fala": "Se achar a chave do meu carro, foi em 1994"},
	{"tem": "esteira", "fala": "Essa esteira faz bem para o joelho?"},
	{"fundo": 45.0, "fala": "Está saindo um ventinho daí. Desliguei o ar-condicionado"},
	{"tem": "britadeira", "fala": "Britadeira às sete da manhã. Eu já estava acordado mesmo"},
	{"tem": "broca", "fala": "Essa máquina me olhou feio. Eu pedi desculpa"},
	{"fundo": 62.0, "fala": "Meu poço secou, mas a água veio morna. Ganhei um chuveiro"},
	{"tem": "jato", "fala": "Passou voando no meu café. Bom dia para você também"},
	{"fundo": 80.0, "fala": "Saiu um vento gelado daí. Já guardei minha cerveja"},
	{"fundo": 122.0, "fala": "Um sapo que brilha apareceu na minha pia. É seu?"},
	{"fundo": 160.0, "fala": "Ouvi sinos lá embaixo. É do seu gosto ou veio com a casa?"},
	{"fundo": 178.0, "fala": "Alguém lá de baixo respondeu meu bom dia. Educadíssimo"},
	{"fundo": 194.0, "fala": "O chão está quentinho. A gata não sai mais daqui"},
	{"fim": true, "fala": "Bateu um ar quente aqui. Alguém deixou uma porta aberta?"},
]

const MORADOR := [
	"Opa, boa tarde. Cuidado que eu acabei de varrer",
	"Você é da obra? Demoraram, hein. Pedi em 1200 antes de Cristo",
	"Uma moeda? Passou por aqui, sim. Nem deu bom dia",
	"Aqui é ótimo. Sem trânsito, sem sol, sem vizinho",
	"De vez em quando cai uma latinha. A gente chama de chuva",
	"Se for descer mais, leve um casaco. Um casaco bem fino",
	"O gigante da porta? Gente boa. Só não bata antes das dez",
]

## Uma de cada, sempre no mesmo lugar.
const ACHADOS := [
	{"nome": "Dinossauro de plástico", "fala": "Extinto desde o Natal de 1998", "lugar": Vector3(1.5, -6.5, 1.6)},
	{"nome": "Controle remoto fossilizado", "fala": "Prova de que ele sempre some no sofá", "lugar": Vector3(-1.6, -21.0, 1.3)},
	{"nome": "Tiranossauro míope", "fala": "O meteoro? Ele jura que era um passarinho", "lugar": Vector3(1.7, -37.0, 0.2)},
	{"nome": "Telefone de disco", "fala": "Ainda dá linha. Era engano", "lugar": Vector3(-1.5, -54.0, 1.8)},
	{"nome": "Disco voador de bolso", "fala": "Estacionado há 300 anos. A multa está no vidro", "lugar": Vector3(1.6, -95.0, 1.5)},
	{"nome": "Estátua de você", "fala": "Três mil anos de idade. A colher é a mesma", "lugar": Vector3(-1.7, -179.0, 1.2)},
]
