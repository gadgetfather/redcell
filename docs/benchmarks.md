# Redcell and Apple Numbers, timed

Opening the same files on the same Mac, Redcell was ready before Apple Numbers each time. The [limits](#limits) say what that does and
doesn't show.

| | Redcell | Numbers 14.4 |
|---|---|---|
| Start with a small Numbers file | 0.26 s | 1.01 s |
| Start with a small Excel file | 0.26 s | 2.06 s |
| Open a Numbers file of 100,000 rows | 0.47 s | 1.13 s |
| Open a CSV of 100,000 rows | 0.31 s | 2.98 s |
| Open an Excel file of 100,000 rows | 0.47 s | 9.46 s |
| Open an Excel file with 200,001 formulas | 0.40 s | 9.65 s |
| Memory with that last file open | 197 MB | 483 MB |
| Size on disk | 4.3 MB | 442 MB |

Numbers is quickest with its own files, where Redcell takes a quarter to a half of its time. Excel and CSV files, which Numbers turns into
its own format first, make the difference larger.

Times are the median of five runs on 26 December 2026, from starting the closed app until it has finished working.

## Method

- **Mac:** M4, 24 GB, macOS 27.0.1, on mains power, with a browser running. Redcell was commit `e76e92e`, built with `blood build --release`.
- **Finished working** is the start of the first full second in which the app uses less than 5% of one processor core, after its window
  appears. Both apps are measured this way, from outside.
- **Memory** is the app's own process. With helper processes it is 210 MB and 518 MB.
- Both apps are quit before each run. Numbers starts without its windows from last time.
- Redcell's command line tool made the test files, and Numbers saved the `.numbers` ones from them.
- `sh bench/numbers/run.sh` repeats all of this on your Mac. Its results may differ a little: the runs here came before the script was tidied up.
- The Numbers files were timed later the same day, with Redcell at commit `a56c5c3`.

Every run, in milliseconds:

| | Redcell | Numbers |
|---|---|---|
| Small Numbers file | 270, 252, 261, 260, 272 | 973, 1017, 1006, 971, 1005 |
| Numbers file | 479, 483, 469, 469, 462 | 1141, 1105, 1118, 1130, 1176 |
| Small Excel file | 261, 258, 262, 319, 256 | 2051, 2045, 2056, 2101, 2067 |
| CSV | 321, 305, 310, 414, 310 | 2980, 2955, 2893, 3104, 2982 |
| Excel | 471, 411, 465, 467, 405 | 9407, 9458, 9375, 9457, 9582 |
| Formulas | 427, 395, 412, 376, 373 | 62063, 9612, 9698, 9547, 9651 |

In the run of 62 seconds Numbers was waiting rather than working. We don't know what for, and it hardly moves the median.

## Limits

- The Excel files came with the results of their formulas. Files that Excel itself saved could behave differently in either app.
- Numbers does [more than Redcell](roadmap.md), and has more to load.
- This is one Mac. Scrolling wasn't measured, and neither was a start right after switching the Mac on.
- Recalculation has no fair comparison yet, because Numbers can only be asked from another program, which takes time itself.

## The engine alone

`blood run --release bench.main` times storing, calculating and editing a million cells without a window.
