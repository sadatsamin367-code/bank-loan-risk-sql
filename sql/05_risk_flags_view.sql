-- Watchlist of running loans (status C) with two warning signs:
-- amount of 200K or more, and instalment of 30% or more of monthly deposits
USE bank_loan;

CREATE OR REPLACE VIEW loan_watchlist AS
WITH monthly AS (
  SELECT l.loan_id, t.date DIV 100 AS yr_month, SUM(t.amount) AS deposits
  FROM loan l
  JOIN trans t ON t.account_id = l.account_id
    AND t.type = 'PRIJEM'
    AND t.date DIV 100 < l.date DIV 100
  WHERE l.status = 'C'
  GROUP BY l.loan_id, yr_month
),
income AS (
  SELECT loan_id, AVG(deposits) AS monthly_income
  FROM monthly
  GROUP BY loan_id
)
SELECT
  l.loan_id, l.account_id, l.amount, l.payments,
  (l.amount >= 200000) + (l.payments / i.monthly_income >= 0.30) AS warning_signs
FROM loan l
JOIN income i ON l.loan_id = i.loan_id;
