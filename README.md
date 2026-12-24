# Local data

Download Bank Customer Churn at https://mavenanalytics.io/data-playground and extract the original Bank_Churn.csv here. Do not upload the raw data, controlled test data, or original profiling workbooks containing customer rows to a public repository. The project includes only aggregate and redacted output; the provided data dictionary was consulted and its definitions summarized in the project's own metadata register.

# Bank Customer Data Governance & Quality Assessment

**Independent CDMP portfolio case study**  
Lisa Honig | Certified Data Management Professional (CDMP) â€“ Associate  
Project role: Junior Data Governance & Quality Analyst (simulated)

## Executive summary

A fictional regional bank needs reliable customer information for retention reporting and operational decisions. This project evaluates the quality and governance of a single customer snapshot from Maven Analytics' Bank Customer Churn dataset, tests validation controls, and recommends a practical stewardship and monitoring framework.

The original extract contains **10,000 customer records and 13 attributes**. All 130,000 cells are populated; there are 10,000 distinct customer IDs and no duplicate full rows. The original extract passes all 15 implemented validation rules. A controlled negative test introduces 15 cell edits and detects 18 failed checks across 16 records. A subsequent restoration and retest returns zero failed checks. These results establish a reproducible baseline for the extract, but cannot certify real-world accuracy or timeliness.

| Key measure | Result |
|---|---:|
| Original records / fields | 10,000 / 13 |
| Observed cell completeness | 100% |
| Customer ID uniqueness (distinct nonblank IDs Ã· populated IDs) | 100% |
| Baseline failed rule checks | 0 of 150,000 |
| Controlled test failed checks | 18 of 150,000 |
| Test rows affected | 16 of 10,000 |
| Restored retest failed checks | 0 of 150,000 |
| Exited customers (snapshot) | 2,037 (20.37%) |

**Recommended decision:** Use the extract for training and exploratory reporting. Before adopting the data for production decisions, assign ownership, confirm source provenance and snapshot timing, validate financial units and business thresholds, and introduce per-rule monitoring with documented exception closure.

> This is an independent, simulated project using a public practice dataset; it does not represent work performed for a bank or for DoorDash. Governance roles, policies and targets are proposed, not implemented at a real institution.

## 1. Business scenario and scope

The fictional Customer Operations team wants consistent reporting on customer churn. The Data Governance Council is concerned about inconsistent customer identifiers, undocumented data definitions, and the possibility that invalid records could flow into reporting. As the assigned analyst, I evaluate the extract's structural and rule-level quality, document metadata, design controls, and recommend accountable ownership.

**Business questions**
- Are customer identifiers populated and unique within this extract?
- Are customer attributes consistent with source definitions and proposed business rules?
- Can the controls detect known defects without changing the original CSV?
- What governance and metadata gaps could compromise reporting reliability?
- Who should approve rules, resolve exceptions, and monitor ongoing quality?

**In scope:** customer snapshot, 13 attributes, provided source dictionary, Week 1 profiling, Week 2 control tests, proposed governance and lifecycle controls, exploratory churn analysis, reproducible validation and SQL examples.

**Out of scope:** live bank systems; customer identity matching across systems; verification of real-world balances, age or salary; time-series churn analysis; predictive modeling; regulatory certification. No actual bank architecture, policies, source-to-source lineage, refresh SLA, or currency conventions were supplied. The separate messy Excel version is not used in this assessment.

## 2. Data discovery and asset inventory

| Inventory item | Description |
|---|---|
| Asset | BANK-001 â€” Bank Customer Churn |
| Source | Maven Analytics Data Playground, `Bank_Churn.csv` and bundled data dictionary |
| Format | CSV with header |
| Grain | One record per customer ID, as observed in this extract |
| Volume | 10,000 records; 13 fields; 130,000 data cells |
| Candidate primary key | CustomerId (nonblank and unique in this extract) |
| Source system / snapshot date | Unknown |
| Owner / steward | Proposed Customer Operations owner and Customer Data Steward |
| Currency / salary reporting period | Not documented |
| Refresh and retention | Not documented; obtain approval before production use |
| Classification | Treat as restricted in the fictional bank due to identifiers and financial data; public practice source is handled separately |

