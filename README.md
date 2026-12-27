# All This for a Coin

Você deixou cair uma moeda num buraquinho do quintal e decidiu cavar com uma colher. Jogo grátis em primeira pessoa, sozinho ou com até 4 amigos. Até a 1.0.1 ele se chamava Buraco Sem Fundo.

**[Baixar para Windows](https://github.com/GabrielSantos23/All-This-for-a-Coin-/releases/latest/download/AllThisForACoin.exe)** (um arquivo só, sem instalar)

![O quintal, com o buraco no meio](docs/quintal.jpg)

**Estado: as 6 etapas prontas, com uma expansão.** Sete ferramentas, seis camadas até 200 m, 57 melhorias, três máquinas, casa para mobiliar, encomendas da rua, eventos no buraco, loja com dinamite e enfeites, vizinho com quem conversar, mochila a jato, 21 baús, 37 conquistas, um lugar secreto em cada camada, até 5 pessoas na mesma sala, ajustes de gráficos, o final na porta gigante e, depois dele, um buraco novo com bônus.

## Jogar

Abra o `AllThisForACoin.exe`. O Windows pode avisar que não conhece o autor, porque o arquivo não é assinado: escolha "Mais informações" e "Executar assim mesmo". Quando sai versão nova, a tela inicial oferece a atualização.

Para rodar pelo código, use o Godot 4.8: `godot --path .`.

| Tecla | Ação |
|---|---|
| WASD, mouse | andar, olhar |
| Shift, Espaço | correr, pular |
| Botão esquerdo | cavar (segure) |
| E | vender, abrir a loja (na banca, sem carga) e as melhorias, conversar, mandar carga pelo elevador, pegar tralhas, ver a estante, guardar o que atrapalha a escavação (carrinho, trilhos, mamute, ruínas) |
| Tab | melhorias, de qualquer lugar: página Você e página Máquinas. Clique numa ferramenta que já é sua para voltar a usá-la |
| 1 a 7, roda do mouse | colher, pá, picareta, marreta, britadeira, maçarico, laser |
| 8, 9, 0 | dinamite, energético, rojão (da loja) |
| Segurar T | roda de gestos: o mouse ou 1 a 9 e 0 escolhe, soltar faz. Toca aqui e abraço precisam de outra pessoa fazendo o mesmo |
| Segurar C | puxar pela corda o amigo mais perto que está abaixo de você; quem é puxado solta com Espaço |
| Q | largar tudo da mochila num saco |
| G perto da escavadora | encher o tanque dela |
| Segurar X perto da escavadora | guardá-la com tudo dentro; B monta em outro lugar |
| F | lanterna |
| B | montar ou mudar uma máquina de lugar, pagando a obra; clique coloca |
| Espaço na escada | subir (S desce, A/D solta) |
| Segurar Espaço no ar | voar, com a mochila a jato e gasolina |
| Segurar R no buraco | voltar ao quintal perdendo 30% da terra |
| Esc | pausa: jogar com amigos, conquistas, ajustes e voltar à tela inicial |

## Jogar com amigos

1. Quem empresta o buraco abre **Jogar com amigos > Abrir sala**, na tela inicial ou no Esc, e manda o código de 16 letras.
2. Os outros digitam o código na mesma tela e entram. Cabem 5 pessoas, com a mesma versão do jogo.

- **O código é o endereço de quem abriu**, escrito em letras. Não há servidor nem cadastro, mas quem recebe o código consegue descobrir o IP: mande só para conhecidos.
- Para valer pela internet, o jogo pede ao roteador que abra a porta UDP 24565 (UPnP) e a fecha ao sair. Se ele recusar, ou se o provedor dividir o IP entre casas (CGNAT), a tela avisa que o código só vale na mesma rede. Saídas: abrir a porta à mão no roteador, ou usar uma rede virtual como Radmin VPN ou Tailscale e digitar o IP dela no lugar do código.
- Na primeira vez, o Windows pode perguntar se o jogo pode usar a rede: é preciso permitir.
- Cada pessoa além da primeira encarece as melhorias em 50% (`Balance.POR_PESSOA`): 1,5x com duas, 3x com cinco. O preço volta quando ela sai. Gasolina, obras e a loja da banca não mudam.
- De todos: dinheiro, melhorias, casa, encomendas, máquinas, buraco e moeda. De cada um: mochila, ferramenta na mão, gasolina e conquistas.
- O buraco da visita fica salvo e volta intacto quando ela sai. Só o dono da sala salva o buraco dividido.

## Decisões

- **GDScript basta para o terreno.** Grade de densidade de 0,5 m em blocos de 4 m, refeitos em outras threads. Nada extra foi instalado.
- As bordas da área de 16 x 16 m não cedem: elas são a parede do buraco.
- A escada desce sozinha e abre o próprio poço. A ponte é presa ao gramado, então cavar em volta não isola ninguém.
- Mochila cheia bloqueia a escavação, para nada se perder sem aviso. Tralhas não pesam.
- Queda e resgate tiram só terra; tralhas e dinheiro ficam.
- Cada material exige um nível de ferramenta: a pá para na pedra (15 m), a picareta e a marreta nas cavernas (45 m), a britadeira na geleira (80 m) e o maçarico na cidade perdida (160 m), que só o laser corta. A terra sempre vende, então nunca falta como ganhar dinheiro.
- Melhorias se compram de qualquer lugar com Tab, para não gastar uma viagem só para isso.
- O jogo salva a cada 20 s, em cada compra, na pausa e ao sair, em outra thread. Grava só os pontos cavados e mantém uma cópia anterior, usada se o arquivo estragar.
- A moeda foge quando fica exposta ou quando você chega bem perto, para ninguém passar por ela sem ver.
- O elevador pende de um pórtico apoiado no gramado e abre o próprio poço, então cavar embaixo não o deixa no ar. Ele acompanha o que for cavado a até 6 m, com qualquer ferramenta, e desce até encostar no chão.
- O elevador leva só carga. É preciso ir até a cabine (2,4 m, ou 4,8 m com o Braço de goleiro) e apertar E. Vai só o que ela aguenta; o resto fica na mochila, e a próxima carga espera ela voltar. Com a escavadora por perto, a vez é de quem está junto da cabine. A cabine não tem colisão, então não prende nem esmaga ninguém.
- Sem a esteira, o elevador fica com 30% da carga como frete. Com ela, paga o preço cheio.
- A ferramenta que abre a próxima camada custa menos que os luxos da camada em que você está. Assim, quem compra sempre o mais barato também passa.
- As mochilas vão de 4 t a 1.500 t, para levar uns 20 a 60 s cavando com a ferramenta da mesma fase. A cabine do elevador começa com 40 t por viagem.
- Melhorias da esteira aumentam o preço só do que passa por ela.
- Montar ou mudar o elevador, a esteira e a escavadora custa dinheiro toda vez (`Balance.OBRA`).
- A faixa branca marca os 16 x 16 m que cedem. A mira e um anel no chão dizem antes do golpe: anel inteiro cava; X não cava (fora da faixa, duro demais ou ocupado).
- **Bonecos** (`art/boneco.py`, `scripts/avatar.gd`): braço e perna dobram, há três mãos (aberta, punho, dedo) e o rosto pisca, ri, chora e faz força ao cavar. O chapéu traz o cabelo e dá a cor da barba. Barba, óculos, camisa e macacão se escolhem à parte, em Jogar com amigos. Cinco chapéus pedem uma conquista (`Avatar.PREMIO`).
- **Gestos** (`scripts/emote.gd`, `scripts/wheel.gd`): dez, dois deles em dupla. Nos em dupla, cada computador descobre sozinho que há alguém fazendo o mesmo a até 2,2 m e aproxima os dois. `Emote.pose` diz onde ficam mãos, cotovelos, joelhos, tronco, olhos e boca em cada instante, e a roda mostra você mesmo fazendo cada um. Enquanto dura, a câmera sai para trás e gira em volta de você; andar, pular ou cavar acaba com ele na hora. Os amigos veem o gesto no seu boneco. Só funciona com os pés no chão.
- **Sacos** (`scripts/sacks.gd`, `scripts/sack.gd`): Q larga tudo da mochila num saco à sua frente, maior quanto mais pesado. Ele fecha a passagem, não deixa cavar através dele e cai se cavarem embaixo. E pega o que couber, e só então dá para vender. Vale para todos na sala, fica no jogo salvo e não perde nada. Para não prender ninguém, só fica sólido depois que você sai de dentro. São 40 no máximo.
- E guarda o que fica no caminho da escavação (`scripts/decor.gd`): carrinho, trilhos, escoras, mamute, ruínas e cogumelos gigantes. Não paga nada, vale para todos na sala e fica no jogo salvo. Baú aberto some sozinho.
- **Eventos** (`scripts/events.gd`): a cada 170 a 300 s, com alguém abaixo de 6 m, sai um: desabamento, gás, veio de ouro, enchente ou toupeira. O dono da sala sorteia. Nenhum fecha caminho nem tira dinheiro. A toupeira leva um quarto da mochila ou um saco largado; três golpes trazem tudo de volta, com brinde. No veio de ouro cada pessoa tem a própria parte.
- **Encomendas** (`scripts/board.gd`): três papéis no mural. Pagam 2,5 vezes o preço da banca mais uma gorjeta que cresce com a profundidade. Pedem coisas de qualquer camada já alcançada, para dar motivo de voltar. Vender na banca não leva o que uma encomenda aceita pede. Passou do prazo, você recebe o preço normal pelo que já entregou.
- **Em grupo** (`scripts/crew.gd`): sete pedregulhos pedem duas pessoas batendo com menos de 1 s de diferença, ou uma dinamite, para quem joga só. A corrida conta os quilos cavados em 2 minutos e não muda o dinheiro.
- **Casa** (`scripts/home.gd`): fica no alto, longe do mapa, e a porta do quintal leva até lá. São 14 móveis em lugar fixo, uma estante de troféus (um por conquista, de quem está neste computador) e uma de lembranças, que paga R$ 60.000 com uma tralha de cada. Os móveis não ajudam a cavar e não encarecem com a turma.
- **Tapar o buraco** (`scripts/refill.gd`, `Game.refill`): depois do final, no cartão ou no monte de terra. Zera dinheiro, melhorias, máquinas e terreno. Mantém casa, enfeites, lembranças, descobertas e conquistas, e soma um bônus de `Balance.HERANCA`. Cada buraco sorteia outro terreno e outra cor de terra; o buraco 1 é o de sempre, então os jogos salvos continuam valendo. Só o dono da sala pode, e as visitas vão junto.
- Cores sóbrias: saturação geral em 78%, com terra, grama, céu e neblina mais apagados. Só minério e avisos continuam vivos, porque são o que você procura.
- O dia dura 8 minutos e a noite, 3 (`scripts/day.gd`). O relógio é o tempo de jogo, que já ficava salvo; na sala com amigos vale a hora do dono. De noite acendem postes e janelas, e o quintal continua claro o bastante para cavar sem lanterna. Abaixo de uns 10 m a hora do dia quase não muda nada.
- São duas ruas iguais por dentro (`scripts/street.gd`), uma girada meia volta. Os carros somem dentro dos túneis. O anel de morros é uma malha só, calculada por `Hills.height`, e a cidade do sul usa a mesma conta para pôr cada casa no chão.
- Paredes, telhas, tijolos, pedras e asfalto têm textura própria, escolhida pelo nome da cor em `Models.SKIN`.
- A tela inicial mostra o seu quintal salvo, com o jogo parado e só a rua andando (`scripts/opening.gd`). "Começar de novo" fica só nela, longe da pausa.
- Nos menus só há um item aceso: passar o mouse leva o foco junto, como as setas.
- A conversa com o vizinho é só visual. Assuntos, tons e reações ficam em `Texts.PAPOS`.
- Acertar um amigo com a ferramenta o derruba por 2,4 s, e ele fica 2 s sem poder cair de novo. Ele não perde nada. Cada computador simula o boneco mole por conta própria, puxado para a posição real.
- A dinamite quebra qualquer material, mas o que não cabe na mochila se perde.
- Baú aberto encolhe e some.
- A escavadora cava embaixo de si e desce junto. Ninguém mais cava no chão que a sustenta. Se estiver a até 6 m do elevador, ela mesma despacha o que cavou; senão, guarda até encher.
- Ela começa ruim: 90 kg/s, 6 t de depósito e só até a pedra. Três motores multiplicam a velocidade por 27, e três pontas a levam até a cidade perdida.
- A gasolina dela não pode irritar: um tanque dura 8 minutos, R$ 1.200 enchem tudo com uma tecla, e sem gasolina ela segue no pedal, a 30% da velocidade, em vez de parar. Mais tarde, a mangueira abastece sozinha.
- Vetores do GDScript são compartilhados, não copiados: tudo que vai para outra thread leva `duplicate()`.
- Visual de desenho animado: formas gordinhas, luz em degraus, cores fortes e contorno de tinta feito em tela cheia (`shaders/ink.gdshader`). O menu usa a mesma tinta.
- Mãos em luvas de jardinagem, com risco de tinta entre os dedos, e ferramentas de cabeça grande e quinas claras. Elas têm luz própria, para não sumir no escuro nem estourar no sol. Os braços acompanham o golpe: as poses ficam em `scripts/hands.gd`. Na picareta, a mão direita fica perto da cabeça e escorrega até a esquerda na descida, como num golpe real. O pulso dobra no máximo 24°; passou disso, é o cotovelo que se mexe. Depois de mudar a pose "pronta", gere as ferramentas de novo no Blender: ela define por onde a mão segura.
- As formas são simples de propósito; a riqueza vem de textura, luz e vegetação. As texturas são pintadas por `tools/make_textures.py` e escolhidas pelo nome da cor do Blender (`scripts/models.gd`).
- O tipo de cada ponto do terreno vai ao shader numa grade 3D (`shaders/ground.gdshader`): cada material tem o próprio desenho e a divisa entre dois é recortada, sem borrão.
- O gramado são 24 mil tufos em 16 quadros. Some onde o chão de cima foi cavado e debaixo da passarela do elevador (`scripts/lawn.gd`).
- Sombra de contato, brilho e neblina se ligam em "Efeitos de luz" nos ajustes. Cada profundidade tem cor de luz e de neblina em `AMBIENT` (`scripts/main.gd`).
- O serrilhado é tratado com SMAA. Com MSAA, a profundidade sai listrada na RX 6500 XT e estraga o contorno.
- Cada descoberta tem lugar fixo, entre 6 e 180 m. A 7 m dela, o jogo avisa que a ferramenta tremeu.
- As falas ficam em `data/texts.gd`. Embaixo da terra, o vizinho grita de vez em quando.
- Ninguém cava embaixo da casa do morador nem monta máquina em cima dela. Ruínas sem chão caem.
- As malhas prontas entram no jogo aos poucos, até 3 ms por quadro. Entregar tudo de uma vez causava travadas de 13 ms.
- A última moeda fica em pé a 195,8 m, na frente da porta.
- Na cena final (uns 18 s), o jogador anda e olha sozinho, para ver a moeda cair. O jogo salva logo no começo dela: quem fechar no meio volta com a porta aberta. Depois do cartão final, a partida continua.
- Uma parede invisível na beirada impede cair no magma. Ninguém cava o chão da porta nem monta máquina em cima dela.
- Os ajustes ficam em `user://ajustes.cfg`, fora do jogo salvo, e sobrevivem a "Começar de novo". Valor estragado volta ao padrão.
- Cada camada tem seu som de fundo, misturado pela profundidade. A música é o radinho do vizinho: só se ouve perto do muro e tem volume próprio nos ajustes.
- O buraco passou de 120 para 200 m, com geleira (80 m) e selva (120 m). Jogos salvos da versão de 120 m não abrem: o mapa é outro. Os da 1.0.0 e da 1.0.1 abrem normalmente.
- Com gasolina, Espaço nunca agarra a escada; sem gasolina, ela volta a servir. O jato não passa do muro do quintal.
- **O segredo do vizinho** (`scripts/bunker.gd`, modelos em `art/bunker.py`): uma gruta aberta a 7 m, no lado oeste, com uma porta vermelha. Atrás dela há um corredor, a sala dos patinhos de borracha e pintinhos de corda (com o Reinaldo, o cantinho do castigo e a tevê de fotos) e a casa dele. O vizinho se chama Edemilson. Ele só conversa sobre isso cara a cara; depois da conversa, o baú da sala paga R$ 1.200 e as falas no muro mudam. As pistas de duplo sentido entram na conversa normal.
- A gruta é cavada no mundo de nascença. Jogo salvo antigo abre com ela e sem perder nada: vale sempre o ponto mais cavado entre os dois. Por isso `tests/medir.gd` tem um número novo. O mesmo vale para as grutas das outras camadas.
- **Um esconderijo por camada** (`scripts/den.gd`, modelos em `art/esconderijos.py`): bar a 24 m, baile a 58 m, sauna a 94 m, cartório a 134 m e achados e perdidos a 184 m, cada um com um morador que conversa e um baú. As falas ficam em `Den.PLACES`, os lugares em `Terrain.DENS`. O que eles e o bunker têm em comum fica em `scripts/hideout.gd`.
- As fotos da tevê saem de `tools/tv_photos.gd`, com os modelos do próprio jogo. Mudou o Edemilson ou o Reinaldo? Rode de novo.
- Cada pessoa abre a porta por si, e o vizinho muda de lugar só na tela de quem entrou.
- Um baú paga uma vez só e às vezes traz gasolina ou 25 s de fúria (cavar em dobro). A 6 m ele faz um bipe.
- As conquistas ficam em `user://conquistas.cfg`, por computador, e sobrevivem a "Começar de novo".
- Com amigos na sala o menu não para o jogo: só os seus controles esperam.
- Em rede, cada um cava na hora e avisa os outros. Um ponto do terreno só diminui, então a ordem das mensagens não importa e todos chegam ao mesmo buraco. Dinheiro, compras, baús e máquinas quem decide é o dono da sala.
- Preços: `data/balance.gd`. Sons gerados por `tools/make_sounds.py`, sem gastar créditos.
- Trinta lofis tocam ao fundo em ordem sorteada, sem repetir antes de todos passarem; perto do radinho do vizinho eles dão lugar ao dele. `tools/make_music.sh` baixa e iguala a altura de todos.
- Quem joga pode pôr as próprias músicas em `user://musicas` (Ajustes, "Escolher as músicas"). A pasta é relida quando a janela volta ao foco. Elas não vão dentro do jogo.
- **Mídia de terceiros** (`user://midia`: `baile.ogg`, `baile.ogv`, `radinho.ogg`): a música e o telão do BAILE DO FUNGO e a do radinho do vizinho (`scripts/radio.gd`). Não há licença para redistribuir, então ficam fora do repositório e do `.exe`; sem elas, toca o lofi e o telão não aparece. `tools/make_media.sh` converte os originais. Para um amigo ter o mesmo, ele precisa dos três arquivos na pasta dele.
- O radinho toca em loop enquanto há alguém a até 12 m. Quando todos passam de 17 m, ele para, e depois segue de onde estava. O dono da sala marca o tempo e avisa os outros, então todos ouvem o mesmo trecho. Os cogumelos pulam a 135 batidas por minuto, seguindo a posição da música.

## Atualizações

- `scripts/updater.gd` pergunta ao GitHub, uma vez por sessão e na tela inicial, qual é a última versão. Só baixa se o jogador clicar, confere o SHA-256 que o GitHub informa e troca o `.exe` quando o jogo fecha. Os jogos salvos ficam em outra pasta e não mudam.
- `tools/release.sh 1.1.0 "o que mudou"` exporta, marca a versão e publica. O atualizador procura `AllThisForACoin.exe`. O mesmo arquivo sobe também como `BuracoSemFundo.exe`, o nome que a 1.0.0 e a 1.0.1 procuram.
- O atualizador acha o repositório pelo número, então ele pode mudar de nome. Isso vale da 1.2.1 em diante: até a 1.2.0, só o nome `buraco-sem-fundo` é aceito.
- A pasta dos jogos salvos (`Buraco Sem Fundo`) ficou com o nome antigo de propósito: mudá-la perderia o buraco de quem já joga.
- Mudou as mensagens de rede? Suba `VERSION` em `scripts/net.gd`, para versões diferentes não entrarem na mesma sala.

## Exportar

Presets em `export_presets.cfg`, com os modelos de exportação do Godot 4.8 instalados:

- `godot --path . --export-release Windows` cria `build/AllThisForACoin.exe`, um arquivo só. Sem `--headless`: os shaders são preparados na placa de vídeo.
- `godot --path . --export-release Teste` cria `build/teste/teste.exe`, com os testes dentro. Ponha ao lado um `override.cfg` com `[application]` e `run/main_scene="res://tests/auto.tscn"` e rode `teste.console.exe -- novo`. Os erros de "save PNG" são esperados: não dá para gravar fotos dentro do executável.
- O `.exe` não é assinado, então o Windows pode avisar que não conhece o autor.

## Medidas (executável, RX 6500 XT, 1080p, sem vsync)

| O quê | Alta | Baixa |
|---|---|---|
| Quintal parado, com a rua | 210 FPS, pior quadro 8,6 ms | 657 FPS, pior quadro 2,8 ms |
| Britadeira na terra, 10 s | 232 FPS, pior quadro 8,5 ms | 492 FPS, pior quadro 7,8 ms |
| Britadeira e as três máquinas nas cavernas, 14 s | 218 FPS, pior quadro 10,1 ms | 548 FPS, pior quadro 11,1 ms |
| Beirada do magma, 5 s | 339 FPS, pior quadro 5,7 ms | 874 FPS, pior quadro 2,0 ms |
| Refazer um bloco (outra thread) | máximo 4,6 ms | |
| Aplicar as malhas (thread principal) | máximo 3,7 ms | |
| Montar o jogo ao abrir | cerca de 1,5 s | |
| Fechar, já salvo | 0,3 s | |

A tabela é da 1.4.0. Na 1.5.0, medida pelo editor e só na qualidade alta: quintal 192 FPS, britadeira na terra 202, três máquinas nas cavernas 171, desabamento 169, enchente 188, casa mobiliada 224, baile com o telão ligado 258. Nas cavernas, 2 de 2.400 quadros passaram de 16,7 ms (17,3 ms).

Um quadro de 60 FPS dura 16,7 ms: na tabela, nenhum passou disso. Uma rodada de cada; o tempo de fechar é de antes das texturas e do gramado.

- Quem limita é a placa de vídeo, não os scripts. `tests/run.sh custo` desliga uma parte por vez e diz quanto cada uma pesa.
- Sombra de contato, brilho e neblina são calculados em resolução menor (`project.godot`). A grama tem menos folhas depois de 13 m. Rua, nuvens, morros e tralhas enterradas não fazem sombra.
- O mundo nasce em várias threads e fica guardado: reabrir o buraco não refaz a conta. `medir.gd` confere que ele nunca muda, porque o jogo salvo guarda só a diferença.
- Tralha só é conferida perto do jogador ou onde alguém cavou.

## Ritmo simulado

Partidas inteiras de um robô, três por coluna, com sorteios diferentes. As duas rápidas cavam sem hesitar e já têm os eventos da 1.5.0; o segundo buraco começa com a vantagem de preço. A lenta cava metade do tempo e demora mais na loja; ela é da 1.4.0, sem eventos e com o elevador antigo, e não foi refeita: hoje leva mais. Uma pessoa deve ficar perto do lento ou acima dele. Medianas:

| Marco | Rápido | Rápido, segundo buraco | Lento (1.4.0) |
|---|---|---|---|
| Pá | 25 s | 25 s | 55 s |
| Picareta | 1 min 52 s | 1 min 51 s | 3 min 39 s |
| Elevador | 2 min 21 s | 1 min 53 s | 4 min 57 s |
| Pedra, 15 m | 1 min 44 s | 1 min 43 s | 3 min 25 s |
| Cavernas, 45 m | 4 min 47 s | 4 min 23 s | 8 min 9 s |
| Esteira | 4 min 5 s | 3 min 24 s | 8 min 14 s |
| Escavadora | 4 min 22 s | 3 min 39 s | 9 min 25 s |
| Britadeira | 16 min 27 s | 10 min 41 s | 22 min 3 s |
| Mochila a jato | 18 min 57 s | 13 min 18 s | 27 min 14 s |
| Geleira, 80 m | 19 min 15 s | 13 min 25 s | 27 min 57 s |
| Maçarico | 22 min 26 s | 17 min 52 s | 32 min 31 s |
| Selva, 120 m | 24 min 28 s | 20 min 21 s | 36 min 17 s |
| Laser | 27 min 4 s | 21 min 17 s | 39 min 4 s |
| Cidade perdida, 160 m | 27 min 26 s | 22 min 24 s | 39 min 21 s |
| Última moeda, 195,8 m | 28 min 23 s | 23 min 6 s | 39 min 59 s |

- Chegar ao fim leva cerca de 2 vezes o que levava na 1.0.1 (10 e 17 min). Mochilas três a quatro vezes maiores que as da 1.3.0 cortaram as idas à banca de 13 para 4 ou 5; o ritmo lento ficou igual. As melhorias mais caras não são necessárias para isso: comprar tudo leva bem mais.
- A meta é uma compra a cada 30 a 90 s. Nas três partidas rápidas com eventos, 110 das 121 compras vieram em até 90 s; a maior espera foi de 247 s. Ir até a cabine e levar só o que ela aguenta fez a partida rápida passar de 18 para 28 min.
- O robô compra sempre o mais barato, não conversa, não usa a loja nem o jato, e às vezes se enrosca (82 resgates nas três partidas com eventos e 83 no segundo buraco: ele não abre caminho até a cabine quando há parede no meio).

Para repetir: `tests/run.sh ritmo [lento] 1 > r1.txt` (o número é o sorteio) e `python tests/ritmo.py r1.txt r2.txt ...`.

## Modelos

`art/gerar.py` cria tudo no Blender, grava `art/modelos.blend` e exporta para `assets/models/`. No console Python do Blender:

```python
p = r"<pasta do projeto>/art/gerar.py"
exec(open(p, encoding="utf-8").read(), {"__file__": p})
```

Mude os scripts em `art/`, não o `.blend`: ele é refeito a cada execução.

## Testes

- `tests/run.sh`: controles com teclas reais, máquinas e suas melhorias, escavadora e salvamento
- `tests/run.sh inicio`: tela inicial, do primeiro jogo ao recomeço
- `tests/run.sh quintal`: vizinho e conversa, loja, morador, descobertas, estante e ruínas
- `tests/run.sh final`: da última moeda ao cartão final, e reabrir depois
- `tests/run.sh segredo`: gruta, porta vermelha, sala, conversa com o vizinho, baú, saída e jogo salvo lá dentro
- `tests/run.sh esconderijos`: as cinco salas das camadas de baixo, da gruta ao baú, e o jogo salvo lá dentro
- `tests/run.sh radinho`: começa ao chegar, para sem ninguém, segue de onde estava e recomeça no fim
- `tests/run.sh novo`: baús, loja, ferramentas por camada, objetos guardados, jato, cogumelos, embalo, conquistas, menus, gráficos e código da sala
- `tests/run.sh eventos`: os cinco eventos, do aviso ao fim, e trinta seguidos sem prender ninguém
- `tests/run.sh turma`: mural, pedregulho, corrida e corda, sozinho
- `tests/run.sh turma2 [janela]`: o mesmo com dois jogos na sala, gestos em dupla e a troca de buraco com a visita dentro
- `tests/run.sh casa`: porta, catálogo, móveis, estantes, tapar o buraco, queda de luz no meio e o editor de roupa
- `tests/run.sh coop [janela]`: dois jogos na mesma sala, da entrada ao final, conferindo que o buraco é igual nos dois
- `tests/run.sh cheia`: seis jogos ao mesmo tempo, cinco entram na sala e o sexto fica de fora
- `tests/run.sh bonecos`: os bonecos com cada ferramenta
- `tests/run.sh gestos`: fotos de cada gesto em cinco momentos, tombos, a roda e as caras do vizinho
- `tests/run.sh maos [ferramenta]`: o golpe de cada ferramenta em 12 quadros
- `tests/run.sh fotos`: imagens de cada lugar em `tests/shots/`
- `tests/run.sh ritmo [lento] [eventos] [heranca] [sorteio]`: tempo até cada compra, com eventos ligados ou no segundo buraco; `tests/ritmo.py` resume várias rodadas
- `teste.console.exe -- atualiza`: no executável de teste com versão menor que a publicada, baixa a do GitHub e reinicia nela; apague o `override.cfg` assim que ele abrir
- `tests/run.sh custo`: quanto cada parte da imagem e cada script pesa; rode sozinho
- `tests/run.sh fps [baixa]`: desempenho na qualidade alta ou na baixa; rode sozinho
- `godot --headless --path . --script res://tests/medir.gd`: custo de cavar e checagem da malha

Fonte Baloo 2 sob licença OFL (`assets/fonts/OFL.txt`).

Músicas de HoliznaCC0, em domínio público (CC0): [Chill Beats](https://opengameart.org/content/chill-beats-collection) e [Happy Lo-Fi](https://opengameart.org/content/happy-lo-fi-lofi-collection).

Músicas de [Purrple Cat](https://purrplecat.com), licença [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), com volume e formato ajustados, de [opengameart.org/users/purrplecat](https://opengameart.org/users/purrplecat): Beach Resort, Bookworm, Box of Kittens, Cloud Watching, Coffee Jelly, Getting a Haircut, It's Going to Be a Good Day, Just Relax, Let's Go Shopping, Loading Screen, My Cookie Fell Apart, Opening the Window for Some Fresh Air, Saturday Morning, Squeaky Computer Chair, Stale Cookies Still Taste Pretty Good, Tiny Ballerina, Turtle Sandbox e Walking to the Park at 3 AM. O crédito também aparece no jogo, na tela Músicas: a licença exige.
