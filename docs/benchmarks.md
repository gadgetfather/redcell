# Redcell and Apple Numbers, timed

Redcell 0.1.0 and Apple Numbers 14.4 opened the same twelve files on the same Mac. Redcell was ready first with each of them. The
[limits](#limits) say what that does and doesn't show.

**The fairest comparison is Numbers' own files.** Both apps read them as they are, and Numbers has nothing to convert.

| `.numbers` file | Redcell | Numbers | |
|---|---|---|---|
| Small | 0.36 s | 1.25 s | 3.5 times |
| 100,000 rows | 0.60 s | 1.37 s | 2.3 times |
| 200,001 formulas | 0.62 s | 2.65 s | 4.3 times |
| Sales data, 2.4 million cells | 1.72 s | 6.80 s | 3.9 times |
| Customer feedback, 1.4 million cells | 0.60 s | 1.85 s | 3.1 times |

**With Excel and CSV files the gap is larger**, because Numbers turns them into its own format first. That is what someone with such a file
waits for, but it isn't a like for like race.

| | Redcell | Numbers |
|---|---|---|
| Small Excel file | 0.34 s | 2.23 s |
| CSV, 100,000 rows | 0.44 s | 3.19 s |
| Excel, 100,000 rows | 0.54 s | 9.51 s |
| Excel, 200,001 formulas | 0.48 s | 9.64 s |
| The same formulas without saved results | 0.48 s | 9.74 s |
| Sales data, saved by Excel | 0.86 s | 41.1 s |
| Customer feedback, saved by Excel | 0.59 s | 14.4 s |

Redcell's own `.redcell` files take 0.35 s (small), 0.40 s (100,000 rows) and 0.46 s (200,001 formulas).

On disk Redcell is 9.0 MB and Numbers 442 MB. Numbers does more: see the limits.

Times are the median of five runs on 26 December 2026, from starting the closed app until it has finished working.

## Do both do the same work?

- **Calculating:** a file usually holds the result of each formula, and an app may show those without checking. Redcell works out every formula
  each time it opens a file. One file here comes without any results, so both apps have to calculate. It made next to no difference to either.
- **Answers:** ten cells in each of the four files with formulas or real data, from the first rows to the last, were the same in both apps.
- **What is lost:** Redcell 0.1.0 turned the seven Excel tables in the sales data into plain cells, and said so. The next version keeps them.

## Method

- **Mac:** M4, 24 GB, macOS 27.0.1, on mains power, in ordinary use, with a second display. Redcell was the published 0.1.0 download.
- **Finished working** is the start of the first full second in which the app uses less than 5% of one processor core, after its window
  appears. Both apps are measured this way, from outside.
- Both apps are quit before each run. Numbers starts without its windows from last time.
- Redcell's command line tool made the first four files. Excel saved the other two, which are published: Microsoft's AdventureWorks sales
  data, which has no formulas, and a workbook of customer feedback with 45,224 formulas. They aren't in this repository. Numbers saved the
  `.numbers` ones from the Excel files.
- `sh bench/numbers/run.sh` repeats this on your Mac.

Every run, in milliseconds:

| | Redcell | Numbers |
|---|---|---|
| Small, `.numbers` | 362, 326, 374, 343, 390 | 1401, 1206, 1207, 1250, 1260 |
| 100,000 rows, `.numbers` | 610, 497, 577, 599, 614 | 1377, 1356, 1369, 1371, 1376 |
| Formulas, `.numbers` | 597, 621, 554, 620, 617 | 2650, 2587, 2790, 2647, 2666 |
| Sales data, `.numbers` | 1899, 1681, 1798, 1724, 1668 | 6920, 6775, 6797, 6715, 9670 |
| Customer feedback, `.numbers` | 588, 580, 603, 615, 602 | 1860, 1847, 1865, 1850, 1840 |
| Small, Excel | 356, 337, 391, 329, 326 | 2181, 2265, 2276, 2225, 2203 |
| CSV | 409, 425, 448, 460, 440 | 3195, 3171, 3262, 3168, 3190 |
| 100,000 rows, Excel | 541, 535, 527, 514, 555 | 9612, 9456, 9571, 9493, 9510 |
| Formulas, Excel | 503, 471, 478, 503, 446 | 9580, 9602, 10075, 9806, 9638 |
| Formulas without results | 470, 493, 455, 501, 477 | 9763, 9802, 9544, 9514, 9740 |
| Sales data, Excel | 851, 864, 852, 868, 865 | over 180000, 40895, 41133, 41037, 41539 |
| Customer feedback, Excel | 606, 594, 557, 544, 603 | 14383, 14353, 14263, 14298, 14599 |
| Small, `.redcell` | 339, 325, 356, 355, 351 | |
| 100,000 rows, `.redcell` | 392, 390, 465, 428, 399 | |
| Formulas, `.redcell` | 428, 462, 506, 437, 497 | |

In the run over 180 seconds no window of Numbers was seen in that time, though it had worked as long as in the others. It may have been hidden.
It counts as the slowest run, and leaving it out gives 41.1 s too.

## Limits

- **Numbers does [more than Redcell](roadmap.md)**, such as pictures, shapes and working together, and has more to load.
- **Memory is about even, and we don't claim less.** With the formulas open as a `.numbers` file, Numbers used 351 to 368 MB and Redcell 239 to
  382 MB. An earlier version of this page said 197 MB against 483 MB for the Excel file. Redcell has since used 241 and 274 MB there, so that
  number was too kind. We don't yet know what makes it vary.
- The same `.numbers` files opened about a fifth to a third quicker in both apps in a run earlier that day, when less else was going on.
- This is one Mac. Scrolling wasn't measured, and neither was a start right after switching the Mac on.
- Recalculation has no fair comparison yet, because Numbers can only be asked from another program, which takes time itself.

## The engine alone

`blood run --release bench.main` times storing, calculating and editing a million cells without a window.

`sh bench/guard.sh` does twelve kinds of work with this version and with the last release, and fails if any takes over 10% more instructions. It
runs for every change on GitHub.
