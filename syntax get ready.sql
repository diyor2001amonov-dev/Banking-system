--Топ-3 клиентов с наибольшим общим балансом по всем счетам
--1
select top 3
    CustomerID,
    sum(Balance) as TotalBalance
from Accounts
group by CustomerID
order by TotalBalance desc;
--Клиенты, у которых более одного активного кредита
--2
select CustomerID,
       Count(*) as ActiveLoanCount
from Loans
Where Status = 'Active'
Group by CustomerID
having count(*) > 1;
--Транзакции, помеченные как мошеннические
--3
select * from Transactions where status = 'Fraudulent'
--Общая сумма выданных кредитов по филиалам
--4
SELECT 
    b.BranchName,
    COUNT(l.LoanID) AS TotalLoans,
    SUM(l.Amount) AS LoanSum
FROM Loans l
JOIN Accounts a ON l.CustomerID = a.CustomerID
JOIN Branches b ON a.BranchID = b.BranchID
WHERE l.Status = 'Active'
GROUP BY b.BranchName
ORDER BY LoanSum DESC;
--Клиенты, совершившие несколько крупных транзакций (свыше 10 000) за короткий промежуток времени (менее 1 часа)
--5
WITH x AS (
    SELECT
        a.CustomerID,
        t.TransactionID,
        t.Amount,
        t.Date AS TxDate,
        LAG(t.Date) OVER (PARTITION BY a.CustomerID ORDER BY t.Date) AS PrevTx
    FROM Transactions t
    JOIN Accounts a ON a.AccountID = t.AccountID
    WHERE t.Amount > 10000
      AND t.Status <> 'Fraudulent'
)
SELECT
    CustomerID,
    TransactionID,
    Amount,
    TxDate
FROM x
WHERE PrevTx IS NOT NULL
  AND DATEDIFF(MINUTE, PrevTx, TxDate) < 60
ORDER BY CustomerID, TxDate;
--Клиенты, совершившие транзакции из разных стран в течение 10 минут, что является общим сигналом возможного мошенничества
--6
WITH Tx AS (
    SELECT
        TransactionID,
        AccountID,
        [Date],
        CASE 
            WHEN ReferenceNo IS NOT NULL 
                 AND CHARINDEX('-', ReferenceNo) > 1
            THEN LEFT(ReferenceNo, CHARINDEX('-', ReferenceNo) - 1)
            ELSE NULL
        END AS CountryCode
    FROM Transactions
)
SELECT
    t1.AccountID,
    t1.TransactionID AS Tx1,
    t2.TransactionID AS Tx2,
    t1.CountryCode AS Country1,
    t2.CountryCode AS Country2,
    t1.[Date] AS Time1,
    t2.[Date] AS Time2,
    DATEDIFF(MINUTE, t1.[Date], t2.[Date]) AS MinutesDiff
FROM Tx t1
JOIN Tx t2
  ON t1.AccountID = t2.AccountID
  AND t1.TransactionID < t2.TransactionID
  AND t1.CountryCode IS NOT NULL
  AND t2.CountryCode IS NOT NULL
  AND t1.CountryCode <> t2.CountryCode
  AND ABS(DATEDIFF(MINUTE, t1.[Date], t2.[Date])) <= 10
ORDER BY t1.AccountID, MinutesDiff;















