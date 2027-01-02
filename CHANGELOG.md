# Histórico de Plant & Hunt

## 0.5.5 · Aprovada em 01/01/2027

- **Personagens** · Passos conforme a distância percorrida, respiração e piscadas individuais. Moradores acenam e se viram para conversar.
- **Ferramentas** · Movimentos próprios para cortar, quebrar pedras, ceifar, arar, regar, semear e colher. O som e as mudanças no terreno acompanham o contato. [Galeria](guia/porto/Plant-and-Hunt-0.5.5-Gestos.png) · [Vídeo em câmera lenta](guia/porto/Plant-and-Hunt-0.5.5-Gestos.mp4)
- **Cooperativo** · A validação do alvo no instante do contato evita gastar duas sementes ou receber duas colheitas pela mesma ação.
- **Validação** · O projeto e os dados exportados passaram por 337 verificações do Lume e 286 de Porto de Cima por pacote no Godot 4.8 sem janela. As prévias usam os registros de desenho do jogo. O executável não foi testado diretamente no Windows.

## 0.5.4 · Aprovada em 31/12/2026

- **Clima e plantio** · A Gazeta mostra o tempo atual e a previsão de amanhã. Garoa, chuva, temporal e neve regam as plantações. A neblina se dissipa ao longo da manhã.
- **Imagem e som** · Novos ícones do relógio, pingos nos beirais, poças, reflexos de lampiões, círculos na água e pegadas temporárias. O som da chuva varia com a intensidade e o trovão acompanha o clarão.
- **Cooperativo e salvamentos** · As câmeras compartilham o clima e os rastros dos dois jogadores. A previsão persiste ao reabrir o mundo. O formato de salvamento foi mantido.
- **Validação** · O projeto e os dados exportados passaram por 337 verificações do Lume e 267 de Porto de Cima por pacote no Godot 4.8 sem janela. As [imagens](guia/porto/Plant-and-Hunt-0.5.4-Estacoes.png) e o [vídeo](guia/porto/Plant-and-Hunt-0.5.4-Clima.mp4) usam os registros de desenho do jogo. O executável não foi testado diretamente no Windows.

## 0.5.3 · Aprovada em 29/12/2026

- **Vegetação** · Sete poses de vento para copas e capim, raízes fixas, cultivos que se inclinam e partículas ao cortar árvores e touceiras.
- **Estações e fauna** · Flores, espigas, bagas e folhas sazonais. Sabiás reagem à aproximação dos jogadores. Borboletas, abelhas, libélulas e vaga-lumes seguem o horário e o clima.
- **Cooperativo** · As câmeras compartilham o vento e as reações das aves. Desligar os efeitos mantém a vegetação estática. O formato dos salvamentos permanece igual.
- **Validação** · 337 verificações do Lume e 252 de Porto de Cima em cada pacote, no Godot 4.8 sem janela. As prévias usam os registros de desenho. O executável não foi testado diretamente no Windows.

## 0.5.2a · Aprovada em 29/12/2026

- **0.5.2** · Fundações e acessos próprios para 11 locais, incluindo as duas fases da banca rural. Vegetação sazonal, objetos em primeiro plano e oclusão independente na tela dividida.
- **0.5.2a** · Remoção de bordas duplicadas, contornos coloridos nos personagens e fachadas, revisão de telhas e beirais. A escala dos personagens e o formato dos salvamentos permanecem iguais.
- **Validação** · 337 verificações do Lume e 236 de Porto de Cima no projeto e no pacote exportado usando Godot 4.8 sem janela. Prévias reconstruídas dos registros de desenho. O executável não foi testado diretamente no Windows.

## 0.5.1d · Aprovada em 29/12/2026

A primeira publicação da superfície neste repositório reúne a campanha de Porto de Cima e todas as revisões aprovadas até a 0.5.1d. O projeto independente do Lume permanece separado.

| Etapa | Entrega |
|---|---|
| Porto de Cima | Compra da fazenda, moradores, vínculos, favores, concorrência, clima, cultivos, aves, empreendimentos e funcionários. Campanha em oito atos. |
| Vila e fazenda | Mapas distintos com transição, terra livre para cultivar, variações de aparência e água com profundidade, reflexos e peixes. |
| 0.3 | Fachadas próprias para os 11 destinos e miniaturas no mapa. |
| 0.3.1 | Portal de ida e volta e entrada de novos personagens pela superfície. |
| 0.4 | Texturas do solo, caminhos, canteiros contínuos e variações sazonais. |
| 0.5 | Pátios, degraus, beirais, vegetação e integração das construções ao terreno. |
| 0.5.1 | Sombras direcionais, contato com o chão e iluminação dos postes. |
| 0.5.1b | Anoitecer gradual, luz local, feixes de sol e luar. |
| 0.5.1c | Sombras móveis de nuvens, sincronizadas entre as duas câmeras. |
| 0.5.1d | Relógio ilustrado, diário, cinto individual com oito espaços, animações e ações específicas por ferramenta. E/A interage e F/X usa a ferramenta. |

### Verificação

A versão passou por 220 verificações da superfície e 333 do Lume tanto no projeto quanto no pacote exportado, em modo headless no Godot 4.8. As prévias da superfície foram reconstruídas dos registros de desenho do jogo. A execução nativa do atalho no Windows não fez parte dessa bateria.

O download de Windows contém o motor em quatro volumes e os dados em dois. O atalho monta localmente os mesmos binários da edição aprovada. Para conferir após a montagem, compare os valores SHA-256.

| Arquivo | SHA-256 |
|---|---|
| Plant-and-Hunt.exe | `582330ed96d4981bc408e6db5cf2c46033c5e46c43254f229a6ab1ee1711f9eb` |
| Plant-and-Hunt.pck | `242620bc53bffecc913362637afcfb68623339dd1ba3ea3e3101be3abbd68c64` |

[Voltar ao jogo](README.md) · [Detalhes técnicos](projeto/README.md)
