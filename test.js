// Run with: node test.js
const fs = require("fs");
const assert = require("assert");

const src = fs.readFileSync(__dirname + "/WordClock.js", "utf8").replace(/^\.pragma.*$/m, "");
const WC = new Function(src + "; return { languages, wordsFor, sentence, hourFor, maskFor, pick };")();

for (const [name, def] of Object.entries(WC.languages)) {
  def.rows.forEach((r) => assert.strictEqual(Array.from(r).length, def.cols, `${name}: row width ${r}`));
  for (const [key, [row, col, text]] of Object.entries(def.words)) {
    const got = Array.from(def.rows[row]).slice(col, col + Array.from(text).length).join("");
    assert.strictEqual(got, text, `${name}: ${key} expected ${text} at ${row},${col}, grid has ${got}`);
  }
  def.phrases.forEach((p, i) => p.forEach((w) => assert(w === "H" || w === "" || def.words[w], `${name}: phrase ${i} unknown ${w}`)));
}

const at = (h, m) => new Date(2026, 0, 1, h, m);
const cases = {
  en: [
    [7, 30, "IT IS HALF PAST SEVEN"], [0, 0, "IT IS TWELVE OCLOCK"], [12, 45, "IT IS A QUARTER TO ONE"],
    [3, 25, "IT IS TWENTY FIVE PAST THREE"], [3, 35, "IT IS TWENTY FIVE TO FOUR"], [23, 58, "IT IS FIVE TO TWELVE"],
    [10, 10, "IT IS TEN PAST TEN"], [6, 4, "IT IS SIX OCLOCK"]
  ],
  it: [
    [7, 30, "SONO LE ORE SETTE E MEZZA"], [1, 0, "È L UNA"], [12, 45, "È L UNA MENO UN QUARTO"],
    [0, 15, "SONO LE ORE DODICI E UN QUARTO"], [3, 35, "SONO LE ORE QUATTRO MENO VENTI CINQUE"]
  ]
};
for (const [lang, list] of Object.entries(cases)) {
  for (const [h, m, want] of list) assert.strictEqual(WC.sentence(lang, at(h, m)), want, `${lang} ${h}:${m}`);
}
// Every time of day should light something without overlapping letters going out of the grid.
for (const lang of Object.keys(WC.languages)) {
  for (let h = 0; h < 24; h++) for (let m = 0; m < 60; m += 5) assert(WC.maskFor(lang, WC.wordsFor(lang, at(h, m))).some(Boolean));
}
assert.strictEqual(WC.pick("auto", "it_IT.UTF-8"), "it");
assert.strictEqual(WC.pick("auto", "de_DE"), "en");
console.log("ok");
