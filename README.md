# Buraco Sem Fundo

Você deixou cair uma moeda num buraquinho do quintal e decidiu cavar com uma colher. Godot 4.8, GDScript.

**Estado: etapa 3 de 6.** Quatro ferramentas, quatro camadas até 120 m, 22 melhorias, elevador, esteira, broca automática e salvamento. As formas ainda são simples: os modelos do Blender chegam na etapa 4.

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
- Preços e valores: `data/balance.gd`. Sons gerados por `tools/make_sounds.py`, sem gastar créditos.

## Medidas (RX 6500 XT, 1080p, sem vsync)

| O quê | Resultado |
|---|---|
| Britadeira na terra, 10 s | 361 FPS, pior quadro 9,7 ms |
| Britadeira e as três máquinas nas cavernas, 14 s | 339 FPS, pior quadro 14,7 ms |
| Salvar (thread principal) | 0,06 ms |
| Refazer um bloco (outra thread, golpe de 1,5 m) | média 2,4 ms, máximo 5,5 ms |
| Aplicar as malhas (thread principal) | média 1,1 ms, máximo 2,6 ms |
| Golpe até aparecer na tela | média 3,8 ms, máximo 10,7 ms |

## Ritmo simulado

Robô rápido, sem hesitar. O lento cava metade do tempo e demora mais na loja. Uma pessoa deve ficar perto do lento ou acima dele.

| Compra | Rápido | Lento |
|---|---|---|
| Pá | 14 s | 23 s |
| Picareta | 1 min 44 s | 2 min 33 s |
| Elevador | 3 min 1 s | 4 min 9 s |
| Esteira | 5 min 22 s | 7 min 33 s |
| Britadeira | 6 min 16 s | 9 min 13 s |
| Broca automática | 7 min 55 s | 11 min 34 s |
| Broca nervosa (última) | 9 min 15 s | 13 min 59 s |
| Última moeda, 118 m | 10 min 6 s | 14 min 14 s |

Maior espera entre compras: 44 s no rápido, 75 s no lento. A meta é até 90 s.

## Testes

- `tests/run.sh`: controles com teclas reais e fotos em `tests/shots/`
- `tests/run.sh ritmo [lento]`: tempo até cada compra
- `tests/run.sh fps`: desempenho; rode sozinho
- `godot --headless --path . --script res://tests/medir.gd`: custo de cavar e checagem da malha

Fonte Baloo 2 sob licença OFL (`assets/fonts/OFL.txt`).
