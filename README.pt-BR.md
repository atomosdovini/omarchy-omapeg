<p align="center"><img src="docs/media/logo.png" width="96" alt="Logo do OmaPeg"></p>

<h1 align="center">OmaPeg</h1>

<p align="center"><b>Uma partida de Resta 1, direto no seu desktop.</b><br>
Resta 1 para o <a href="https://omarchy.org">Omarchy</a>. Um tabuleiro pequeno flutua por cima das janelas, minimiza numa aba fininha na borda da tela e lembra do seu jogo.</p>

<p align="center"><a href="https://atomosdovini.github.io/omarchy-omapeg/"><b>Site e demo jogável</b></a> · <a href="README.md">Read in English</a></p>

<p align="center"><img src="docs/media/demo.gif" alt="Os pinos pulam com um clique ou arrastando, o botão de minimizar vira uma aba na borda da tela, passar o mouse mostra quantos pinos restam, um clique traz o tabuleiro de volta, o botão direito desfaz"></p>

```sh
omarchy plugin add https://github.com/atomosdovini/omarchy-omapeg --enable
```

Aperte `SUPER + ALT + P` ou clique na cruz de pinos na barra.

Precisa do Omarchy 4.6 ou mais novo. Nenhum pacote extra.

## Como jogar

Pule um pino por cima de um vizinho (para cima, para baixo, para a esquerda ou para a direita) até o buraco vazio logo atrás. O pino pulado sai do tabuleiro. Continue até não haver mais jogada. Sobrou um pino: você venceu. Sobrou um pino **no centro**: jogo perfeito.

- **Clique** num pino: os buracos onde ele pode cair pulsam. Clique num deles.
- Ou **arraste** o pino até lá.
- **Botão direito** em qualquer lugar do tabuleiro desfaz. Dá para desfazer até o começo.

## Feito para não atrapalhar

- **Sempre por cima, nunca no caminho.** O tabuleiro é desenhado na camada do próprio shell, não é uma janela. Ele nunca pega o teclado, não aparece no alt-tab e não entra no tiling. Só o tabuleiro recebe cliques; em volta dele, as janelas funcionam normalmente.
- **Minimiza na borda.** O botão `–` (ou um duplo clique no título) recolhe o tabuleiro numa aba fininha no lado mais próximo da tela. Passe o mouse para ver quantos pinos restam e clique para voltar.
- **Fecha de vez.** `⋯ → Fechar` esconde tudo. O widget da barra ou `SUPER + ALT + P` trazem de volta.
- **Lembra de tudo.** O tabuleiro, cada jogada (para desfazer), se estava aberto, minimizado ou fechado, a posição e o tamanho ficam salvos. Reinicie o shell ou o computador e ele está do jeito que você deixou.
- **Arraste para qualquer lugar** pelo título. Ele gruda nas bordas da tela.
- **Some em tela cheia**, para vídeos e jogos ficarem limpos.

<p align="center">
<img src="docs/media/shot-light.png" width="49%" alt="Tema claro, em português">
<img src="docs/media/shot-tab.png" width="49%" alt="Minimizado: a aba na borda da tela">
</p>

## O menu ⋯

| Item | O que faz |
|---|---|
| Desfazer | Volta a última jogada |
| Novo jogo | Recomeça no mesmo tabuleiro |
| Tabuleiro | **Inglês** (33 buracos, a cruz clássica) ou **Francês** (37 buracos, mais difícil) |
| Tamanho | P, M ou G |
| Minimizar | Recolhe na aba da borda |
| Fechar | Esconde o jogo até você abrir de novo |

O cabeçalho mostra quantos pinos restam. Embaixo do tabuleiro ficam suas estatísticas: jogos terminados, vitórias e seu melhor resultado.

## Widget da barra e atalho

| | |
|---|---|
| Clique no widget | Abre o tabuleiro, ou minimiza se estiver aberto |
| Botão do meio no widget | Novo jogo |
| `SUPER + ALT + P` | Abre ou minimiza |

O centro da cruz do widget fica preenchido quando o jogo acaba.

O OmaPeg registra `SUPER + ALT + P` enquanto roda, e só se a tecla estiver livre. Se você já usa essa combinação, ele não mexe e registra isso no log. Ele nunca edita a sua configuração do Hyprland.

## Segue seu tema e seu idioma

O tabuleiro usa as cores e a fonte do seu tema do Omarchy: os pinos ficam na sua cor de destaque, em temas claros e escuros. Com o Omarchy em português, o jogo se chama **Resta 1** e fala português.

## Scripts

```sh
omarchy-shell omapeg toggle      # também: open, minimize, close
omarchy-shell omapeg restart     # novo jogo
omarchy-shell omapeg undo
omarchy-shell omapeg board european
omarchy-shell omapeg size l      # s | m | l
omarchy-shell omapeg status      # JSON: estado, pinos restantes, jogadas, estatísticas
```

## Seus dados

Um arquivo pequeno, `~/.local/state/omapeg/state.json`, gravado de forma atômica. Se ele estragar, o OmaPeg move o arquivo para o lado (`state.json.bad-<hora>`) e começa um tabuleiro novo. Ele nunca sobrescreve um arquivo que não conseguiu ler. Sem rede, sem contas, sem telemetria.

## Remover

```sh
omarchy plugin remove io.github.atomosdovini.omapeg
rm -rf ~/.local/state/omapeg     # opcional: jogo salvo e estatísticas
```

## Licença

MIT. Veja [LICENSE](LICENSE). Feito por [atomosdovini](https://github.com/atomosdovini), que também fez o [OmaLayer](https://github.com/atomosdovini/omarchy-omalayer) e o [OmaLife](https://github.com/atomosdovini/omarchy-omalife).
