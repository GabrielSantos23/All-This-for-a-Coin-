class_name Texts
## Falas e conversas do vizinho, o Edemilson, o segredo dele, falas do morador e as seis descobertas.

## Em ordem. "fundo" = metros já cavados; "tem" = melhoria comprada.
const VIZINHO := [
	{"fundo": 1.2, "fala": "Bom dia! Edemilson, da casa ao lado. Perdeu alguma coisa aí?"},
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
	{"tem": "retrato", "fala": "Pendurou o meu retrato? Escolhi o de regata boa"},
	{"tem": "banheira", "fala": "Vi passar uma banheira pela sua porta. Pela janela eu não vi nada"},
	{"buraco": 2, "fala": "Tapou tudo e está abrindo de novo? No mesmo lugar?"},
	{"buraco": 3, "fala": "Terceiro buraco. A prefeitura já mandou um cartão de Natal"},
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
	{"fala": "Você viu o mural? A rua inteira agora encomenda coisa do seu buraco", "respostas": [
		["Na paz", "Entrego tudo antes de anoitecer", "feliz", "Que serviço! O correio nunca chegou aqui de dia"],
		["Piada", "Frete grátis acima de dez metros", "feliz", "Ha! Eu ia pedir um sofá, mas acho que não passa"],
		["Ameaça", "Quem atrasar o pagamento vira encomenda", "susto", "Eu pago adiantado! Sempre paguei! Quer o recibo?"],
		["Deboche", "Você só pede minhoca", "bravo", "É para a horta! A horta é coisa séria!"]]},
	{"fala": "Ontem uma toupeira saiu do seu buraco com um saco nas costas", "respostas": [
		["Na paz", "Se passar de novo, me avisa?", "feliz", "Aviso. Ela me deu bom dia, achei que era da obra"],
		["Piada", "É a nova estagiária", "feliz", "Ah, bom. Achei ela esforçada"],
		["Ameaça", "E você deixou passar?", "susto", "Ela tinha garras! Eu tenho uma caneca!"],
		["Deboche", "Pelo menos ela trabalha", "joga", "Eu estou de férias desde 2009! Com orgulho!"]]},
	{"fala": "E a casa, está ficando boa? Da minha janela só vejo a cortina", "respostas": [
		["Na paz", "Passa lá para um café", "feliz", "Levo a caneca! Ela está sempre comigo mesmo"],
		["Piada", "Falta só o chão. O resto afundou", "feliz", "Chão é detalhe. Eu mesmo vivo em cima do muro"],
		["Ameaça", "Por que você olha a minha janela?", "vergonha", "Eu? Olho o céu! Sua janela é que fica na frente"],
		["Deboche", "Melhor que a sua, que é cheia de pinto", "vergonha", "DE BRINQUEDO! Fala baixo, tem criança na rua!"]]},
]

## Quem faz encomendas, e como agradece.
const CLIENTES := [
	{"nome": "Edemilson", "obrigado": "Chegou antes do pão! Você devia abrir uma firma"},
	{"nome": "Dona Cida", "obrigado": "Deus lhe pague. E eu também, que combinado é combinado"},
	{"nome": "Seu Nivaldo", "obrigado": "Veio com terra, mas veio. Nota dez"},
	{"nome": "Kauã", "obrigado": "Brabo! Vou contar para todo mundo de onde veio"},
	{"nome": "Irmã Lourdes", "obrigado": "Uma bênção. Não vou perguntar onde você cavou"},
	{"nome": "Osmar, o carteiro", "obrigado": "Pela primeira vez alguém entrega alguma coisa para mim"},
]
## Para que serve cada coisa que pedem.
const PEDIDOS := {
	"minhoca": "É para a horta. Ou para pescar. Depende de como elas se comportarem",
	"latinha": "Faço cortina com elas. Fica linda e faz um barulho terrível",
	"garrafa": "Vou pôr mensagens dentro. O mar é longe, mas eu tenho paciência",
	"trilobita": "Meu neto quer um bicho que não precise passear",
	"geodo": "Dizem que atrai energia boa. A conta de luz não baixou, mas eu insisto",
	"cogumelo": "A lâmpada do corredor queimou e eu não alcanço",
	"picolé": "Está calor e o sorveteiro mudou de rua",
	"fruta": "É para uma vitamina. Se piscar no copo, tudo bem",
	"relíquia": "Falta uma peça na minha estante. Ninguém precisa saber de qual século",
	"argila": "Vou fazer um vaso. Prometi para mim mesmo em 1996",
	"carvão": "Domingo tem churrasco. Está todo mundo convidado menos o síndico",
	"cobre": "Roubaram os fios da rua. Eu mesmo vou refazer, vi num vídeo",
	"ferro": "O portão caiu. Em cima do outro portão",
	"cristal": "Quero um lustre. A sala tem dois metros, mas eu quero um lustre",
	"gelo": "Aniversário das crianças. A geladeira fingiu que não ouviu",
	"safira": "Faz trinta anos que eu devo um anel. Está ficando chato",
	"musgo": "Para o presépio. Eu sei que é cedo, gosto de me adiantar",
	"âmbar": "Combina com o meu carro. O carro é marrom",
	"ouro": "Dente",
}

## A tevê da casa: [canal, o que está passando].
const CANAIS := [
	["Jornal da Rua", "Buraco engole mais uma varanda.\nDono da varanda pede calma"],
	["Previsão do Tempo", "Hoje: chuva de terra.\nAmanhã: terra"],
	["Canal Rural", "A minhoca:\nheroína ou turista?"],
	["Novela das Nove", "Reinaldo descobre\nque é adotado. E de corda"],
]

