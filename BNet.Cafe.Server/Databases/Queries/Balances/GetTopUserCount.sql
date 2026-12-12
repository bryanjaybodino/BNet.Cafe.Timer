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
),
filtered AS (
    SELECT 
        c.DBUserId,
        c.TopUpCount,
        c.RentalCount,
        CASE WHEN u.DBRole = 'ADMIN' THEN 0 ELSE c.TotalDuration END AS TotalDuration,
        CASE WHEN u.DBRole = 'ADMIN' THEN 0 ELSE c.TotalAmount END AS TotalAmount
    FROM combined c
    LEFT JOIN users u ON c.DBUserId = u.DBId
    WHERE ('{DBRole}' = '' OR UPPER(u.DBRole) = '{DBRole}')
      AND ('{DBSearch}' = '' OR u.DBEmail LIKE '%{DBSearch}%' OR u.DBName LIKE '%{DBSearch}%')
),
totals AS (
    SELECT 
        COUNT(DISTINCT DBUserId) AS TotalUsers,
        IFNULL(SUM(TopUpCount + RentalCount), 0) AS TotalTransactions,
        IFNULL(SUM(TotalAmount), 0) AS TotalAmount,
        IFNULL(SUM(TotalDuration), 0) AS TotalDuration
    FROM filtered
)
SELECT 
    t.TotalTransactions AS DBTotalTransactions,
    t.TotalUsers AS DBTotalUsers,
    FORMAT(t.TotalAmount, 2) AS DBTotalIncome,
    CASE 
        WHEN t.TotalDuration = 0 THEN '0 min'
        ELSE CONCAT(
            IF(t.TotalDuration < 0, '-', ''),
            CASE 
                WHEN FLOOR(ABS(t.TotalDuration) / 60) > 0 AND (ABS(t.TotalDuration) % 60) > 0 THEN 
                    CONCAT(
                        FLOOR(ABS(t.TotalDuration) / 60), IF(FLOOR(ABS(t.TotalDuration) / 60) = 1, ' hr ', ' hrs '), 
                        (ABS(t.TotalDuration) % 60), IF((ABS(t.TotalDuration) % 60) = 1, ' min', ' mins')
                    )
                WHEN FLOOR(ABS(t.TotalDuration) / 60) > 0 THEN 
                    CONCAT(FLOOR(ABS(t.TotalDuration) / 60), IF(FLOOR(ABS(t.TotalDuration) / 60) = 1, ' hr', ' hrs'))
                ELSE 
                    CONCAT((ABS(t.TotalDuration) % 60), IF((ABS(t.TotalDuration) % 60) = 1, ' min', ' mins'))
            END
        )
    END AS DBTotalFormattedDuration
FROM totals t