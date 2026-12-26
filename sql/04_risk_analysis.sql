USE bank_loan;

-- =============================================
-- QUESTION 1
-- How many loans are there, what is the total amount,
-- and what percentage are bad loans (status B or D)?
-- =============================================
SELECT
  COUNT(*) AS total_loans,
  SUM(amount) AS total_amount,
  SUM(CASE WHEN status IN ('B','D') THEN 1 ELSE 0 END) AS bad_loans,
  ROUND(SUM(CASE WHEN status IN ('B','D') THEN 1 ELSE 0 END) * 100.0
        / COUNT(*), 2) AS bad_loan_percent
FROM loan_clean;

-- =============================================
-- QUESTION 2A
-- Does the bad loan rate change with loan amount?
-- =============================================
SELECT
  CASE
    WHEN amount < 100000 THEN '1. Below 100K'
    WHEN amount < 200000 THEN '2. 100K - 199K'
    WHEN amount < 300000 THEN '3. 200K - 299K'
    ELSE '4. 300K and above'
  END AS amount_group,
  COUNT(*) AS total_loans,
  SUM(status IN ('B','D')) AS bad_loans,
  ROUND(AVG(status IN ('B','D')) * 100, 2) AS bad_loan_percent
FROM loan_clean
GROUP BY amount_group
ORDER BY amount_group;

-- =============================================
-- QUESTION 2B
-- Does the bad loan rate change with loan duration?
-- =============================================
SELECT
  duration AS duration_months,
  COUNT(*) AS total_loans,
  SUM(status IN ('B','D')) AS bad_loans,
  ROUND(AVG(status IN ('B','D')) * 100, 2) AS bad_loan_percent
FROM loan_clean
GROUP BY duration
ORDER BY duration;

-- =============================================
-- QUESTION 3
-- Which regions have the highest bad loan rate?
-- =============================================
SELECT
  d.A3 AS region,
  COUNT(*) AS total_loans,
  SUM(l.status IN ('B','D')) AS bad_loans,
  ROUND(AVG(l.status IN ('B','D')) * 100, 2) AS bad_loan_percent
FROM loan_clean l
JOIN account a ON l.account_id = a.account_id
JOIN district d ON a.district_id = d.A1
GROUP BY d.A3
ORDER BY bad_loan_percent DESC;

-- =============================================
-- QUESTION 4
-- Does the bad loan rate change with borrower age?
-- =============================================
WITH borrower AS (
  SELECT
    l.status,
    TIMESTAMPDIFF(YEAR, c.birth_date, l.loan_date) AS age
  FROM loan_clean l
  JOIN disp d ON l.account_id = d.account_id AND d.type = 'OWNER'
  JOIN client_clean c ON d.client_id = c.client_id
)
SELECT
  CASE
    WHEN age < 30 THEN '1. Under 30'
    WHEN age < 40 THEN '2. 30 - 39'
    WHEN age < 50 THEN '3. 40 - 49'
    ELSE '4. 50 and above'
  END AS age_group,
  COUNT(*) AS total_loans,
  SUM(status IN ('B','D')) AS bad_loans,
  ROUND(AVG(status IN ('B','D')) * 100, 2) AS bad_loan_percent
FROM borrower
GROUP BY age_group
ORDER BY age_group;

-- =============================================
-- QUESTION 5
-- What was the average account balance before the loan,
-- for good loans and bad loans?
-- =============================================
WITH before_loan AS (
  SELECT l.loan_id, l.status, AVG(t.balance) AS avg_balance
  FROM loan l
  JOIN trans t ON t.account_id = l.account_id AND t.date < l.date
  GROUP BY l.loan_id, l.status
)
SELECT
  IF(status IN ('B','D'), 'Bad', 'Good') AS loan_type,
  COUNT(*) AS total_loans,
  ROUND(AVG(avg_balance), 2) AS avg_balance_before_loan
FROM before_loan
GROUP BY loan_type;

-- =============================================
-- QUESTION 6
-- Are loans riskier if the account balance
-- went negative before the loan?
-- =============================================
WITH before_loan AS (
  SELECT l.loan_id, l.status, MIN(t.balance) AS min_balance
  FROM loan l
  JOIN trans t ON t.account_id = l.account_id AND t.date < l.date
  GROUP BY l.loan_id, l.status
)
SELECT
  IF(min_balance < 0, 'Went negative', 'Never negative') AS balance_history,
  COUNT(*) AS total_loans,
  SUM(status IN ('B','D')) AS bad_loans,
  ROUND(AVG(status IN ('B','D')) * 100, 2) AS bad_loan_percent
FROM before_loan
GROUP BY balance_history;

-- =============================================
-- QUESTION 7
-- Does risk rise when the monthly instalment is a
-- bigger share of monthly income?
-- (Income = average monthly deposits before the loan)
-- =============================================
WITH monthly AS (
  SELECT
    l.loan_id, l.status, l.payments,
    t.date DIV 100 AS yr_month,
    SUM(t.amount) AS deposits
  FROM loan l
  JOIN trans t ON t.account_id = l.account_id
    AND t.type = 'PRIJEM'
    AND t.date DIV 100 < l.date DIV 100
  GROUP BY l.loan_id, l.status, l.payments, yr_month
),
ratio AS (
  SELECT loan_id, status, payments / AVG(deposits) * 100 AS pct
  FROM monthly
  GROUP BY loan_id, status, payments
)
SELECT
  CASE
    WHEN pct < 10 THEN '1. Below 10%'
    WHEN pct < 20 THEN '2. 10% - 20%'
    WHEN pct < 30 THEN '3. 20% - 30%'
    ELSE '4. 30% and above'
  END AS instalment_share,
  COUNT(*) AS total_loans,
  SUM(status IN ('B','D')) AS bad_loans,
  ROUND(AVG(status IN ('B','D')) * 100, 2) AS bad_loan_percent
FROM ratio
GROUP BY instalment_share
ORDER BY instalment_share;

-- =============================================
-- QUESTION 8
-- Which running loans need attention?
-- (Run 05_risk_flags_view.sql first)
-- =============================================
SELECT warning_signs, COUNT(*) AS running_loans
FROM loan_watchlist
GROUP BY warning_signs
ORDER BY warning_signs DESC;

SELECT
  RANK() OVER (ORDER BY warning_signs DESC, amount DESC) AS risk_rank,
  loan_id, account_id, amount, payments, warning_signs
FROM loan_watchlist
ORDER BY risk_rank
LIMIT 10;
