# Buraco Sem Fundo

Você deixou cair uma moeda num buraquinho do quintal e decidiu cavar com uma colher. Godot 4.8, GDScript.

**Estado: as 6 etapas prontas, com uma expansão.** Quatro ferramentas, seis camadas até 200 m, 30 melhorias, três máquinas, mochila a jato, 15 baús, 26 conquistas, até 4 pessoas na mesma sala, ajustes de gráficos e o final na porta gigante.

## Jogar

Abra `build/BuracoSemFundo.exe` (veja [Exportar](#exportar)) ou rode `godot --path .`.

| Tecla | Ação |
|---|---|
| WASD, mouse | andar, olhar |
| Shift, Espaço | correr, pular |
| Botão esquerdo | cavar (segure) |
| E | vender, abrir melhorias, conversar, pegar tralhas, ver a estante |
| Tab | melhorias, de qualquer lugar |
| 1 a 4 | colher, pá, picareta, britadeira |
| F | lanterna |
| B | construir ou mudar uma máquina de lugar; clique coloca |
| Espaço na escada | subir (S desce, A/D solta) |
| Segurar Espaço no ar | voar, com a mochila a jato e gasolina |
| Segurar R no buraco | voltar ao quintal perdendo 30% da terra |
| Esc | menu: jogar com amigos, conquistas, ajustes e gráficos |

## Jogar com amigos

1. Quem empresta o buraco abre **Esc > Jogar com amigos > Abrir sala** e manda o código de 16 letras.
2. Os outros digitam o código na mesma tela e entram. Cabem 4 pessoas, com a mesma versão do jogo.

- **O código é o endereço de quem abriu**, escrito em letras. Não há servidor nem cadastro, mas quem recebe o código consegue descobrir o IP: mande só para conhecidos.
- Para valer pela internet, o jogo pede ao roteador que abra a porta UDP 24565 (UPnP) e a fecha ao sair. Se ele recusar, ou se o provedor dividir o IP entre casas (CGNAT), a tela avisa que o código só vale na mesma rede. Saídas: abrir a porta à mão no roteador, ou usar uma rede virtual como Radmin VPN ou Tailscale e digitar o IP dela no lugar do código.
- Na primeira vez, o Windows pode perguntar se o jogo pode usar a rede: é preciso permitir.
- De todos: dinheiro, melhorias, máquinas, buraco e moeda. De cada um: mochila, ferramenta na mão, gasolina e conquistas.
- O buraco da visita fica salvo e volta intacto quando ela sai. Só o dono da sala salva o buraco dividido.

## Decisões

- **GDScript basta para o terreno.** Grade de densidade de 0,5 m em blocos de 4 m, refeitos em outras threads. Nada extra foi instalado.
- As bordas da área de 16 x 16 m não cedem: elas são a parede do buraco.
- A escada desce sozinha e abre o próprio poço. A ponte é presa ao gramado, então cavar em volta não isola ninguém.
- Mochila cheia bloqueia a escavação, para nada se perder sem aviso. Tralhas não pesam.
- Queda e resgate tiram só terra; tralhas e dinheiro ficam.
- Cada material exige um nível de ferramenta: a pá para na pedra (15 m) e a picareta para nas cavernas (45 m). A terra sempre vende, então nunca falta como ganhar dinheiro.
- Melhorias se compram de qualquer lugar com Tab, para não gastar uma viagem só para isso.
- O jogo salva a cada 20 s, em cada compra, na pausa e ao sair, em outra thread. Grava só os pontos cavados e mantém uma cópia anterior, usada se o arquivo estragar.
- A moeda foge quando fica exposta ou quando você chega bem perto, para ninguém passar por ela sem ver.
- O elevador pende de um pórtico apoiado no gramado e abre o próprio poço, então cavar embaixo não o deixa no ar. Ele acompanha o que for cavado a até 6 m.
- A cabine não desce em cima de ninguém. Quem está embaixo sobe nela com E: de mochila cheia não dá para cavar uma saída.
- Com a esteira, E perto da cabine manda a carga para a venda sem você subir, e a cabine volta sozinha.
- A broca cava embaixo de si e desce junto. Ninguém mais cava no chão que a sustenta. Se estiver a até 6 m do elevador com esteira, ela mesma despacha o que cavou; senão, guarda até 30 t para você buscar.
- Vetores do GDScript são compartilhados, não copiados: tudo que vai para outra thread leva `duplicate()`.
- Visual de desenho animado: formas gordinhas, luz em degraus, cores fortes e contorno de tinta feito em tela cheia (`shaders/ink.gdshader`). O menu usa a mesma tinta.
- Mãos em luvas de jardinagem, com risco de tinta entre os dedos, e ferramentas de cabeça grande e quinas claras. Elas têm luz própria, para não sumir no escuro nem estourar no sol. Os braços acompanham o golpe: as poses ficam em `scripts/hands.gd`. Na picareta, a mão direita fica perto da cabeça e escorrega até a esquerda na descida, como num golpe real. O pulso dobra no máximo 24°; passou disso, é o cotovelo que se mexe. Depois de mudar a pose "pronta", gere as ferramentas de novo no Blender: ela define por onde a mão segura.
- O serrilhado é tratado com SMAA. Com MSAA, a profundidade sai listrada na RX 6500 XT e estraga o contorno.
- Cada descoberta tem lugar fixo, entre 6 e 180 m. A 7 m dela, o jogo avisa que a ferramenta tremeu.
- As falas ficam em `data/texts.gd`. Embaixo da terra, o vizinho grita de vez em quando.
- Ninguém cava embaixo da casa do morador nem monta máquina em cima dela. Ruínas sem chão caem.
- As malhas prontas entram no jogo aos poucos, até 3 ms por quadro. Entregar tudo de uma vez causava travadas de 13 ms.
- A última moeda fica em pé a 195,8 m, na frente da porta.
- Na cena final (uns 18 s), o jogador anda e olha sozinho, para ver a moeda cair. O jogo salva logo no começo dela: quem fechar no meio volta com a porta aberta. Depois do cartão final, a partida continua.
- Uma parede invisível na beirada impede cair no magma. Ninguém cava o chão da porta nem monta máquina em cima dela.
- Os ajustes ficam em `user://ajustes.cfg`, fora do jogo salvo, e sobrevivem a "Começar de novo". Valor estragado volta ao padrão.
- Cada camada tem seu som de fundo, misturado pela profundidade. A música é o radinho do vizinho e só se ouve perto do muro.
- O buraco passou de 120 para 200 m, com geleira (80 m) e selva (120 m). Jogos salvos da versão de 120 m não abrem: o mapa é outro.
- Com gasolina, Espaço nunca agarra a escada; sem gasolina, ela volta a servir. O jato não passa do muro do quintal.
- Um baú paga uma vez só e às vezes traz gasolina ou 25 s de fúria (cavar em dobro). A 6 m ele faz um bipe.
- As conquistas ficam em `user://conquistas.cfg`, por computador, e sobrevivem a "Começar de novo".
- Com amigos na sala o menu não para o jogo: só os seus controles esperam.
- Em rede, cada um cava na hora e avisa os outros. Um ponto do terreno só diminui, então a ordem das mensagens não importa e todos chegam ao mesmo buraco. Dinheiro, compras, baús e máquinas quem decide é o dono da sala.
- Preços: `data/balance.gd`. Sons gerados por `tools/make_sounds.py`, sem gastar créditos.

## Exportar

Presets em `export_presets.cfg`, com os modelos de exportação do Godot 4.8 instalados:

- `godot --path . --export-release Windows` cria `build/BuracoSemFundo.exe`, um arquivo só. Sem `--headless`: os shaders são preparados na placa de vídeo.
- `godot --path . --export-release Teste` cria `build/teste/teste.exe`, com os testes dentro. Ponha ao lado um `override.cfg` com `[application]` e `run/main_scene="res://tests/auto.tscn"` e rode `teste.console.exe -- novo`. Os erros de "save PNG" são esperados: não dá para gravar fotos dentro do executável.
- O `.exe` não é assinado, então o Windows pode avisar que não conhece o autor.

## Medidas (executável, RX 6500 XT, 1080p, sem vsync)

| O quê | Resultado |
|---|---|
| Quintal parado | 404 FPS |
| Britadeira na terra, 10 s | 318 FPS, pior quadro 9,9 ms |
| Britadeira e as três máquinas nas cavernas, 14 s | 350 FPS, pior quadro 9,7 ms |
| Beirada do magma, 5 s | 475 FPS, pior quadro 6,8 ms |
| Refazer um bloco (outra thread) | máximo 4,5 ms |
| Aplicar as malhas (thread principal) | máximo 3,7 ms |
| Abrir até ver o jogo | cerca de 3 s |
| Fechar, já salvo | 0,3 s |

Um quadro de 60 FPS dura 16,7 ms: nenhum passou disso.

## Ritmo simulado

Seis partidas inteiras de um robô, com sorteios diferentes: três sem hesitar (rápido) e três cavando metade do tempo e demorando mais na loja (lento). Uma pessoa deve ficar perto do lento ou acima dele. Medianas:

| Marco | Rápido | Lento |
|---|---|---|
| Pá | 12 s | 15 s |
| Picareta | 1 min 46 s | 2 min 20 s |
| Elevador | 3 min 10 s | 4 min 16 s |
| Pedra, 15 m | 4 min 17 s | 5 min 48 s |
| Esteira | 6 min 8 s | 7 min 49 s |
| Mochila a jato | 7 min 1 s | 9 min 6 s |
| Britadeira | 7 min 29 s | 9 min 37 s |
| Cavernas, 45 m | 8 min 21 s | 10 min 24 s |
| Broca automática | 9 min 44 s | 12 min 6 s |
| Geleira, 80 m | 10 min 35 s | 12 min 48 s |
| Selva, 120 m | 12 min 22 s | 14 min 48 s |
| Cidade perdida, 160 m | 13 min 46 s | 16 min 28 s |
| Última moeda, 195,8 m | 14 min 50 s | 19 min 45 s |

- A meta é uma compra a cada 30 a 90 s. Das 180 compras, 179 vieram em até 90 s; a exceção levou 134 s, depois de dois resgates seguidos do robô.
- Nos primeiros 3 minutos as compras vêm mais rápido que a meta, a cada 10 a 30 s. Ficou assim de propósito: é o que segura quem acabou de começar.
- O robô não usa o jato e às vezes se enrosca (17 resgates nas seis partidas).

Para repetir: `tests/run.sh ritmo [lento] 1 > r1.txt` (o número é o sorteio) e `python tests/ritmo.py r1.txt r2.txt ...`.

## Modelos

`art/gerar.py` cria tudo no Blender, grava `art/modelos.blend` e exporta para `assets/models/`. No console Python do Blender:

```python
p = r"<pasta do projeto>/art/gerar.py"
exec(open(p, encoding="utf-8").read(), {"__file__": p})
```

Mude os scripts em `art/`, não o `.blend`: ele é refeito a cada execução.

## Testes

- `tests/run.sh`: controles com teclas reais, máquinas e salvamento
- `tests/run.sh quintal`: vizinho, morador, descobertas, estante e ruínas
- `tests/run.sh final`: da última moeda ao cartão final, e reabrir depois
- `tests/run.sh novo`: baús, jato, cogumelos, embalo, conquistas, menus, gráficos e código da sala
- `tests/run.sh coop [janela]`: dois jogos na mesma sala, da entrada ao final, conferindo que o buraco é igual nos dois
- `tests/run.sh bonecos`: os bonecos com cada ferramenta
- `tests/run.sh maos [ferramenta]`: o golpe de cada ferramenta em 12 quadros
- `tests/run.sh fotos`: imagens de cada lugar em `tests/shots/`
- `tests/run.sh ritmo [lento] [sorteio]`: tempo até cada compra; `tests/ritmo.py` resume várias rodadas
- `tests/run.sh fps`: desempenho; rode sozinho
- `godot --headless --path . --script res://tests/medir.gd`: custo de cavar e checagem da malha

Fonte Baloo 2 sob licença OFL (`assets/fonts/OFL.txt`).
