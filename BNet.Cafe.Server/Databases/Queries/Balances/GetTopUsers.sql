WITH bal AS (
    SELECT 
        CAST(DBUserId AS UNSIGNED) AS DBUserId,
        COUNT(DBId) AS TopUpCount,
        SUM(DBDuration) AS TotalDuration,
        SUM(DBAmount) AS TotalAmount
    FROM balances
    WHERE DBIsDeleted = 'FALSE'
      AND DBDescription = 'TOP-UP LOAD CREDIT'
      AND DBUserId NOT IN ('ADMIN')
      AND DBUserId REGEXP '^[0-9]+$'
      AND DBAmount > 0
      AND DBDateCreated BETWEEN '{DBDateStart}' AND '{DBDateEnd}'
    GROUP BY CAST(DBUserId AS UNSIGNED)
),
ren AS (
    SELECT 
        CAST(DBUserId AS UNSIGNED) AS DBUserId,
        COUNT(DBId) AS RentalCount,
        SUM(DBDuration) AS TotalDuration,
        SUM(DBAmount) AS TotalAmount
    FROM rentals
    WHERE DBIsDeleted = 'FALSE'
      AND DBUserId NOT IN ('ADMIN')
      AND DBUserId REGEXP '^[0-9]+$'
      AND DBAmount > 0
      AND DBDateCreated BETWEEN '{DBDateStart}' AND '{DBDateEnd}'
    GROUP BY CAST(DBUserId AS UNSIGNED)
),
combined AS (
    SELECT 
        d.DBUserId,
        IFNULL(bal.TopUpCount, 0) AS TopUpCount,
        IFNULL(ren.RentalCount, 0) AS RentalCount,
        IFNULL(bal.TotalDuration, 0) + IFNULL(ren.TotalDuration, 0) AS TotalDuration,
        IFNULL(bal.TotalAmount, 0) + IFNULL(ren.TotalAmount, 0) AS TotalAmount
    FROM (
        SELECT DBUserId FROM bal
        UNION
        SELECT DBUserId FROM ren
    ) d
    LEFT JOIN bal ON bal.DBUserId = d.DBUserId
    LEFT JOIN ren ON ren.DBUserId = d.DBUserId
)
SELECT 
    c.DBUserId,
    IFNULL(u.DBName, 'Guest / Walk-in') AS DBName,
    IFNULL(u.DBEmail, '--') AS DBEmail,
    IFNULL(u.DBRole, '--') AS DBRole,
    c.TopUpCount AS DBTotalTopUps,
    c.RentalCount AS DBTotalRentals,
    c.TopUpCount + c.RentalCount AS DBTotalTransactions,
    CASE 
        WHEN u.DBRole = 'ADMIN' THEN 0 
        ELSE c.TotalDuration 
    END AS DBTotalDuration,
    CASE 
        WHEN u.DBRole = 'ADMIN' THEN '0 min'
        WHEN c.TotalDuration = 0 THEN '0 min'
        ELSE CONCAT(
            IF(c.TotalDuration < 0, '-', ''),
            CASE 
                WHEN FLOOR(ABS(c.TotalDuration) / 60) > 0 AND (ABS(c.TotalDuration) % 60) > 0 THEN 
                    CONCAT(
                        FLOOR(ABS(c.TotalDuration) / 60), IF(FLOOR(ABS(c.TotalDuration) / 60) = 1, ' hr ', ' hrs '), 
                        (ABS(c.TotalDuration) % 60), IF((ABS(c.TotalDuration) % 60) = 1, ' min', ' mins')
                    )
                WHEN FLOOR(ABS(c.TotalDuration) / 60) > 0 THEN 
                    CONCAT(FLOOR(ABS(c.TotalDuration) / 60), IF(FLOOR(ABS(c.TotalDuration) / 60) = 1, ' hr', ' hrs'))
                ELSE 
                    CONCAT((ABS(c.TotalDuration) % 60), IF((ABS(c.TotalDuration) % 60) = 1, ' min', ' mins'))
            END
        )
    END AS DBFormattedTotalDuration,
    CASE 
        WHEN u.DBRole = 'ADMIN' THEN 0 
        ELSE c.TotalAmount 
    END AS DBTotalAmountRaw,
    CASE 
        WHEN u.DBRole = 'ADMIN' THEN '0.00'
        ELSE FORMAT(c.TotalAmount, 2) 
    END AS DBTotalAmount
FROM combined c
LEFT JOIN users u ON c.DBUserId = u.DBId
WHERE ('{DBRole}' = '' OR UPPER(u.DBRole) = '{DBRole}')
  AND ('{DBSearch}' = '' OR u.DBEmail LIKE '%{DBSearch}%' OR u.DBName LIKE '%{DBSearch}%')
ORDER BY DBTotalAmountRaw DESC, DBTotalDuration DESC
{LIMIT}