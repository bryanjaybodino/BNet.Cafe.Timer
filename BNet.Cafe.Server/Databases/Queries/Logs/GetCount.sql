SELECT 
    COUNT(*) AS DBTotalLogs,
    IFNULL(SUM(CASE WHEN DBSource = 'BALANCE' THEN 1 ELSE 0 END), 0) AS DBTotalBalances,
    IFNULL(SUM(CASE WHEN DBSource = 'RENTAL' THEN 1 ELSE 0 END), 0) AS DBTotalRentals,
    FORMAT(IFNULL(SUM(DBIncomeAmount), 0), 2) AS DBTotalIncome
FROM (
    SELECT 
        'BALANCE' AS DBSource,
        CASE 
            WHEN u.DBRole = 'ADMIN' THEN 0 
            ELSE IFNULL(b.DBAmount, 0) 
        END AS DBIncomeAmount
    FROM balances b
    LEFT JOIN users u ON b.DBUserId = u.DBId
    WHERE 1 = 1
      AND b.DBUserId NOT IN ('ADMIN')
      AND b.DBIsDeleted = '{DBIsDeleted}'
      AND b.DBIsCollected = '{DBIsCollected}'
      AND b.DBUserId = '{DBUserId}'
      AND b.DBDateCreated BETWEEN '{DBDateStart}' AND '{DBDateEnd}'
      AND (u.DBEmail LIKE '%{DBSearch}%' OR u.DBName LIKE '%{DBSearch}%' OR b.DBDescription LIKE '%{DBSearch}%')

    UNION ALL

    SELECT 
        'RENTAL' AS DBSource,
        CASE 
            WHEN r.DBUserId IS NULL OR r.DBUserId = '' 
            THEN IFNULL(r.DBAmount, 0) 
            ELSE 0 
        END AS DBIncomeAmount
    FROM rentals r
    LEFT JOIN computers c ON r.DBComputerId = c.DBId
    LEFT JOIN users u ON r.DBUserId = u.DBId
    WHERE 1 = 1
      AND r.DBIsDeleted = '{DBIsDeleted}'
      AND r.DBIsCollected = '{DBIsCollected}'
      AND r.DBUserId = '{DBUserId}'
      AND r.DBDateCreated BETWEEN '{DBDateStart}' AND '{DBDateEnd}'
      AND (c.DBComputerName LIKE '%{DBSearch}%' OR u.DBEmail LIKE '%{DBSearch}%' OR u.DBName LIKE '%{DBSearch}%')
) AS combined_counts
WHERE 1 = 1
  AND DBSource = '{DBSource}'