# Functions

Redcell has 411 functions. They take the same arguments, in the same order, as in Excel, and give the same results and errors.

**Totals and statistics:** `SUM`, `SUMIF`, `SUMIFS`, `SUMPRODUCT`, `SUMSQ`, `PRODUCT`, `AVERAGE`, `AVERAGEIF`, `AVERAGEIFS`, `COUNT`, `COUNTA`, `COUNTBLANK`, `COUNTIF`, `COUNTIFS`, `MIN`, `MINIFS`, `MAX`, `MAXIFS`, `MEDIAN`, `MODE`, `MODE.SNGL`, `LARGE`, `SMALL`, `RANK`, `RANK.EQ`, `PERCENTILE`, `PERCENTILE.INC`, `QUARTILE`, `QUARTILE.INC`, `STDEV`, `STDEV.S`, `STDEVP`, `STDEV.P`, `VAR`, `VAR.S`, `VARP`, `VAR.P`, `GEOMEAN`, `CORREL`, `SLOPE`, `INTERCEPT`, `FORECAST`, `FORECAST.LINEAR`, `AVERAGEA`, `MAXA`, `MINA`, `STDEVA`, `VARA`, `STDEVPA`, `VARPA`, `AVEDEV`, `DEVSQ`, `HARMEAN`, `TRIMMEAN`, `SKEW`, `SKEW.P`, `KURT`, `RSQ`, `PEARSON`, `STEYX`, `COVAR`, `COVARIANCE.P`, `COVARIANCE.S`, `PERCENTILE.EXC`, `QUARTILE.EXC`, `PERCENTRANK`, `PERCENTRANK.INC`, `PERCENTRANK.EXC`, `RANK.AVG`, `SUBTOTAL`, `AGGREGATE`, `PERCENTOF`, `TREND`, `GROWTH`, `DSUM`, `DAVERAGE`, `DCOUNT`, `DCOUNTA`, `DMAX`, `DMIN`, `DPRODUCT`, `DGET`, `DSTDEV`, `DSTDEVP`, `DVAR`, `DVARP`.

**Chance and tests:** `FISHER`, `FISHERINV`, `NORMSDIST`, `NORM.S.DIST`, `NORMDIST`, `NORM.DIST`, `LOGNORMDIST`, `LOGNORM.DIST`, `NORMSINV`, `NORM.S.INV`, `NORMINV`, `NORM.INV`, `LOGINV`, `LOGNORM.INV`, `CONFIDENCE`, `CONFIDENCE.NORM`, `CONFIDENCE.T`, `STANDARDIZE`, `TDIST`, `T.DIST`, `T.DIST.RT`, `T.DIST.2T`, `T.INV`, `TINV`, `T.INV.2T`, `CHISQ.DIST`, `CHIDIST`, `CHISQ.DIST.RT`, `CHISQ.INV`, `CHIINV`, `CHISQ.INV.RT`, `F.DIST`, `FDIST`, `F.DIST.RT`, `F.INV`, `FINV`, `F.INV.RT`, `GAMMADIST`, `GAMMA.DIST`, `GAMMAINV`, `GAMMA.INV`, `BETADIST`, `BETA.DIST`, `BETAINV`, `BETA.INV`, `BINOMDIST`, `BINOM.DIST`, `CRITBINOM`, `BINOM.INV`, `NEGBINOMDIST`, `NEGBINOM.DIST`, `POISSON`, `POISSON.DIST`, `EXPONDIST`, `EXPON.DIST`, `WEIBULL`, `WEIBULL.DIST`, `HYPGEOMDIST`, `HYPGEOM.DIST`, `PROB`, `TTEST`, `T.TEST`, `ZTEST`, `Z.TEST`, `FTEST`, `F.TEST`, `CHITEST`, `CHISQ.TEST`, `GAUSS`, `PHI`.

