# Buraco Sem Fundo

Você deixou cair uma moeda num buraquinho do quintal e decidiu cavar com uma colher. Godot 4.8, GDScript.

**Estado: etapa 1 de 6.** Andar, cavar com colher e pá, vender e comprar três melhorias, com formas simples. Ainda não há salvamento: fechar o jogo recomeça a partida.

## Jogar

`godot --path .`

| Tecla | Ação |
|---|---|
| WASD, mouse | andar, olhar |
| Shift, Espaço | correr, pular |
| Botão esquerdo | cavar (segure) |
| E | usar a banca ou a bancada |
| 1, 2 | colher, pá |
| Espaço na escada | subir (S desce, A/D solta) |
| Segurar R no buraco | voltar ao quintal perdendo 30% da terra |
| Esc | pausa |

## Decisões

- **GDScript basta para o terreno.** Grade de densidade de 0,5 m em blocos de 4 m, refeitos em outras threads. Nada extra foi instalado.
- As bordas da área de 16 x 16 m não cedem: elas são a parede do buraco.
- A escada desce sozinha e abre o próprio poço. A ponte é presa ao gramado, então cavar em volta não isola ninguém.
- Mochila cheia bloqueia a escavação, para nada se perder sem aviso. Tralhas não pesam.
- Queda e resgate tiram só terra; tralhas e dinheiro ficam.
- Preços e valores: `data/balance.gd`. Sons gerados por `tools/make_sounds.py`, sem gastar créditos.

## Medidas (RX 6500 XT, 1080p, sem vsync)

| O quê | Resultado |
|---|---|
| Cavando com a pá, 20 s | 460 FPS, pior quadro 6,4 ms, nenhum acima de 16,7 ms |
| Refazer um bloco (outra thread, golpe de 1,5 m) | média 2,4 ms, máximo 5,5 ms |
| Aplicar as malhas (thread principal) | média 1,1 ms, máximo 2,6 ms |
| Golpe até aparecer na tela | média 3,8 ms, máximo 10,7 ms |

O robô compra a pá em 13 s, ou 19 s cavando metade do tempo. Uma pessoa leva mais, pois ele não hesita nem erra o caminho.

## Testes

- `tests/run.sh`: controles com teclas reais e fotos em `tests/shots/`
- `tests/run.sh ritmo [lento]`: tempo até cada compra
- `tests/run.sh fps`: desempenho; rode sozinho
- `godot --headless --path . --script res://tests/medir.gd`: custo de cavar e checagem da malha

Fonte Baloo 2 sob licença OFL (`assets/fonts/OFL.txt`).
