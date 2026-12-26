# Functions

Redcell has 175 functions. They take the same arguments, in the same order, as in Excel and Numbers.

**Totals and statistics:** `SUM`, `SUMIF`, `SUMIFS`, `SUMPRODUCT`, `SUMSQ`, `PRODUCT`, `AVERAGE`, `AVERAGEIF`, `AVERAGEIFS`, `COUNT`, `COUNTA`, `COUNTBLANK`, `COUNTIF`, `COUNTIFS`, `MIN`, `MINIFS`, `MAX`, `MAXIFS`, `MEDIAN`, `MODE`, `MODE.SNGL`, `LARGE`, `SMALL`, `RANK`, `RANK.EQ`, `PERCENTILE`, `PERCENTILE.INC`, `QUARTILE`, `QUARTILE.INC`, `STDEV`, `STDEV.S`, `STDEVP`, `STDEV.P`, `VAR`, `VAR.S`, `VARP`, `VAR.P`, `GEOMEAN`, `CORREL`, `SLOPE`, `INTERCEPT`, `FORECAST`, `FORECAST.LINEAR`.

**Choices and checks:** `IF`, `IFS`, `SWITCH`, `CHOOSE`, `IFERROR`, `IFNA`, `AND`, `OR`, `XOR`, `NOT`, `TRUE`, `FALSE`, `NA`, `ISBLANK`, `ISNUMBER`, `ISTEXT`, `ISNONTEXT`, `ISLOGICAL`, `ISEVEN`, `ISODD`, `ISERROR`, `ISERR`, `ISNA`, `N`, `T`.

**Finding things:** `XLOOKUP`, `XMATCH`, `VLOOKUP`, `HLOOKUP`, `LOOKUP`, `INDEX`, `MATCH`, `ROW`, `ROWS`, `COLUMN`, `COLUMNS`.

**Numbers:** `ABS`, `SIGN`, `ROUND`, `ROUNDUP`, `ROUNDDOWN`, `MROUND`, `CEILING`, `FLOOR`, `INT`, `TRUNC`, `EVEN`, `ODD`, `MOD`, `QUOTIENT`, `GCD`, `LCM`, `FACT`, `COMBIN`, `PERMUT`, `POWER`, `SQRT`, `EXP`, `LN`, `LOG`, `LOG10`, `PI`, `SIN`, `COS`, `TAN`, `ASIN`, `ACOS`, `ATAN`, `ATAN2`, `SINH`, `COSH`, `TANH`, `RADIANS`, `DEGREES`, `RAND`, `RANDBETWEEN`.

**Money:** `PMT`, `IPMT`, `PPMT`, `PV`, `FV`, `NPER`, `RATE`, `NPV`, `IRR`, `SLN`.

**Dates and times:** `DATE`, `DATEVALUE`, `TIME`, `TODAY`, `NOW`, `YEAR`, `MONTH`, `DAY`, `WEEKDAY`, `WEEKNUM`, `ISOWEEKNUM`, `HOUR`, `MINUTE`, `SECOND`, `DAYS`, `DATEDIF`, `EDATE`, `EOMONTH`, `NETWORKDAYS`, `WORKDAY`.

**Text:** `TEXT`, `VALUE`, `CONCAT`, `CONCATENATE`, `TEXTJOIN`, `LEFT`, `RIGHT`, `MID`, `LEN`, `FIND`, `SEARCH`, `REPLACE`, `SUBSTITUTE`, `TEXTBEFORE`, `TEXTAFTER`, `UPPER`, `LOWER`, `PROPER`, `TRIM`, `CLEAN`, `REPT`, `EXACT`, `CHAR`, `UNICHAR`, `CODE`, `UNICODE`.

Good to know:

- Tests such as `COUNTIF(A:A, "pea*")` and exact lookups read `*` as any text and `?` as one character. Write `~*` or `~?` for the characters themselves.
- `XLOOKUP` over several columns, and `INDEX` with a 0, answer a whole row or column, which `SUM` and the like can use. A cell shows one value, so results don't spill into the cells beside it.
- `RAND` and `RANDBETWEEN` pick again when a file is opened or a cell they use changes.
- Not there yet: `OFFSET`, `INDIRECT`, `SUBTOTAL` and array formulas. A cell from an Excel file that uses one keeps the value it came with, and Redcell says so when it opens the file.
