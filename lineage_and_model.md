# Lineage and logical model

## Actual project-level flow

| Step | Input | Processing | Output | Evidence |
|---|---|---|---|---|
| 1 | Maven CSV and dictionary | Retain immutable file, record checksum and schema | Local source | assessment_summary.json |
| 2 | Source CSV | Parse integer, decimal and text values; blank becomes null | Staging records in memory | run_assessment.py |
| 3 | Staging records | Execute 15 rules; count distinct keys and affected rows | Scorecard and exceptions | rule_results.csv, quality_scorecard.csv |
| 4 | Source working copy | Introduce 15 known edits, validate, restore original values | Negative and restored test results | controlled_test_cases.csv |
| 5 | Original records (valid Exited domain) | Aggregate count and exits by geography | Churn output | churn_by_geography.csv |
| 6 | Aggregates, exceptions and metadata | Review control gaps | Proposed governance and remediation | Charter, RACI, risk register |

Exact upstream banking systems, transformations and snapshot timing are unknown. The source-to-report flow begins at the supplied file, not at a bank's operational systems.

## Proposed logical model

```mermaid
erDiagram
    CUSTOMER ||--o{ QUALITY_EXCEPTION : "may be referenced by"
    QUALITY_RUN ||--o{ QUALITY_EXCEPTION : records
    RULE ||--o{ QUALITY_EXCEPTION : identifies
    GEOGRAPHY_REF ||--o{ CUSTOMER : classifies
    CUSTOMER {
        string customer_id PK
        string geography_code FK
        int exited
        decimal balance
    }
    QUALITY_RUN {
        string run_id PK
        string source_hash
        datetime run_at
    }
    RULE {
        string rule_version_id PK
        string rule_id
        string requirement
    }
    QUALITY_EXCEPTION {
        string exception_id PK
        string run_id FK
        string rule_version_id FK
        string customer_id "nullable; failed key may be invalid"
        int staging_row
        string status
    }
    GEOGRAPHY_REF {
        string geography_code PK
        string label
        date effective_from
    }
```

The exception can exist even when no valid customer key exists; the staging row plus run ID is the necessary traceability key. Customer ID should be treated as an opaque identifier even if parsed as an integer in the input. Reference structures and rule/run tables are recommendations, not built production tables.

## Source-to-target mapping (proposed)

| Source attribute(s) | Target | Mapping / validation |
|---|---|---|
| CustomerId | Customer.customer_id | Preserve raw value in restricted staging; validate nonblank, positive integer and uniqueness; store approved ID as text |
| Surname | Customer.surname | Trim only per approved policy; do not infer or use as sole matching key |
| Geography | Customer.geography_code | Exact match against versioned approved geography reference |
| Gender | Customer.gender_code | Exact match against extract-specific reference values; do not infer |
| CreditScore, Age, Tenure, NumOfProducts | Customer typed attributes | Numeric parsing and approved bounds; age/tenure cross-field check |
| Balance, EstimatedSalary | Customer typed decimal attributes | Retain precision; require approved currency/period definitions |
| HasCrCard, IsActiveMember, Exited | Customer binary attributes | Validate 0/1 and documented definitions; no unapproved recoding |
| Derived counts and churn share | Aggregate reporting view | Count validated rows and divide exited by total in stated segment |

No time dimension is available today. Adding one requires confirmed snapshot and event dates; do not fabricate them. A relational database is an appropriate target for an identified, structured snapshot, but no live integration or enterprise MDM was implemented.
