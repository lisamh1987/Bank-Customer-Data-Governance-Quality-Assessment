# Customer data governance charter (proposed)

**Asset:** BANK-001 | **Scope:** Customer snapshot, related metadata and retention reporting | **Sponsor:** Customer Operations data owner (fictional)

## Purpose and decision rights
Protect trust in customer reporting by ensuring definitions, critical data elements and validation rules are documented, operational controls are reproducible, and exceptions have accountable owners. The Council approves policy and escalated cross-domain decisions; the Customer Operations owner approves customer definitions, validation rules, access and remediation priorities. The steward maintains the registers and coordinates issue management. Engineering/IT implements technical controls. The analyst runs checks and provides evidence. Information Security reviews classification and least-privilege access.

## Required policy standards
- Register each extract with source system, approved data owner, steward, grain, version, snapshot/load timestamps, expected delivery cadence, retention and classification. Unknown metadata remains open until verified.
- Version business definitions and allowed values. Require owner approval and effective dates before promoting rule changes; evaluate downstream report and historical-series impact.
- Maintain a read-only source and working/staging copy. Prevent direct edits to source extracts. Publish only approved, validated aggregates to authorized audiences.
- Gate trusted reports on critical ID and Exited failures. Document other failures and obtain owner-approved exceptions before release. No failed or untested records should silently count as valid.
- Define accuracy reconciliation with the authoritative source; verify freshness against an approved SLA. Until these are available, label accuracy and timeliness unassessed.
- Retain evidence of rule execution, exception decisions, retests and approvals subject to an approved retention schedule. Restrict customer-level records and exception evidence to authorized users.

## Issue service levels (proposed)
| Severity | Response target | Resolution target | Escalation |
|---|---|---|---|
| Critical | Same business day | Before trusted reporting resumes | Owner and Council |
| High | 1 business day | 5 business days | Owner |
| Medium | 3 business days | 10 business days | Steward; owner if overdue |

Targets are hypothetical and subject to agreement. If resolution cannot occur within SLA, document reason, interim mitigation, revised due date, and owner-approved exception.

## Review cadence and evidence
- Each delivery: owner-approved critical rules plus source/target count reconciliation and load timestamp.
- Weekly: steward reviews open exceptions, recurring failures, affected records and aggregate/per-rule quality.
- Monthly: owner reviews SLA performance, freshness, accuracy reconciliation and access exceptions; Council resolves escalated decisions.
- Quarterly or on material change: review data dictionary, classification, access, retention, rule thresholds and lineage.

## Change and exception records
Record issue/run ID, rule version, source row/key under restricted access, evidence, severity, impact, assignee, date raised, root cause, action, due date, retest result, approver and closure date. Owner approves business exceptions; steward tracks expiration and recurrence. The analyst verifies closure independently where practicable.

**Approval status:** Proposed for a fictional banking case. No real approvals or production rollout occurred.