**Choices and checks:** `IF`, `IFS`, `SWITCH`, `CHOOSE`, `IFERROR`, `IFNA`, `AND`, `OR`, `XOR`, `NOT`, `TRUE`, `FALSE`, `NA`, `ISBLANK`, `ISNUMBER`, `ISTEXT`, `ISNONTEXT`, `ISLOGICAL`, `ISEVEN`, `ISODD`, `ISERROR`, `ISERR`, `ISNA`, `N`, `T`, `TYPE`, `ERROR.TYPE`, `ISFORMULA`, `FORMULATEXT`, `ISREF`.

**Finding things:** `XLOOKUP`, `XMATCH`, `VLOOKUP`, `HLOOKUP`, `LOOKUP`, `INDEX`, `MATCH`, `ROW`, `ROWS`, `COLUMN`, `COLUMNS`, `ADDRESS`, `OFFSET`, `INDIRECT`, `CELL`, `SHEET`, `SHEETS`.

**Filling several cells:** `FILTER`, `SORT`, `SORTBY`, `UNIQUE`, `TRANSPOSE`, `SEQUENCE`, `RANDARRAY`, `TAKE`, `DROP`, `CHOOSECOLS`, `CHOOSEROWS`, `HSTACK`, `VSTACK`, `TOCOL`, `TOROW`, `WRAPROWS`, `WRAPCOLS`, `EXPAND`, `TEXTSPLIT`, `FREQUENCY`, `MMULT`, `MINVERSE`, `MUNIT`.

**Naming steps:** `LET`, as in `LET(tax, B2*0.2, B2+tax)`.

**Numbers:** `ABS`, `SIGN`, `ROUND`, `ROUNDUP`, `ROUNDDOWN`, `MROUND`, `CEILING`, `FLOOR`, `INT`, `TRUNC`, `EVEN`, `ODD`, `MOD`, `QUOTIENT`, `GCD`, `LCM`, `FACT`, `COMBIN`, `PERMUT`, `POWER`, `SQRT`, `EXP`, `LN`, `LOG`, `LOG10`, `PI`, `SIN`, `COS`, `TAN`, `ASIN`, `ACOS`, `ATAN`, `ATAN2`, `SINH`, `COSH`, `TANH`, `RADIANS`, `DEGREES`, `RAND`, `RANDBETWEEN`, `ERF`, `ERFC`, `GAMMA`, `GAMMALN`, `GAMMALN.PRECISE`, `SQRTPI`, `FACTDOUBLE`, `ASINH`, `ACOSH`, `ATANH`, `ACOT`, `ACOTH`, `COT`, `COTH`, `CSC`, `CSCH`, `SEC`, `SECH`, `COMBINA`, `PERMUTATIONA`, `MULTINOMIAL`, `DELTA`, `GESTEP`, `SUMX2MY2`, `SUMX2PY2`, `SUMXMY2`, `SERIESSUM`, `MDETERM`, `BITAND`, `BITOR`, `BITXOR`, `BITLSHIFT`, `BITRSHIFT`, `BIN2DEC`, `OCT2DEC`, `HEX2DEC`, `DECIMAL`, `ARABIC`, `CONVERT`, `DEC2BIN`, `DEC2OCT`, `DEC2HEX`, `BIN2OCT`, `BIN2HEX`, `OCT2BIN`, `OCT2HEX`, `HEX2BIN`, `HEX2OCT`, `BASE`, `ROMAN`, `CEILING.MATH`, `CEILING.PRECISE`, `ISO.CEILING`, `FLOOR.MATH`, `FLOOR.PRECISE`, `ERF.PRECISE`, `ERFC.PRECISE`.

**Money:** `PMT`, `IPMT`, `PPMT`, `PV`, `FV`, `NPER`, `RATE`, `NPV`, `IRR`, `SLN`, `EFFECT`, `NOMINAL`, `SYD`, `DB`, `DDB`, `VDB`, `ISPMT`, `CUMIPMT`, `CUMPRINC`, `MIRR`, `XNPV`, `XIRR`, `DISC`, `INTRATE`, `PRICEDISC`, `RECEIVED`, `RRI`, `PDURATION`, `FVSCHEDULE`, `DOLLARDE`, `DOLLARFR`.

