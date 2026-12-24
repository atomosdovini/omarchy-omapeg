.pragma library

// English, and Brazilian Portuguese when the shell language is Portuguese.
var T = {
    en: {
        title: "Peg Solitaire", pegs: "%1 pegs", peg: "1 peg",
        undo: "Undo", newGame: "New game", minimize: "Minimize", close: "Close",
        board: "Board", english: "English · 33", european: "European · 37",
        size: "Size", small: "S", medium: "M", large: "L",
        perfect: "Perfect!", perfectSub: "One peg, right in the centre.",
        won: "Only one left!", wonSub: "Now try to end in the centre.",
        stuck: "%1 left", stuckSub: "No moves. Undo, or try again.",
        stats: "%1 games · %2 won · best %3",
        tip: "Click a peg, then where it lands",
        bar: "Peg Solitaire · %1 — click to open or minimize, middle-click for a new game",
        barClosed: "Peg Solitaire — click to open"
    },
    pt: {
        title: "Resta 1", pegs: "%1 pinos", peg: "1 pino",
        undo: "Desfazer", newGame: "Novo jogo", minimize: "Minimizar", close: "Fechar",
        board: "Tabuleiro", english: "Inglês · 33", european: "Francês · 37",
        size: "Tamanho", small: "P", medium: "M", large: "G",
        perfect: "Perfeito!", perfectSub: "Um pino, bem no centro.",
        won: "Resta 1!", wonSub: "Agora tente terminar no centro.",
        stuck: "Restam %1", stuckSub: "Sem jogadas. Desfaça ou tente de novo.",
        stats: "%1 jogos · %2 vitórias · melhor %3",
        tip: "Clique num pino e depois onde ele cai",
        bar: "Resta 1 · %1 — clique para abrir ou minimizar, botão do meio para novo jogo",
        barClosed: "Resta 1 — clique para abrir"
    }
}

function lang(code) { return String(code || "").toLowerCase().indexOf("pt") === 0 ? "pt" : "en" }

function t(code, key) {
    var l = T[lang(code)]
    var s = l[key] !== undefined ? l[key] : T.en[key]
    for (var i = 2; i < arguments.length; i++) s = s.split("%" + (i - 1)).join(String(arguments[i]))
    return s === undefined ? key : s
}

function pegsLabel(code, n) { return n === 1 ? t(code, "peg") : t(code, "pegs", n) }
