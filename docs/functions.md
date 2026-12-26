# Functions

Redcell has 374 functions. They take the same arguments, in the same order, as in Excel and Numbers.

**Totals and statistics:** `SUM`, `SUMIF`, `SUMIFS`, `SUMPRODUCT`, `SUMSQ`, `PRODUCT`, `AVERAGE`, `AVERAGEIF`, `AVERAGEIFS`, `COUNT`, `COUNTA`, `COUNTBLANK`, `COUNTIF`, `COUNTIFS`, `MIN`, `MINIFS`, `MAX`, `MAXIFS`, `MEDIAN`, `MODE`, `MODE.SNGL`, `LARGE`, `SMALL`, `RANK`, `RANK.EQ`, `PERCENTILE`, `PERCENTILE.INC`, `QUARTILE`, `QUARTILE.INC`, `STDEV`, `STDEV.S`, `STDEVP`, `STDEV.P`, `VAR`, `VAR.S`, `VARP`, `VAR.P`, `GEOMEAN`, `CORREL`, `SLOPE`, `INTERCEPT`, `FORECAST`, `FORECAST.LINEAR`, `AVERAGEA`, `MAXA`, `MINA`, `STDEVA`, `VARA`, `STDEVPA`, `VARPA`, `AVEDEV`, `DEVSQ`, `HARMEAN`, `TRIMMEAN`, `SKEW`, `SKEW.P`, `KURT`, `RSQ`, `PEARSON`, `STEYX`, `COVAR`, `COVARIANCE.P`, `COVARIANCE.S`, `PERCENTILE.EXC`, `QUARTILE.EXC`, `PERCENTRANK`, `PERCENTRANK.INC`, `PERCENTRANK.EXC`, `RANK.AVG`, `SUBTOTAL`, `AGGREGATE`.

**Chance and tests:** `FISHER`, `FISHERINV`, `NORMSDIST`, `NORM.S.DIST`, `NORMDIST`, `NORM.DIST`, `LOGNORMDIST`, `LOGNORM.DIST`, `NORMSINV`, `NORM.S.INV`, `NORMINV`, `NORM.INV`, `LOGINV`, `LOGNORM.INV`, `CONFIDENCE`, `CONFIDENCE.NORM`, `CONFIDENCE.T`, `STANDARDIZE`, `TDIST`, `T.DIST`, `T.DIST.RT`, `T.DIST.2T`, `T.INV`, `TINV`, `T.INV.2T`, `CHISQ.DIST`, `CHIDIST`, `CHISQ.DIST.RT`, `CHISQ.INV`, `CHIINV`, `CHISQ.INV.RT`, `F.DIST`, `FDIST`, `F.DIST.RT`, `F.INV`, `FINV`, `F.INV.RT`, `GAMMADIST`, `GAMMA.DIST`, `GAMMAINV`, `GAMMA.INV`, `BETADIST`, `BETA.DIST`, `BETAINV`, `BETA.INV`, `BINOMDIST`, `BINOM.DIST`, `CRITBINOM`, `BINOM.INV`, `NEGBINOMDIST`, `NEGBINOM.DIST`, `POISSON`, `POISSON.DIST`, `EXPONDIST`, `EXPON.DIST`, `WEIBULL`, `WEIBULL.DIST`, `HYPGEOMDIST`, `HYPGEOM.DIST`, `PROB`, `TTEST`, `T.TEST`, `ZTEST`, `Z.TEST`, `FTEST`, `F.TEST`, `CHITEST`, `CHISQ.TEST`.

**Choices and checks:** `IF`, `IFS`, `SWITCH`, `CHOOSE`, `IFERROR`, `IFNA`, `AND`, `OR`, `XOR`, `NOT`, `TRUE`, `FALSE`, `NA`, `ISBLANK`, `ISNUMBER`, `ISTEXT`, `ISNONTEXT`, `ISLOGICAL`, `ISEVEN`, `ISODD`, `ISERROR`, `ISERR`, `ISNA`, `N`, `T`, `TYPE`, `ERROR.TYPE`, `ISFORMULA`, `FORMULATEXT`.

**Finding things:** `XLOOKUP`, `XMATCH`, `VLOOKUP`, `HLOOKUP`, `LOOKUP`, `INDEX`, `MATCH`, `ROW`, `ROWS`, `COLUMN`, `COLUMNS`, `ADDRESS`, `OFFSET`, `INDIRECT`.

**Filling several cells:** `FILTER`, `SORT`, `SORTBY`, `UNIQUE`, `TRANSPOSE`, `SEQUENCE`, `RANDARRAY`, `TAKE`, `DROP`, `CHOOSECOLS`, `CHOOSEROWS`, `HSTACK`, `VSTACK`, `TOCOL`, `TOROW`, `WRAPROWS`, `WRAPCOLS`, `EXPAND`, `TEXTSPLIT`, `FREQUENCY`, `MMULT`, `MINVERSE`.

**Naming steps:** `LET`, as in `LET(tax, B2*0.2, B2+tax)`.

