# Bank Loan Default Risk Analysis (SQL)

I wanted to know one thing: before a bank gives a loan, is there anything in the customer's account that hints the loan will go bad?

## Data

I used the Berka (PKDD'99) dataset, anonymised records from a Czech bank between 1993 and 1998. It has 8 tables, with 682 loans and 1,056,320 transactions.

- Column guide: https://sorry.vse.cz/~berka/challenge/pkdd1999/berka.htm
- Where I downloaded it: https://github.com/zhouxu-ds/loan-default-prediction

The raw data is not in this repository.

I call a loan **bad** if its status is B (contract finished, not paid) or D (still running, client in debt).

Tools: MySQL 8 and MySQL Workbench.

## Cleaning

The dates were stored as YYMMDD numbers, so I turned them into real dates. Gender and date of birth are both packed into one birth number, and I split them out. I named the `order` table `orders` because `order` is a reserved word in SQL.

## What I found

- 76 of the 682 loans (11.14%) are bad.
- 27 borrowers had a negative balance before taking the loan. All 27 loans turned bad. For everyone else the rate was 7.48%.
- When the monthly instalment was under 10% of monthly deposits, 5.11% of loans went bad. At 30% or more it was 23.86%.
- Loans of 300K and above went bad 20.73% of the time, compared with 7.54% for loans under 100K.
- Age made little difference. Every age group was between about 10% and 12%.

## What I would suggest to the bank

Look at the balance history before approving, and treat a negative balance as a serious warning. Review the file carefully when the instalment reaches 30% of average monthly deposits. Add an extra check for loans of 200K and above.

## Results

### 1. Loan overview
![Loan overview](outputs/q1_loan_overview.png)

### 2. Loan amount and duration
![Amount](outputs/q2a_amount_risk.png)
![Duration](outputs/q2b_duration_risk.png)

### 3. Region
![Region](outputs/q3_region_risk.png)

### 4. Borrower age
![Age](outputs/q4_age_risk.png)

### 5. Average balance before the loan
![Balance](outputs/q5_balance.png)

### 6. Negative balance before the loan
![Negative balance](outputs/q6_negative_balance.png)

### 7. Instalment as a share of income
![Instalment share](outputs/q7_instalment_share.png)

### 8. Running loans to watch
![Summary](outputs/q8_summary.png)
![Watchlist](outputs/q8_watchlist.png)

## Limitations

- This is old data from one Czech bank. It says nothing about Bangladesh.
- 682 loans is a small sample, and some groups are much smaller.
- The data has no income column, so I estimated income from average monthly deposits.
- The youngest borrower comes out as 13 years old, which looks like a data problem.
- The watchlist is a simple two-rule check. I have not tested it as a prediction model.

## Files

- `sql/02_clean_data.sql`: cleaning views
- `sql/04_risk_analysis.sql`: analysis queries
- `sql/05_risk_flags_view.sql`: watchlist view


