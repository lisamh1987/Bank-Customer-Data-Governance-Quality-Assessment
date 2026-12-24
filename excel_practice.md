# Excel reproduction guide

Use the original Maven CSV in a separate workbook with a worksheet named **Raw Data**. Import your private controlled test CSV to **Test Data** (same A:M field layout), or make the listed controlled edits on a working copy. Preserve the source file. Rows 2–10001 contain the data. Select cell N2 onward in Test Data for row-level tests; if you use a different worksheet layout, adjust references.

| Helper column | Rule | Formula for row 2 |
|---|---|---|
| N | DQ04 credit score | `=IFERROR(IF(AND(COUNT(C2)=1,C2>=350,C2<=850,MOD(C2,1)=0),"Pass","Fail"),"Fail")` |
| O | DQ05 geography | `=IF(OR(EXACT(D2,"France"),EXACT(D2,"Germany"),EXACT(D2,"Spain")),"Pass","Fail")` |
| P | DQ06 gender | `=IF(OR(EXACT(E2,"Male"),EXACT(E2,"Female")),"Pass","Fail")` |
| Q | DQ07 age | `=IFERROR(IF(AND(COUNT(F2)=1,F2>=18,F2<=120,MOD(F2,1)=0),"Pass","Fail"),"Fail")` |
| R | DQ08 tenure | `=IFERROR(IF(AND(COUNT(G2)=1,G2>=0,MOD(G2,1)=0),"Pass","Fail"),"Fail")` |
| S | DQ09 balance | `=IF(AND(COUNT(H2)=1,H2>=0),"Pass","Fail")` |
| T | DQ02 key requirement | `=IF(AND(A2<>"",COUNTIF($A$2:$A$10001,A2)=1),"Pass","Fail")` |
| U | DQ03 identifier format | `=IFERROR(IF(AND(COUNT(A2)=1,A2>0,MOD(A2,1)=0),"Pass","Fail"),"Fail")` |
| V | DQ10 products | `=IFERROR(IF(AND(COUNT(I2)=1,I2>=1,I2<=4,MOD(I2,1)=0),"Pass","Fail"),"Fail")` |
| W | DQ11 card flag | `=IF(AND(COUNT(J2)=1,OR(J2=0,J2=1)),"Pass","Fail")` |
| X | DQ12 active flag | `=IF(AND(COUNT(K2)=1,OR(K2=0,K2=1)),"Pass","Fail")` |
| Y | DQ13 salary | `=IF(AND(COUNT(L2)=1,L2>=0),"Pass","Fail")` |
| Z | DQ14 exit flag | `=IF(AND(COUNT(M2)=1,OR(M2=0,M2=1)),"Pass","Fail")` |
| AA | DQ15 age/tenure | `=IFERROR(IF(AND(COUNT(F2:G2)=2,MOD(F2,1)=0,MOD(G2,1)=0,G2<=F2),"Pass","Fail"),"Fail")` |
| AB | DQ01 completeness | `=IF(SUMPRODUCT(--(LEN(TRIM(A2:M2&""))=0))=0,"Pass","Fail")` |

Fill formulas down to row 10001. These formulas are intended to reproduce the 15 controlled scenarios; Excel's treatment of data types, whitespace and case can differ from Python for other edge cases. Use text/number import controls and document any differences.

In a separate summary tab, count failures in each helper column (example for N):

```excel
=COUNTIF('Test Data'!N2:N10001,"Fail")
=COUNTIF('Test Data'!N2:N10001,"Pass")/ROWS('Test Data'!N2:N10001)
```

Use the first formula for failed checks and the second for the per-rule pass rate, formatted as a percentage. Before summarizing, verify that Pass + Fail equals 10,000 for each rule. On the controlled dataset, total failures across N:AB equal 18. For distinct affected rows, add AC2:

```excel
=IF(COUNTIF(N2:AB2,"Fail")>0,"Flagged","Clear")
```

Fill down, then count Flagged cells in AC2:AC10001 (expected 16).

Germany churn share (baseline, not altered test data):

```excel
=COUNTIFS('Raw Data'!D2:D10001,"Germany",'Raw Data'!M2:M10001,1)/COUNTIF('Raw Data'!D2:D10001,"Germany")
```

Expected 32.44%. The script uses the full population and independently verifies the geography count against SQLite.

For remediation, restore only the intentionally modified cells from the source (row matching valid here because the controlled test retains row order). Rerun checks. Results should return to the baseline. Production resolution requires authoritative-source validation rather than row-position matching.
