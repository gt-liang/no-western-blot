# No Western Blot

A forbidden-word guessing game for people who work in a wet lab. Get your team to say **Western blot** without saying *protein*, *antibody*, *membrane*, *transfer* or *band*.

54 cards, six categories, three difficulty levels. Free to print, change and share for non-commercial use. Happy holidays!

The same cards come in two designs. **Original** has a coloured card with a white word list. **Blot** turns the five forbidden words into bands on a Western blot, next to a ladder.

![Original design: two card sheets and the card back](preview.png)

![Blot design: one card from each of the six categories](preview_blot.png)

## Print it

| File | What it is |
| --- | --- |
| [`print/original_double_sided.pdf`](print/original_double_sided.pdf) | Original design with a card back, 13 pages |
| [`print/original_single_sided.pdf`](print/original_single_sided.pdf) | Original design, blank backs, 7 pages |
| [`print/blot_double_sided.pdf`](print/blot_double_sided.pdf) | Blot design with a card back, 13 pages |
| [`print/blot_single_sided.pdf`](print/blot_single_sided.pdf) | Blot design, blank backs, 7 pages |
| [`print/original_blank_double_sided.pdf`](print/original_blank_double_sided.pdf) | Original design, empty cards to write on, with a card back, 14 pages |
| [`print/original_blank_single_sided.pdf`](print/original_blank_single_sided.pdf) | Original design, empty cards to write on, 7 pages |
| [`print/blot_blank_double_sided.pdf`](print/blot_blank_double_sided.pdf) | Blot design, empty cards to write on, with a card back, 14 pages |
| [`print/blot_blank_single_sided.pdf`](print/blot_blank_single_sided.pdf) | Blot design, empty cards to write on, 7 pages |

1. Print on US Letter cardstock, in colour, at **100% / actual size** (not "fit to page").
2. For the double-sided file, choose double-sided. Either flip edge works, because the back is symmetric.
3. Cut along the lines on the front. Each card is 2.5 x 3.5 in, the usual playing card size.

In the 54-card files, the last page is the rules. It does not need cutting.

### Write your own cards

The blank files have empty cards in the same size, colours and backs, so they mix with the printed deck. Write the word in the top box and the five forbidden words below it, then fill in 1 to 3 marks for the difficulty.

Each sheet has 9 cards of one category, in this order: DNA & RNA, Cloning, Protein, Cells & Imaging, Bench Gear, Mix & Measure. The last sheet is brown and has a space for a category of your own. Print only the sheets you need: page 7 is the brown sheet in the single-sided files, pages 13 and 14 in the double-sided ones.

![Blank cards in both designs, for a fixed category and for a category of your own](preview_blank.png)

## Play it

You need 4 or more players, two teams and a phone timer.

1. Shuffle the cards and place them face down.
2. One player gives clues to their own team for 60 seconds.
3. The clue-giver may not say any of the five words on the card, any part of the target word, or its abbreviation or full name. No gestures, spelling or translating.
4. A correct guess is 1 point. A slip gives 1 point to the other team. You may pass twice per turn.

The difficulty is 1 to 3: dots in the top corner in the original design, the LEVEL strip at the bottom in the blot design. For a mixed group, start with level 1.

## Make your own deck

All the words are in [`cards.csv`](cards.csv). Open it in any spreadsheet app, change the words and save it as CSV (UTF-8).

| Column | Meaning |
| --- | --- |
| `category` | Sets the colour and the sheet. New categories get a colour by themselves. |
| `difficulty` | 1, 2 or 3 |
| `word` | The word to guess |
| `forbidden_1` to `forbidden_5` | The words the clue-giver may not say |
| `line_break` | Optional. The word with a `\|` where a long word should wrap, such as `Immuno-\|precipitation` |

Then rebuild the PDFs. This makes both designs, and the blank cards in your categories:

```
pip install typst
python build.py
```

To print a short line at the foot of every card, use `python build.py --label "INTERNAL"`.

If a word is too wide for a card, the build stops and names it. Give that word a `line_break`. Multiples of 9 cards per category fill every sheet.

The original design is in [`deck.typ`](deck.typ) and the blot design in [`deck_blot.typ`](deck_blot.typ), both written in [Typst](https://typst.app).

## Make a version for your own lab

[`PROMPT.md`](PROMPT.md) is a prompt to paste into your own AI assistant. It reads this repository, then what the assistant already knows about your lab, and writes a deck in your lab's own words.

## Contribute

New words, better forbidden words and decks for other fields are all welcome. Tell us which cards were too easy or impossible to clue.

## Credit

Made by Guo-Teng Liang 梁郭騰, [We Connect · 連](https://we-cnct.com).

## License

- Everything here, including the cards, word lists, PDFs, layout and build script: [CC BY-NC 4.0](LICENSE). You may share and change it with credit, but not for commercial use. For credit, "No Western Blot by Guo-Teng Liang 梁郭騰" and a link to https://github.com/gt-liang/no-western-blot is enough.
- Fonts in `fonts/`: under their own licenses, included in that folder

This is an independent game and is not affiliated with any commercial word game.