**Numbers:** `ABS`, `SIGN`, `ROUND`, `ROUNDUP`, `ROUNDDOWN`, `MROUND`, `CEILING`, `FLOOR`, `INT`, `TRUNC`, `EVEN`, `ODD`, `MOD`, `QUOTIENT`, `GCD`, `LCM`, `FACT`, `COMBIN`, `PERMUT`, `POWER`, `SQRT`, `EXP`, `LN`, `LOG`, `LOG10`, `PI`, `SIN`, `COS`, `TAN`, `ASIN`, `ACOS`, `ATAN`, `ATAN2`, `SINH`, `COSH`, `TANH`, `RADIANS`, `DEGREES`, `RAND`, `RANDBETWEEN`, `ERF`, `ERFC`, `GAMMA`, `GAMMALN`, `GAMMALN.PRECISE`, `SQRTPI`, `FACTDOUBLE`, `ASINH`, `ACOSH`, `ATANH`, `ACOT`, `ACOTH`, `COT`, `COTH`, `CSC`, `CSCH`, `SEC`, `SECH`, `COMBINA`, `PERMUTATIONA`, `MULTINOMIAL`, `DELTA`, `GESTEP`, `SUMX2MY2`, `SUMX2PY2`, `SUMXMY2`, `SERIESSUM`, `MDETERM`, `BITAND`, `BITOR`, `BITXOR`, `BITLSHIFT`, `BITRSHIFT`, `BIN2DEC`, `OCT2DEC`, `HEX2DEC`, `DECIMAL`, `ARABIC`, `CONVERT`, `DEC2BIN`, `DEC2OCT`, `DEC2HEX`, `BIN2OCT`, `BIN2HEX`, `OCT2BIN`, `OCT2HEX`, `HEX2BIN`, `HEX2OCT`, `BASE`, `ROMAN`.

**Money:** `PMT`, `IPMT`, `PPMT`, `PV`, `FV`, `NPER`, `RATE`, `NPV`, `IRR`, `SLN`, `EFFECT`, `NOMINAL`, `SYD`, `DB`, `DDB`, `VDB`, `ISPMT`, `CUMIPMT`, `CUMPRINC`, `MIRR`, `XNPV`, `XIRR`, `DISC`, `INTRATE`, `PRICEDISC`, `RECEIVED`.

**Dates and times:** `DATE`, `DATEVALUE`, `TIME`, `TODAY`, `NOW`, `YEAR`, `MONTH`, `DAY`, `WEEKDAY`, `WEEKNUM`, `ISOWEEKNUM`, `HOUR`, `MINUTE`, `SECOND`, `DAYS`, `DATEDIF`, `EDATE`, `EOMONTH`, `NETWORKDAYS`, `WORKDAY`, `DAYS360`, `YEARFRAC`, `TIMEVALUE`.

**Text:** `TEXT`, `VALUE`, `CONCAT`, `CONCATENATE`, `TEXTJOIN`, `LEFT`, `RIGHT`, `MID`, `LEN`, `FIND`, `SEARCH`, `REPLACE`, `SUBSTITUTE`, `TEXTBEFORE`, `TEXTAFTER`, `UPPER`, `LOWER`, `PROPER`, `TRIM`, `CLEAN`, `REPT`, `EXACT`, `CHAR`, `UNICHAR`, `CODE`, `UNICODE`, `NUMBERVALUE`, `FIXED`, `DOLLAR`, `HYPERLINK`.

Good to know:

- Dates can be typed as `2026-12-26`, `26 Dec 2026` or `December 26, 2026`, and times as `14:30`, `6:35 PM` or `2026-12-26 14:30`. `5/6/2026` stays text, because it depends on the country which number is the month.
- Tests such as `COUNTIF(A:A, "pea*")` and exact lookups read `*` as any text and `?` as one character. Write `~*` or `~?` for the characters themselves.
- A formula with several results fills the cells below and beside it, as many as it needs. `=FILTER(A2:C9, B2:B9>100)` does, and so does plain `=B2:B9*1.2`. Clearing one of those cells does nothing. If something else is in the way, the formula shows `#SPILL!` until it is gone. `#CALC!` means there is nothing to show.
- `XLOOKUP` over several columns, and `INDEX` with a 0, answer a whole row or column.
- `{1,2;3,4}` writes a table into a formula: commas between columns, semicolons between rows.
- `RAND` and `RANDBETWEEN` pick again when a file is opened or a cell they use changes.
- `SUBTOTAL` leaves out rows a filter hides, and from 101 on also rows hidden by hand. It skips other `SUBTOTAL` cells, so a grand total counts nothing twice.
- A range can start or end at a cell that is worked out, as in `SUM(B2:OFFSET(B9,-1,0))`. `INDIRECT` reads references such as `B7`, not `R7C2`.
- Not there yet: `LAMBDA` and the functions that use it, such as `MAP`. A cell from an Excel file that uses one keeps the value it came with, and Redcell says so when it opens the file.