The source dictionary documents geography, tenure in years and the binary indicators. It does not provide authoritative range limits, currency or timing. The [field profile](results/field_profile.csv), [data dictionary and classification register](artifacts/data_dictionary.csv) and [business glossary](artifacts/business_glossary.csv) give field-level details.

### Initial profile

| Attribute | Observed minimum | Observed maximum | Mean |
|---|---:|---:|---:|
| CreditScore | 350 | 850 | 650.53 |
| Age | 18 | 92 | 38.92 |
| Tenure | 0 | 10 | 5.01 |
| Balance (currency unknown) | 0.00 | 250,898.09 | 76,485.89 |
| NumOfProducts | 1 | 4 | 1.53 |
| EstimatedSalary (currency/period unknown) | 11.58 | 199,992.48 | 100,090.24 |

Observed ranges are evidence for discussion, not automatically approved limits. The 3,617 zero balances (36.17%) and unusually low minimum estimated salary are investigation items; neither is classified as a defect without a confirmed business requirement.

## 3. Data quality assessment

| Dimension | What was assessed | Outcome |
|---|---|---|
| Completeness | All 13 fields populated | 100% observed; 0 missing cells |
| Uniqueness | CustomerId and full-row duplicates | 10,000 distinct IDs; 0 duplicate rows |
| Validity | Documented domains plus provisional type/range rules | No failures under implemented rules |
| Consistency | Tenure cannot exceed age | No failures; limited cross-field scope |
| Accuracy | Comparison with authoritative source | Not assessed; source unavailable |
| Timeliness | Snapshot freshness vs. SLA | Not assessed; dates and SLA unavailable |

The [rule register](artifacts/data_quality_rules.csv) defines each of the 15 checks, its severity, basis, target and owner. Rules supported by the source dictionary include identifier uniqueness, geography, gender categories and binary values. Other checks (such as 350â€“850 for credit score, 1â€“4 products and nonnegative balance) are training assumptions requiring approval. In particular, a legitimate overdraft may produce a negative balance.

### Validation control test

A copy of the original is modified in memory. One change is made per selected row, including a blank ID, duplicated ID, missing surname, invalid score, invalid country, inappropriate binary indicators and an inconsistent tenure. The original remains unchanged.

| Stage | Checks | Failed checks | Affected rows | Rule-level pass rate | Record-level pass rate |
|---|---:|---:|---:|---:|---:|
| Original | 150,000 | 0 | 0 | 100% | 100% |
| Controlled negative test | 150,000 | 18 | 16 | 99.988% | 99.84% |
| Restored retest | 150,000 | 0 | 0 | 100% | 100% |

All 15 modified rows were detected. A missing ID violates completeness, uniqueness/key requirement and identifier validity. Both rows sharing one duplicated ID fail the uniqueness test, which accounts for the additional affected row. Thus, 15 edited cells produce 18 failed checks across 16 rows. Test coverage demonstrates detection for specific scenarios, not proof that all conceivable defects will be detected.

- [Rule-by-rule results](results/rule_results.csv)
- [Test case design](results/controlled_test_cases.csv)
- [Exception log](results/controlled_test_exceptions.csv) (row references only)
- [Quality scorecard](results/quality_scorecard.csv)
- [Reproducible assessment script](analysis/run_assessment.py)

The exception log records the state when the negative test was run. The restoration uses the original values and successfully retests. In production, a steward would investigate root cause, approve correction and independently verify closure rather than overwrite records based solely on a rule failure.

## 4. Business insight: customer churn

The dataset's binary Exited flag identifies 2,037 exited customers and 7,963 retained customers. Because the observation period is not supplied, these are snapshot proportions rather than annual or monthly churn rates.

| Geography | Customers | Exited | Retained | Churn share |
|---|---:|---:|---:|---:|
| Germany | 2,509 | 814 | 1,695 | 32.44% |
| Spain | 2,477 | 413 | 2,064 | 16.67% |
| France | 5,014 | 810 | 4,204 | 16.15% |
| **Overall** | **10,000** | **2,037** | **7,963** | **20.37%** |

Germany's observed proportion exceeds the overall figure by 12.07 percentage points. This is a business observation, not a data defect or proof of causation. A retention analyst should examine membership activity, product count, age and other characteristics, then confirm consistent source definitions and sampling before acting.

See [geography results](results/churn_by_geography.csv) and [reference distributions](results/reference_distribution.csv).

## 5. Governance and stewardship operating model

