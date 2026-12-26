# Buraco Sem Fundo

Você deixou cair uma moeda num buraquinho do quintal e decidiu cavar com uma colher. Godot 4.8, GDScript.

**Estado: etapa 2 de 6.** Quatro ferramentas, quatro camadas até 120 m, árvore com 17 melhorias compráveis e salvamento automático. Formas ainda simples. As três automações aparecem na árvore como "Em breve".

## Jogar

`godot --path .`

| Tecla | Ação |
|---|---|
| WASD, mouse | andar, olhar |
| Shift, Espaço | correr, pular |
| Botão esquerdo | cavar (segure) |
| E | vender na banca, abrir melhorias na bancada |
| Tab | melhorias, de qualquer lugar |
| 1 a 4 | colher, pá, picareta, britadeira |
| F | lanterna |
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
- Preços e valores: `data/balance.gd`. Sons gerados por `tools/make_sounds.py`, sem gastar créditos.

## Medidas (RX 6500 XT, 1080p, sem vsync)

| O quê | Resultado |
|---|---|
| Britadeira na terra, 10 s | 357 FPS, pior quadro 8,5 ms |
| Britadeira nas cavernas, 12 s | 318 FPS, 1% pior 8,8 ms; 4 de 3813 quadros acima de 16,7 ms (o teste abre um poço de 66 m de uma vez nesse trecho) |
| Salvar (thread principal) | 0,06 ms |
| Refazer um bloco (outra thread, golpe de 1,5 m) | média 2,4 ms, máximo 5,5 ms |
| Aplicar as malhas (thread principal) | média 1,1 ms, máximo 2,6 ms |
| Golpe até aparecer na tela | média 3,8 ms, máximo 10,7 ms |

## Ritmo simulado

Robô rápido, sem hesitar. O lento cava metade do tempo e demora mais na loja. Uma pessoa deve ficar perto do lento ou acima dele.

| Compra | Rápido | Lento |
|---|---|---|
| Pá | 14 s | 23 s |
| Lanterna | 42 s | 63 s |
| Picareta | 1 min 43 s | 2 min 36 s |
| Mochila absurda | 3 min 6 s | 5 min 1 s |
| Britadeira | 5 min 25 s | 8 min 35 s |
| Ponta de diamante (última) | 8 min 51 s | 12 min 41 s |
| Última moeda, 118 m | 14 min 46 s | 19 min 37 s |

Fora da meta: as duas últimas compras levam de 90 a 134 s cada, e depois delas não há o que comprar. As automações da etapa 3 entram nesse trecho; o ajuste fino é da etapa 6.

## Testes

- `tests/run.sh`: controles com teclas reais e fotos em `tests/shots/`
- `tests/run.sh ritmo [lento]`: tempo até cada compra
- `tests/run.sh fps`: desempenho; rode sozinho
- `godot --headless --path . --script res://tests/medir.gd`: custo de cavar e checagem da malha

Fonte Baloo 2 sob licença OFL (`assets/fonts/OFL.txt`).
