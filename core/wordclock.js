// Each word is [row, col, text]; text must match the grid at that position
// (checked by test.js). A word can appear in several phrases.

var en = {
  cols: 11,
  rows: [
    "ITLISASAMPM",
    "ACQUARTERDC",
    "TWENTYFIVEX",
    "HALFSTENFTO",
    "PASTERUNINE",
    "ONESIXTHREE",
    "FOURFIVETWO",
    "EIGHTELEVEN",
    "SEVENTWELVE",
    "TENSEOCLOCK"
  ],
  words: {
    IT: [0, 0, "IT"], IS: [0, 3, "IS"],
    A: [1, 0, "A"], QUARTER: [1, 2, "QUARTER"],
    TWENTY: [2, 0, "TWENTY"], FIVE_M: [2, 6, "FIVE"],
    HALF: [3, 0, "HALF"], TEN_M: [3, 5, "TEN"], TO: [3, 9, "TO"],
    PAST: [4, 0, "PAST"],
    OCLOCK: [9, 5, "OCLOCK"],
    H1: [5, 0, "ONE"], H2: [6, 8, "TWO"], H3: [5, 6, "THREE"], H4: [6, 0, "FOUR"],
    H5: [6, 4, "FIVE"], H6: [5, 3, "SIX"], H7: [8, 0, "SEVEN"], H8: [7, 0, "EIGHT"],
    H9: [4, 7, "NINE"], H10: [9, 0, "TEN"], H11: [7, 5, "ELEVEN"], H12: [8, 5, "TWELVE"]
  },
  // Index = minute / 5. "H" is replaced by the hour word.
  phrases: [
    ["IT", "IS", "H", "OCLOCK"],
    ["IT", "IS", "FIVE_M", "PAST", "H"],
    ["IT", "IS", "TEN_M", "PAST", "H"],
    ["IT", "IS", "A", "QUARTER", "PAST", "H"],
    ["IT", "IS", "TWENTY", "PAST", "H"],
    ["IT", "IS", "TWENTY", "FIVE_M", "PAST", "H"],
    ["IT", "IS", "HALF", "PAST", "H"],
    ["IT", "IS", "TWENTY", "FIVE_M", "TO", "H"],
    ["IT", "IS", "TWENTY", "TO", "H"],
    ["IT", "IS", "A", "QUARTER", "TO", "H"],
    ["IT", "IS", "TEN_M", "TO", "H"],
    ["IT", "IS", "FIVE_M", "TO", "H"]
  ],
  // Hour 1 is special in Italian only.
  special: null
};

var it = {
  cols: 11,
  rows: [
    "SONORÈLEORE",
    "UNAPDUETREK",
    "QUATTROSEIA",
    "CINQUESETTE",
    "OTTONOVEFRK",
    "DIECIUNDICI",
    "DODICIEMENO",
    "UNQUARTOXZE",
    "VENTICINQUE",
    "DIECIMEZZAP"
  ],
  words: {
    SONO: [0, 0, "SONO"], EACC: [0, 5, "È"], L: [0, 6, "L"], LE: [0, 6, "LE"], ORE: [0, 8, "ORE"],
    E: [6, 6, "E"], MENO: [6, 7, "MENO"],
    UN: [7, 0, "UN"], QUARTO: [7, 2, "QUARTO"],
    VENTI: [8, 0, "VENTI"], CINQUE_M: [8, 5, "CINQUE"],
    DIECI_M: [9, 0, "DIECI"], MEZZA: [9, 5, "MEZZA"],
    H1: [1, 0, "UNA"], H2: [1, 4, "DUE"], H3: [1, 7, "TRE"], H4: [2, 0, "QUATTRO"],
    H5: [3, 0, "CINQUE"], H6: [2, 7, "SEI"], H7: [3, 6, "SETTE"], H8: [4, 0, "OTTO"],
    H9: [4, 4, "NOVE"], H10: [5, 0, "DIECI"], H11: [5, 5, "UNDICI"], H12: [6, 0, "DODICI"]
  },
  phrases: [
    ["H", ""],
    ["H", "E", "CINQUE_M"],
    ["H", "E", "DIECI_M"],
    ["H", "E", "UN", "QUARTO"],
    ["H", "E", "VENTI"],
    ["H", "E", "VENTI", "CINQUE_M"],
    ["H", "E", "MEZZA"],
    ["H", "MENO", "VENTI", "CINQUE_M"],
    ["H", "MENO", "VENTI"],
    ["H", "MENO", "UN", "QUARTO"],
    ["H", "MENO", "DIECI_M"],
    ["H", "MENO", "CINQUE_M"]
  ],
  special: true
};

var languages = { en: en, it: it };

function pick(name, locale) {
  var key = name;
  if (!key || key === "auto") key = String(locale || "").slice(0, 2).toLowerCase();
  return languages[key] ? key : "en";
}

function hourFor(date) {
  var minuteSlot = Math.floor(date.getMinutes() / 5);
  var h = date.getHours() + (minuteSlot >= 7 ? 1 : 0);
  return (h % 12) || 12;
}

// The list of word keys lit at this moment.
function wordsFor(lang, date) {
  var def = languages[lang];
  var slot = Math.floor(date.getMinutes() / 5);
  var hour = hourFor(date);
  var out = [];

  if (def.special) {
    if (hour === 1) out.push("EACC", "L");
    else out.push("SONO", "LE", "ORE");
  }

  def.phrases[slot].forEach(function (w) {
    if (w === "H") out.push("H" + hour);
    else if (w) out.push(w);
  });
  return out;
}

var INTRO = ["IT", "IS", "SONO", "LE", "ORE", "EACC", "L"];

// Colour role of a word: intro, minute, hour or tail.
function roleOf(key) {
  if (/^H\d+$/.test(key)) return "hour";
  if (INTRO.indexOf(key) >= 0) return "intro";
  if (key === "OCLOCK") return "tail";
  return "minute";
}

// One rectangle per lit word, for drawing key pads behind the letters.
function rectsFor(lang, keys) {
  var def = languages[lang];
  return keys.map(function (key) {
    var w = def.words[key];
    return { row: w[0], col: w[1], len: Array.from(w[2]).length, role: roleOf(key) };
  });
}

// Per-cell role ("" when unlit) over rows*cols for the given word keys.
function maskFor(lang, keys) {
  var def = languages[lang];
  var mask = new Array(def.rows.length * def.cols).fill("");
  rectsFor(lang, keys).forEach(function (r) {
    for (var i = 0; i < r.len; i++) mask[r.row * def.cols + r.col + i] = r.role;
  });
  return mask;
}

function letters(lang) {
  var def = languages[lang];
  return Array.from(def.rows.join(""));
}

// Rendered sentence, for tests and debugging.
function sentence(lang, date) {
  var def = languages[lang];
  return wordsFor(lang, date).map(function (k) { return def.words[k][2]; }).join(" ");
}

// Browser: window.WordClock. Node: require(). Omarchy/QML: install.sh prepends ".pragma library".
var WordClock = { languages: languages, pick: pick, hourFor: hourFor, wordsFor: wordsFor, roleOf: roleOf, rectsFor: rectsFor, maskFor: maskFor, letters: letters, sentence: sentence };
if (typeof module !== "undefined" && module.exports) module.exports = WordClock;