## O que ele deixa escapar quando o buraco não tem novidade, em ordem. Parece uma coisa; é a coleção de patinhos de borracha e pintinhos de corda.
const PISTAS := [
	"Se ouvir música lenta vindo da terra, é o encanamento. Encanamento romântico",
	"Só não cava para o lado de cá, combinado? Tenho uma coisa pessoal enterrada",
	"Hoje não posso conversar muito. Tenho uns amarelinhos me esperando lá embaixo",
	"Chegou encomenda para mim? Caixa discreta, sem remetente. É borracha. Para a obra",
	"Dormi mal. Passei a noite dando banho em um por um",
	"Tem uns que cabem na mão. O maior eu preciso abraçar. Falei alto?",
	"Luz vermelha é boa para relaxar. Me disseram. Um amigo",
	"Se apertar com jeitinho, ele faz um barulhinho. Estou falando do portão",
	"Sozinho? Eu nunca estou sozinho. Tenho quarenta e sete pintos. Digo, motivos. Quarenta e sete motivos para sorrir",
]
## Depois que você abriu a porta vermelha.
const DISFARCES := [
	"Bom dia! Você não viu nada. Eu também não",
	"A luz vermelha economiza energia, tá? É só isso",
	"O pessoal perguntou de você. Digo, os vizinhos. Os vizinhos perguntaram",
	"Se alguém perguntar, aquilo ali embaixo é uma adega",
	"Comprei mais um. Ele é bem comportado. Não conta para ninguém",
]
## Na sala dele, com ele sem saber onde enfiar a cara.
const FLAGRA := [
	{"fala": "VOCÊ? Por onde você entrou? Não. Não me diga que passou pela sala vermelha", "respostas": [
		["Na paz", "Passei. São lindos, de verdade", "vergonha", "Você achou? O pinto de cartola é o Reinaldo. DE BRINQUEDO! De dar corda!"],
		["Piada", "Passei. Um deles piscou para mim", "vergonha", "Foi o de óculos. Ele é assim com todo mundo. Que vergonha"],
		["Ameaça", "Passei. E tirei fotos", "vergonha", "Fotos não! Leva o baú! Leva a tevê! Só não conta para o síndico"],
		["Deboche", "Um homem desse tamanho brincando de pintinho?", "vergonha", "Não é brincar. É colecionar. Com banho, talco e música"]]},
	{"fala": "Pelo jeito que eu falava, o que você achou que tinha lá embaixo?", "respostas": [
		["Na paz", "Prefiro não responder na frente dos pintinhos", "vergonha", "Meu Deus. Eu contei para a rua inteira que coleciono pinto"],
		["Piada", "Uma academia. Bem particular", "feliz", "Eu bem que queria! Mas o halter não flutua"],
		["Ameaça", "O que todo mundo na rua acha", "vergonha", "Todo mundo? Até o padre? Por isso ele me benzeu duas vezes!"],
		["Deboche", "Nada tão grave quanto isto", "vergonha", "Eu sabia. Devia ter dito logo que era aquilo"]]},
	{"fala": "E as algemas. Deixa eu explicar as algemas", "respostas": [
		["Na paz", "Não precisa. Cada um educa como sabe", "vergonha", "É só o cantinho do castigo! Ele piou depois das dez!"],
		["Piada", "E o carcereiro? É de confiança?", "feliz", "O marujo? Durão. Mas aceita alpiste"],
		["Ameaça", "Explica para a polícia", "susto", "Foi ela que me vendeu! No bazar! Tenho nota!"],
		["Deboche", "Quanto maior a corrente, pior a desculpa", "vergonha", "A corrente é da bicicleta! Eu nem tenho bicicleta! Ai, meu Deus"]]},
	{"fala": "Você viu a tevê também? As fotos passam sozinhas, eu não consigo desligar", "respostas": [
		["Na paz", "A do aniversário é uma graça", "feliz", "Não é? Ele assoprou a vela. Com ajuda"],
		["Piada", "Na do banho você está ótimo", "vergonha", "Eu estava de regata! Eu sempre estou de regata!"],
		["Ameaça", "Vou mandar imprimir", "vergonha", "Então imprime a da praia. Na do banho eu saí com papada"],
		["Deboche", "Quem tira foto de pinto e põe na tevê?", "vergonha", "Dito assim fica horrível! São de corda! DE CORDA!"]]},
	{"fala": "Vamos combinar assim: o baú é seu e ninguém nunca viu um pinto aqui", "respostas": [
		["Na paz", "Seu segredo está seguro comigo", "feliz", "Você é uma boa pessoa. O Reinaldo também achou"],
		["Piada", "Que pinto? Eu só vi um cisne", "feliz", "Cisne! Boa! Chique e ninguém desconfia"],
		["Ameaça", "Por enquanto. Eu volto", "vergonha", "Volta de meia, então. Eles acordam com barulho"],
		["Deboche", "Meu silêncio custa o Reinaldo", "bravo", "O baú, sim. O Reinaldo, nunca! Eles são uma família!"]]},
]
## Entra na conversa do muro depois do flagra.
const DEPOIS := [
	{"fala": "Fala baixo. Você contou para alguém dos amarelinhos?", "respostas": [
		["Na paz", "Para ninguém. Como eles estão?", "feliz", "Limpinhos e cheirosos. O marujo mandou um quá, e o Reinaldo, um piu"],
		["Piada", "Só para o carteiro. E para o bairro", "vergonha", "Então foi por isso que ele me entregou pão velho!"],
		["Ameaça", "Ainda não. Está ficando caro ficar quieto", "susto", "Eu já dei o baú! Quer a minha regata também?"],
		["Deboche", "Piu", "vergonha", "Aqui fora, não! O muro tem ouvidos!"]]},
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
