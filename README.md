# Controversy

A collection of quick daily games about what people really think.

| Tab | Game | File |
|---|---|---|
| AOD | Argument of the Day: pick a side, see who agrees | `index.html` + `questions.json` |
| ROR | Read the Room: slide your answer, see where everyone landed | `ror.html` + `ror.json` |

`controversy.js` is the tab bar shared by every game. To add a new game, add one line to `GAMES` in that file.

## Database
- `schema.sql`: Argument of the Day (already run).
- `ror.sql`: Read the Room. Run once in Supabase → SQL Editor → New query.

## Read the Room questions
- `ror.json` holds the questions: `q` is the question, `lo` is what 0% means, `hi` is what 100% means.
- 5 a day, in order from Saturday 5 Dec 2026, looping forever. Add more to the end any time.