Customer Operations should own BANK-001 and approve its business definitions, required fields, validity thresholds and access needs. The Customer Data Steward maintains metadata and approved reference values, triages exceptions and coordinates correction. Data Engineering/IT operates ingestion, constraints, lineage and technical security. The analyst executes profiling and controls, documents exceptions, and prepares monitoring. Information Security advises on access, retention and classification. The Data Governance Council approves policy and resolves cross-functional issues.

The [governance charter](docs/governance_charter.md) specifies decision rights, issue handling and proposed review cadence. The [RACI matrix](artifacts/raci.csv) establishes a single accountable role per activity. These are target-state designs, not an existing bank structure.

### Issue lifecycle

1. Run controls on the incoming extract; retain execution date, source hash, rule version and counts.
2. Capture failed record references, rule, severity, evidence and reporting impact. Avoid unnecessary personal details in the log.
3. Quarantine records with critical key or outcome failures; do not delete records or replace zeroes without a verified cause.
4. Steward investigates source, transformation and possible legitimate exceptions; owner approves the action.
5. Engineering or authorized source owner corrects the process/data, then the analyst reruns controls and verifies reconciled counts.
6. Close with evidence, approver and completion date; review recurrence and escalate overdue issues.

## 6. Metadata, reference data, master data and security

The dictionary classifies fields using hypothetical banking sensitivity. CustomerId is a candidate key and must be unique within the extract; it is not proven to be an enterprise-wide golden record. Surname cannot serve as a unique key. Cross-system identity matching requires additional approved identifiers and a source hierarchy. Proposed survivorship relies on verified authoritative data and a steward review of ambiguous matches, not guesses based on name or age.

The [reference data register](artifacts/reference_data.csv) documents geography, gender categories and binary code meanings. The two gender values describe the supplied dataset only; they are not a general policy on gender or identity. Production domains must be managed by business owners, with version, effective date, approval and impact review.

For a real bank, restrict customer identifiers, personal information and financial attributes by role and least privilege; use approved access, encryption, audit logs, secure storage, retention and deletion procedures. Analytics should use pseudonymous IDs and aggregated output when possible. The public portfolio deliberately excludes raw customer rows, names, original IDs and row-level financial values. Obtain the original data separately and confirm redistribution terms before publishing.

## 7. Data architecture, modeling and lineage

The following is **observed project-level lineage**, not evidence of actual banking source systems.

```mermaid
flowchart TD
    A["Maven CSV + source dictionary"] --> B["Read-only source copy"]
    B --> C["Parsed staging records"]
    C --> D["15 validation rules"]
    D --> E["Baseline scorecard + exception log"]
    D --> F["Controlled test branch"]
    F --> G["Restore from source + retest"]
    C --> H["Validated churn aggregates"]
    E --> I["Governance review & remediation"]
    H --> I
```

A proposed target architecture would separate a raw staging table, approved customer table, reference code tables, data-quality run table and exception table. The customer table has CustomerId as a candidate primary key. In an actual implementation, a rejected-record queue preserves anomalies without contaminating trusted reporting. Keep raw extracts immutable and log hashes, source and load timestamps, rule versions and business approvals.

The [lineage and model notes](docs/lineage_and_model.md) provide source-to-target mappings and proposed relationships. [SQLite query examples](sql/validation_queries.sql) demonstrate counts, duplicate checks, domain validation, age/tenure consistency and churn reporting.

## 8. Risk and controls

| Risk | Impact | Proposed control | Priority |
|---|---|---|---|
| Missing or duplicate IDs | Misidentified customers; double-counted reports | Mandatory unique key checks, isolate failed rows | Critical |
| Invalid exit indicator | Incorrect retention reporting | Binary domain gate, approved source reconciliation | Critical |
| Unknown snapshot date and source | Unverifiable freshness and provenance | Source manifest, timestamp, owner-approved refresh SLA | High |
| Unapproved financial units or thresholds | Misleading balance/salary analysis | Currency and period metadata, owner rule approval | High |
| Personal/financial data exposure | Unauthorized access or sharing | Least privilege, classification, aggregation | High |
| Repeated defects | Recurring inaccurate reports | Issue log, root cause, retest and trend reviews | Medium |

The [risk and controls register](artifacts/risk_controls.csv) gives proposed owners and evidence requirements. Severity/priority are project recommendations, not actual enterprise risk ratings.

