# Buraco Sem Fundo

Você deixou cair uma moeda num buraquinho do quintal e decidiu cavar com uma colher. Godot 4.8, GDScript.

**Estado: etapa 4 de 6.** Quatro ferramentas, quatro camadas até 120 m, 22 melhorias, três máquinas, salvamento, modelos do Blender, vizinho, morador da cidade perdida e seis descobertas. Faltam a porta gigante, os ajustes de som e mouse e o `.exe`.

## Jogar

`godot --path .`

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
| Segurar R no buraco | voltar ao quintal perdendo 30% da terra |
| Esc | pausa, começar de novo, salvar e sair |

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
- Com a esteira, E perto da cabine manda a carga para a venda sem você subir, e a cabine volta sozinha.
- A broca cava embaixo de si e desce junto. Ninguém mais cava no chão que a sustenta. Se estiver a até 6 m do elevador com esteira, ela mesma despacha o que cavou; senão, guarda até 30 t para você buscar.
- Vetores do GDScript são compartilhados, não copiados: tudo que vai para outra thread leva `duplicate()`.
- Visual de desenho animado: formas gordinhas, luz em degraus, cores fortes e contorno de tinta feito em tela cheia (`shaders/ink.gdshader`). O menu usa a mesma tinta.
- Mãos em luvas de jardinagem, com risco de tinta entre os dedos, e ferramentas de cabeça grande e quinas claras. Elas têm luz própria, para não sumir no escuro nem estourar no sol. Os braços acompanham o golpe: as poses ficam em `scripts/hands.gd`. Na picareta, a mão direita fica perto da cabeça e escorrega até a esquerda na descida, como num golpe real. O pulso dobra no máximo 24°; passou disso, é o cotovelo que se mexe. Depois de mudar a pose "pronta", gere as ferramentas de novo no Blender: ela define por onde a mão segura.
- O serrilhado é tratado com SMAA. Com MSAA, a profundidade sai listrada na RX 6500 XT e estraga o contorno.
- Cada descoberta tem lugar fixo, entre 6 e 99 m. A 7 m dela, o jogo avisa que a ferramenta tremeu.
- As falas ficam em `data/texts.gd`. Embaixo da terra, o vizinho grita de vez em quando.
- Ninguém cava embaixo da casa do morador nem monta máquina em cima dela. Ruínas sem chão caem.
- As malhas prontas entram no jogo aos poucos, até 3 ms por quadro. Entregar tudo de uma vez causava travadas de 13 ms.
- Preços: `data/balance.gd`. Sons gerados por `tools/make_sounds.py`, sem gastar créditos.

## Medidas (RX 6500 XT, 1080p, sem vsync)

| O quê | Resultado |
|---|---|
| Quintal parado | 409 FPS |
| Britadeira na terra, 10 s | 323 FPS, pior quadro 9,1 ms |
| Britadeira e as três máquinas nas cavernas, 14 s | 387 FPS, pior quadro 18,7 ms (4 de 5.413 passaram de 16,7 ms) |
| Salvar (thread principal) | 0,08 ms |
| Refazer um bloco (outra thread, golpe de 1,5 m) | média 2,3 ms, máximo 7,4 ms |
| Aplicar as malhas (thread principal) | média 1,8 ms, máximo 4,9 ms |
| Golpe até aparecer na tela | média 4,5 ms, máximo 17 ms |

## Ritmo simulado

Robô rápido, sem hesitar. O lento cava metade do tempo e demora mais na loja. Uma pessoa deve ficar perto do lento ou acima dele.

| Compra | Rápido | Lento |
|---|---|---|
| Pá | 14 s | 23 s |
| Picareta | 1 min 44 s | 2 min 35 s |
| Elevador | 3 min 9 s | 4 min 3 s |
| Esteira | 5 min 38 s | 6 min 56 s |
| Britadeira | 6 min 37 s | 8 min 45 s |
| Broca automática | 8 min 32 s | 10 min 52 s |
| Broca nervosa (última) | 9 min 55 s | 13 min 27 s |
| Fim da simulação, 119 m | 12 min 12 s | 14 min 33 s |

A meta é até 90 s entre compras. Maior espera: 53 s no rápido; no lento, 72, 68 e 100 s em três rodadas. A de 100 s (a da tabela) veio de três resgates seguidos do robô, que se enrosca na escada. Rever na etapa 6.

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
- `tests/run.sh maos [ferramenta]`: o golpe de cada ferramenta em 12 quadros
- `tests/run.sh fotos`: imagens de cada lugar em `tests/shots/`
- `tests/run.sh ritmo [lento]`: tempo até cada compra
- `tests/run.sh fps`: desempenho; rode sozinho
- `godot --headless --path . --script res://tests/medir.gd`: custo de cavar e checagem da malha

Fonte Baloo 2 sob licença OFL (`assets/fonts/OFL.txt`).
