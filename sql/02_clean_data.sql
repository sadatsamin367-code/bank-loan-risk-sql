-- Data cleaning: turn text/number values into real dates, gender and birth date
USE bank_loan;

CREATE OR REPLACE VIEW loan_clean AS
SELECT *, STR_TO_DATE(date, '%y%m%d') AS loan_date FROM loan;

CREATE OR REPLACE VIEW account_clean AS
SELECT *, STR_TO_DATE(date, '%y%m%d') AS open_date FROM account;

CREATE OR REPLACE VIEW trans_clean AS
SELECT *, STR_TO_DATE(date, '%y%m%d') AS trans_date FROM trans;

CREATE OR REPLACE VIEW card_clean AS
SELECT *, STR_TO_DATE(LEFT(issued, 6), '%y%m%d') AS issued_date FROM card;

CREATE OR REPLACE VIEW client_clean AS
SELECT *,
  IF(SUBSTRING(birth_number, 3, 2) > 50, 'F', 'M') AS gender,
  STR_TO_DATE(
    CONCAT('19', birth_number - IF(SUBSTRING(birth_number, 3, 2) > 50, 5000, 0)),
    '%Y%m%d') AS birth_date
FROM client;

-- Index to speed up transaction joins (run once)
CREATE INDEX idx_trans_account ON trans (account_id, date);
