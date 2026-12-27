class_name Texts
## Falas e conversas do vizinho, falas do morador e as seis descobertas.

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

## Conversas com o vizinho: ele fala, você escolhe o tom. Cada resposta é [tom, sua fala, humor dele, réplica].
## Humores: "feliz", "bravo", "susto", "triste" e "joga" (o café). Nada disso muda o jogo.
const PAPOS := [
	{"fala": "Bom dia! Esse buraco aí tem alvará?", "respostas": [
		["Na paz", "Bom dia! Quer um café para acompanhar?", "feliz", "Já estou no terceiro. Mas aceito o quarto!"],
		["Piada", "O alvará caiu lá dentro. Estou procurando", "feliz", "Ha! Avisa quando achar. O meu também sumiu"],
		["Ameaça", "Sempre cabe mais um lá embaixo", "susto", "Eu não vi nada! Nem estava aqui!"],
		["Deboche", "Tem. Está no nome da sua mãe", "joga", "Olha o respeito! Lá se foi o meu café"]]},
	{"fala": "Minha parede rachou. Você sabe de alguma coisa?", "respostas": [
		["Na paz", "Desculpa. Eu ajudo a consertar no domingo", "feliz", "Domingo tem churrasco. Traz a colher de pedreiro!"],
		["Piada", "Rachou? Isso é ventilação natural", "feliz", "Agora que você falou, está mais fresquinho"],
		["Ameaça", "A próxima a rachar pode ser a do quarto", "susto", "Vou dormir na sala. Boa noite. São dez da manhã"],
		["Deboche", "Parede fraca, dono fraco", "bravo", "Fraco? Eu levantei esse muro com estas mãos!"]]},
	{"fala": "Dá para cavar mais baixo? Digo, com menos barulho?", "respostas": [
		["Na paz", "Claro. Vou pisar de meia", "feliz", "Que gentileza. Vou até aumentar o radinho"],
		["Piada", "Mais baixo é exatamente o plano", "feliz", "Essa eu vou contar para o meu cunhado"],
		["Ameaça", "Reclama de novo e eu troco pela dinamite", "susto", "Barulho? Que barulho? Que silêncio gostoso!"],
		["Deboche", "O quê? Não ouvi, estou cavando", "joga", "Então sente o cheiro do café!"]]},
	{"fala": "Vi você conversando com uma moeda ontem", "respostas": [
		["Na paz", "Ela é tudo que eu tenho", "triste", "Poxa. Agora eu fiquei emocionado"],
		["Piada", "Conversando, não. Negociando", "feliz", "E ela aceitou parcelar?"],
		["Ameaça", "Quem viu demais não vê mais nada", "susto", "Eu sou míope! Muito míope! Quem é você?"],
		["Deboche", "Melhor papo que o seu ela tem", "bravo", "Eu converso com esse muro e ele me adora!"]]},
	{"fala": "Quando fechar o buraco, posso ficar com a colher?", "respostas": [
		["Na paz", "É sua. Com dedicatória", "feliz", "Vou pôr na parede. Na que sobrou"],
		["Piada", "Só se vier com o iogurte", "feliz", "Tenho de morango. Negócio fechado!"],
		["Ameaça", "A colher escolhe o dono. E ela está com fome", "susto", "Pode ficar! Eu como de garfo!"],
		["Deboche", "Compra a sua, pão-duro", "joga", "Pão-duro? Toma aqui, é de graça!"]]},
	{"fala": "Seu quintal está afundando o valor da rua, sabia?", "respostas": [
		["Na paz", "Quando eu terminar, planto um jardim", "feliz", "Com jabuticabeira? Então pode cavar!"],
		["Piada", "Pelo contrário. Virou imóvel com subsolo", "feliz", "Subsolo valoriza! Vou cavar o meu também"],
		["Ameaça", "Sua casa também pode ganhar um subsolo", "susto", "Não precisa! Ela está ótima do jeito que está!"],
		["Deboche", "O que desvaloriza é a sua regata", "bravo", "Essa regata é de 1987! É patrimônio!"]]},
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

## O que E guarda para liberar a escavação: [aviso, comentário depois].
const GUARDAR := {
	"vagonete": ["Guardar o carrinho", "Carrinho guardado no bolso. Não pergunte como"],
	"trilho": ["Guardar os trilhos", "Trilhos guardados. O trem das 18h foi cancelado"],
	"escora": ["Guardar as escoras", "Escoras guardadas. O teto disse que se vira"],
	"mamute": ["Guardar o mamute", "Mamute guardado. Ele esperou 10 mil anos, espera mais um pouco"],
	"arco": ["Guardar o arco", "Arco guardado. Três mil anos em pé, até você chegar"],
	"idolo": ["Guardar o ídolo", "Ídolo guardado. Se der azar, você já sabe o motivo"],
	"coluna": ["Guardar a coluna", "Coluna guardada. A sua agradece se você não repetir"],
	"anfora": ["Guardar a ânfora", "Ânfora guardada. O vinho venceu faz tempo"],
	"trampolim": ["Colher o cogumelo", "Cogumelo colhido. Não coma"],
}

## Uma de cada, sempre no mesmo lugar.
const ACHADOS := [
	{"nome": "Dinossauro de plástico", "fala": "Extinto desde o Natal de 1998", "lugar": Vector3(1.5, -6.5, 1.6)},
	{"nome": "Controle remoto fossilizado", "fala": "Prova de que ele sempre some no sofá", "lugar": Vector3(-1.6, -21.0, 1.3)},
	{"nome": "Tiranossauro míope", "fala": "O meteoro? Ele jura que era um passarinho", "lugar": Vector3(1.7, -37.0, 0.2)},
	{"nome": "Telefone de disco", "fala": "Ainda dá linha. Era engano", "lugar": Vector3(-1.5, -54.0, 1.8)},
	{"nome": "Disco voador de bolso", "fala": "Estacionado há 300 anos. A multa está no vidro", "lugar": Vector3(1.6, -95.0, 1.5)},
	{"nome": "Estátua de você", "fala": "Três mil anos de idade. A colher é a mesma", "lugar": Vector3(-1.7, -179.0, 1.2)},
]