**Dates and times:** `DATE`, `DATEVALUE`, `TIME`, `TODAY`, `NOW`, `YEAR`, `MONTH`, `DAY`, `WEEKDAY`, `WEEKNUM`, `ISOWEEKNUM`, `HOUR`, `MINUTE`, `SECOND`, `DAYS`, `DATEDIF`, `EDATE`, `EOMONTH`, `NETWORKDAYS`, `WORKDAY`, `DAYS360`, `YEARFRAC`, `TIMEVALUE`, `NETWORKDAYS.INTL`, `WORKDAY.INTL`.

**Text:** `TEXT`, `VALUE`, `CONCAT`, `CONCATENATE`, `TEXTJOIN`, `LEFT`, `RIGHT`, `MID`, `LEN`, `FIND`, `SEARCH`, `REPLACE`, `SUBSTITUTE`, `TEXTBEFORE`, `TEXTAFTER`, `UPPER`, `LOWER`, `PROPER`, `TRIM`, `CLEAN`, `REPT`, `EXACT`, `CHAR`, `UNICHAR`, `CODE`, `UNICODE`, `NUMBERVALUE`, `FIXED`, `DOLLAR`, `HYPERLINK`, `ENCODEURL`.

Good to know:

- Dates can be typed as `2026-12-26`, `26 Dec 2026` or `December 26, 2026`, and times as `14:30`, `6:35 PM` or `2026-12-26 14:30`. The window also reads `5/6/2026`, with the day and month in the order your Mac writes them, in cells and in formulas such as `="5/6/2026"+0`. The `redcell` command can't know your country, so there it stays text.
- Tests such as `COUNTIF(A:A, "pea*")` and exact lookups read `*` as any text and `?` as one character. Write `~*` or `~?` for the characters themselves.
- A formula with several results fills the cells below and beside it, as many as it needs. `=FILTER(A2:C9, B2:B9>100)` does, and so does plain `=B2:B9*1.2`. Clearing one of those cells does nothing. If something else is in the way, the formula shows `#SPILL!` until it is gone. `#CALC!` means there is nothing to show.
- `XLOOKUP` over several columns, and `INDEX` with a 0, answer a whole row or column.
- `{1,2;3,4}` writes a table into a formula: commas between columns, semicolons between rows.
- `RAND`, `RANDBETWEEN` and `RANDARRAY` pick again when a file is opened and with every change to it.
- `SUBTOTAL` leaves out rows a filter hides, and from 101 on also rows hidden by hand. It skips other `SUBTOTAL` cells, so a grand total counts nothing twice.
- A range can start or end at a cell that is worked out, as in `SUM(B2:OFFSET(B9,-1,0))`. `INDIRECT` reads references such as `B7`, not `R7C2`.
- Not there yet: `LAMBDA` and the functions that use it, such as `MAP`. A cell from an Excel file that uses one keeps the value it came with, and Redcell says so when it opens the file.
- `(A1:A3, C1:C3)` is both ranges at once, and `A1:C1 B1:B9` with a space is where they meet.

## Where Redcell differs from Excel on purpose

About 430 formulas were compared with what Excel answers, and a selection of them runs with every change. What is left:

- **Every formula is worked out when a file opens.** Excel can show the results saved in the file, and only work out what it has to. Redcell never shows a result it didn't check, also when a file asks for calculating by hand.
- **An emoji is one character** for `LEN`, `LEFT` and `MID`. Excel counts most of them as two.
- **The older 1904 calendar** of some Mac files is turned into the usual one, so the dates stay the same but the numbers under them change.
- `LAMBDA`, complex numbers such as `IMSUM`, `GETPIVOTDATA`, `AREAS`, bond prices and forecasts with seasons aren't there yet. They are on the [roadmap](roadmap.md).
