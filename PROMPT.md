# Make a deck for your own lab

This prompt has an AI assistant that already knows your lab write a deck in your lab's own words. It works best in Claude, or any other agent, inside a project that has memory or files about your work. The agent needs to be able to run code to make the PDF. Without that, it can still write the card list for you to build.

Copy everything in the box and paste it. Nothing needs filling in.

````text
Make a printable forbidden-word guessing game for my lab, using our own vocabulary.

Template repository: https://github.com/gt-liang/no-western-blot

In this game a player gets teammates to say the word on a card without saying any of the five forbidden words under it. The repository holds a general wet-lab deck and the code that lays it out. Keep the design and replace the words.

STEP 1. READ THE TEMPLATE
Download the repository and work in a local copy. Read README.md, cards.csv and build.py. Use cards.csv for the format and the level of the words, not as content to copy. Do not push, publish or upload anything.
If you cannot open the repository, tell me and stop.

STEP 2. LEARN HOW MY LAB TALKS
Read what you already have about my work: your memory of me and this project, the project's files, and notes or documents I have connected. Look for:
- techniques, instruments and reagents we use every week
- our model systems, cell lines, organisms, constructs and software
- names and nicknames we use for projects, protocols, rooms and machines
- things that go wrong often enough to be a running joke
Use only words you actually found there. Never invent lab jargon or guess a nickname. If you find fewer than about 30 usable words, ask me for a few protocols, abstracts or a list of words before you go on.

STEP 3. CHOOSE 54 WORDS
- Make 6 categories of exactly 9 cards. Name them after how our lab divides its work, 16 characters or fewer each.
- A good word makes someone in the lab smile or groan at once. Prefer what people say aloud at the bench over textbook terms.
- Most people in the lab should know every word. Leave out words that only one person would get.
- Aim for about 20 cards of difficulty 1 (everyone, including a new student), 24 of difficulty 2 (anyone who has been here a few months) and 10 of difficulty 3 (specialised, or hard to clue). Do not order the cards by difficulty.
- If our own words run out, fill the gaps with general lab words that we really use, and tell me which cards those are.

Leave out:
- names of people, and anything that makes fun of a person
- results, data, unpublished findings, and sequences
- anything about patients, participants or samples that could identify someone
- passwords, door codes, account names, and anything marked confidential
An unpublished project name or construct name is allowed only if you can see that the whole lab uses it. If you are not sure, leave it out. In step 6, list both the ones you used and the ones you left out.

STEP 4. CHOOSE THE FORBIDDEN WORDS
Each card has exactly five. They are the words our lab would reach for first.
For each card:
a. Without looking at any list, write the clue you would blurt out first, then the next few. Collect the key words from those clues.
b. Take the five most obvious. Put the most obvious first.
c. Test every card, one by one: write the best clue that avoids all five. If that clue gives the word away at once, one of your five is too weak. Swap it for the word you just used. If no fair clue is left, loosen one.
Use single words or very short phrases. Do not use a forbidden word that is just part of the target word, because the rules already ban that. Do not repeat the same five on similar cards.

Example from the general deck:
Western blot: Protein, Antibody, Membrane, Transfer, Band

STEP 5. WRITE cards.csv AND BUILD
Replace the rows of cards.csv in your local copy. Keep this exact first row:

category,difficulty,word,forbidden_1,forbidden_2,forbidden_3,forbidden_4,forbidden_5,line_break

Two correct rows:

Protein,1,Western blot,Protein,Antibody,Membrane,Transfer,Band,Western|blot
Protein,3,Immunoprecipitation,Beads,Antibody,Pull down,Protein,Interaction,Immuno-|precipitation

Format rules:
- UTF-8, one card per row, nine columns. Put double quotes around any value that contains a comma.
- Keep the nine cards of a category together, because each category prints on its own sheet.
- A line of the target word fits about 12 characters, counting spaces. For anything longer, phrases included, fill in line_break: the same word with one | where it should wrap. Two lines at most. Break between words, or after a hyphen you add at a natural word part. Otherwise leave line_break empty.
- A forbidden word fits about 16 characters.
- Use Latin letters, digits, common symbols and Greek letters. The fonts have no Chinese, Japanese or Korean characters.

Then run:

pip install typst
python build.py --label "INTERNAL"

The label prints at the foot of every card. Drop it only if I tell you that the deck has nothing internal in it.
The build deletes the old PDFs, lists format mistakes in cards.csv, then stops at the first word that is too wide. Fix the row and run it again until it says "wrote" eight times: for each design, the deck and a set of blank cards, single and double-sided. Do not change the .typ files to make a word fit.
Check the count it prints: 54 cards, 9 in each category.
Then open the PDF, look at every page, and check that no text is cut off.
If you cannot run code here, give me the finished cards.csv and these commands instead.

STEP 6. SHOW ME
Give me:
1. print/original_double_sided.pdf, print/blot_double_sided.pdf (the same cards in two designs) and cards.csv
2. the 54 words in a short list by category
3. the cards I should check before anyone else sees them: unpublished names (used and left out), words you were unsure about, and general words you used to fill gaps
Treat the deck as internal. Do not share it, post it or add it to any repository. That is my decision.
````

## After it runs

Read all 54 cards yourself before you print. The agent only knows what it was told, so it can miss that a word is sensitive. A deck with unpublished words should stay in the lab and out of any fork of this repository.

Then ask for changes in plain words, such as "swap card 12" or "make the forbidden words on the cloning cards harder".
