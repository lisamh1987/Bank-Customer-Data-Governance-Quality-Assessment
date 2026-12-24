-- SQLite examples. Run against a locally imported customers table; see the README.
-- Grain and unique ID counts; null ID excluded from distinct count.
SELECT COUNT(*) AS rows, COUNT(DISTINCT CustomerId) AS distinct_ids,
       SUM(CASE WHEN CustomerId IS NULL THEN 1 ELSE 0 END) AS missing_ids
FROM customers;

-- Duplicate IDs (review, do not simply delete).
SELECT CustomerId, COUNT(*) AS occurrences FROM customers
WHERE CustomerId IS NOT NULL GROUP BY CustomerId HAVING COUNT(*) > 1;

-- Domain exceptions; NULL explicitly counted rather than dropped.
SELECT COUNT(*) AS invalid_geography FROM customers
WHERE Geography IS NULL OR Geography NOT IN ('France','Germany','Spain');

-- Proposed credit score rule.
SELECT COUNT(*) AS invalid_credit_score FROM customers
WHERE CreditScore IS NULL OR typeof(CreditScore) NOT IN ('integer','real')
   OR CreditScore < 350 OR CreditScore > 850 OR CreditScore <> CAST(CreditScore AS INTEGER);

-- Cross-field consistency.
SELECT COUNT(*) AS invalid_age_tenure FROM customers
WHERE Age IS NULL OR Tenure IS NULL OR Tenure > Age;

-- Zero balances are a business observation, not a defect by themselves.
SELECT COUNT(*) AS zero_balances FROM customers WHERE Balance = 0;

-- Churn share by geography, after validation of the Exited domain.
SELECT Geography, COUNT(*) AS customers, SUM(Exited) AS exited,
       ROUND(100.0*SUM(Exited)/NULLIF(COUNT(*),0),2) AS churn_pct
FROM customers GROUP BY Geography ORDER BY churn_pct DESC;
