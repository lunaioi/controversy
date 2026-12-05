# Controversy

A collection of quick daily games about what people really think.

| Tab | Game | File |
|---|---|---|
| CONTROVERSY | Home page: big title, one row per game, share-with-friends link | `index.html` |
| AOD | Argument of the Day: pick a side, see who agrees | `aod.html` + `questions.json` |
| ROR | Read the Room: slide your answer, see where everyone landed | `ror.html` + `ror.json` |

`controversy.js` is the tab bar and the live player counter (top corner) shared by every page. To add a new game, add one line to `GAMES` in that file, give the page `<script src="controversy.js"></script>`, and add a row for it in `index.html`.

Friend links look like `lunaioi.github.io/controversy/?from=Luna`; the home page then says "Luna sent you this".

## Database
- `schema.sql`: Argument of the Day (already run).
- `ror.sql`: Read the Room. Run once in Supabase → SQL Editor → New query.
- `suggestions.sql`: the "Send a suggestion" box. Read them in Supabase → Table Editor → suggestions.
- `counts.sql`: the player counters (played today + all-time, per game). Run once. Only totals are shared, never who played.

## Read the Room questions
- `ror.json` holds the questions: `q` is the question, `lo` is what 0% means, `hi` is what 100% means.
- 5 a day, in order from Saturday 5 Dec 2026, looping forever. Add more to the end any time.