## 9. Monitoring and implementation roadmap

| Metric | Proposed threshold / cadence | Baseline |
|---|---|---|
| CustomerId completeness | 100%; each load | 100% |
| CustomerId uniqueness/key validity | 100%; each load | 100% |
| Exited domain validity | 100%; each load | 100% |
| Overall rule pass rate | â‰¥99.5%; weekly | 100% |
| Critical unresolved exceptions | 0 before trusted reporting | 0 detected under baseline rules |
| Exceptions resolved within SLA | â‰¥95%; monthly | Not measurable without dated cases |
| Freshness | Approved SLA required | Not measurable |

A 99.988% controlled test pass rate would exceed the aggregate threshold despite key failures. Therefore critical individual rules must gate release; the aggregate only summarizes implemented rule checks. Do not calculate an all-dimension quality score from untested accuracy and timeliness.

| Phase | Priority actions | Acceptance criteria |
|---|---|---|
| Days 1â€“30 | Assign owner/steward; confirm source definitions, dates and financial units; approve critical rules | Signed asset inventory, dictionary and rule approvals |
| Days 31â€“60 | Establish scheduled controls, reject queue, exception workflow, access review and source reconciliation | Documented test evidence, critical gates and approved correction procedure |
| Days 61â€“90 | Create recurring scorecard, trend review and data governance reporting; test refresh SLA | Owner-approved monitoring dashboard and escalation review |

## 10. Skills and professional relevance

This case brings together data profiling, rule-based validation, controlled testing, exception handling, stewardship, metadata, reference data, logical design, classification, root cause analysis, SQL and quality KPI reporting. It complements a CDMP Associate credential and transferable professional experience in quality review, ML model calibration, audit documentation and financial reconciliation.

| DMBOK knowledge area | Evidence in this project |
|---|---|
| Data Quality | Executed baseline/test/retest, 15 controls, scorecard and exceptions |
| Metadata Management | Dictionary, glossary, field profile |
| Data Governance | Proposed charter, RACI, rule approval and roadmap |
| Reference & Master Data | Proposed master key and governed reference domains |
| Data Modeling & Design | Proposed logical tables and relationships |
| Data Architecture | Project lineage and target design |
| Data Storage & Operations | Read-only source, reproducible load and retention proposal |
| Data Integration & Interoperability | Proposed mapping and validation gates; no live integration |
| Data Security | Proposed classifications and public-portfolio safeguards |
| Document & Content Management | Versioned artifacts, issue evidence and approval procedure |
| Data Warehousing & BI | Validated snapshot counts, churn results and KPI definitions; no production BI deployment |

## 11. How to reproduce this case

1. Download the **Bank Customer Churn** dataset from [Maven Analytics Data Playground](https://mavenanalytics.io/data-playground). Use the original `Bank_Churn.csv` from the package, not the messy workbook. Place it in the local `data/` folder. No raw dataset is bundled; check Maven's terms before redistributing.
2. From the repository root, run Python 3 (standard library only):

   ```bash
   python analysis/run_assessment.py data/Bank_Churn.csv
   ```

   The script writes aggregate CSV/JSON evidence to `results/`. It creates the controlled and restored records only in memory. It independently cross-checks geography totals/rates and duplicate ID counts in SQLite and smoke-tests the delivered SQL queries. A changed CSV may produce different results; compare its checksum with [the assessment summary](results/assessment_summary.json).
3. Review the results and compare them with the included baseline. Use the [Excel practice guide](docs/excel_practice.md) to reproduce selected rules independently.
4. Before publishing, review the proposed governance artifacts, customize the language, and be prepared to explain why provisional thresholds require owner approval. Do not commit customer-level data.

**Evidence sources:** Maven-provided `Bank_Churn.csv` and `Bank_Churn_Data_Dictionary.csv`; prior Week 1 `Data_Inventory_and_Profiling.xlsx` and Week 2 `Week_2_Data_Quality_Assessment.xlsx` were reconciled against the independently rerun analysis. The source snapshot date was not supplied. The raw data is not included in this repository.

**Limitations:** Single-table training extract. The validation rules are partly provisional and do not certify accuracy, timeliness or production fitness. The governance model, access controls, roadmap and target architecture are designed recommendations; no institutional deployment or stakeholder approvals occurred.

