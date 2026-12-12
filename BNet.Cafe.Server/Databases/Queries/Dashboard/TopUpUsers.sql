WITH bal AS (
    SELECT 
        CAST(DBUserId AS UNSIGNED) AS DBUserId,
        COUNT(DBId) AS TopUpCount,
        SUM(CAST(DBAmount AS DECIMAL(10,2))) AS TotalTopUp,
        SUM(DBDuration) AS TotalMinutes
    FROM balances
    WHERE DBIsDeleted = '{DBIsDeleted}'
      AND DBIsCollected = '{DBIsCollected}'
      AND DBDescription = 'TOP-UP LOAD CREDIT'
      AND DBUserId NOT IN ('ADMIN')
      AND DBUserId REGEXP '^[0-9]+$'
      AND DBAmount > 0
      AND (DBDateCreated BETWEEN '{DBDateStart}' AND '{DBDateEnd}' OR '{DBDateStart}' = '')
    GROUP BY CAST(DBUserId AS UNSIGNED)
),
ren AS (
    SELECT 
        CAST(DBUserId AS UNSIGNED) AS DBUserId,
        COUNT(DBId) AS RentalCount,
        SUM(DBDuration) AS TotalMinutes,
        SUM(CAST(DBAmount AS DECIMAL(10,2))) AS TotalRental
    FROM rentals
    WHERE DBIsDeleted = '{DBIsDeleted}'
      AND DBIsCollected = '{DBIsCollected}'
      AND DBUserId NOT IN ('ADMIN')
      AND DBUserId REGEXP '^[0-9]+$'
      AND DBAmount > 0
      AND (DBDateCreated BETWEEN '{DBDateStart}' AND '{DBDateEnd}' OR '{DBDateStart}' = '')
    GROUP BY CAST(DBUserId AS UNSIGNED)
)
SELECT 
    d.DBUserId,
    IFNULL(u.DBName, CONCAT('User #', d.DBUserId)) AS MemberName,
    IFNULL(bal.TopUpCount, 0) AS TopUpCount,
    IFNULL(ren.RentalCount, 0) AS RentalCount,
    IFNULL(bal.TopUpCount, 0) + IFNULL(ren.RentalCount, 0) AS TransactionCount,
    IFNULL(bal.TotalTopUp, 0) + IFNULL(ren.TotalRental, 0) AS TotalTopUpAmount,
    IFNULL(bal.TotalMinutes, 0) + IFNULL(ren.TotalMinutes, 0) AS TotalMinutesAdded
FROM (
    SELECT DBUserId FROM bal
    UNION
    SELECT DBUserId FROM ren
) d
LEFT JOIN bal ON bal.DBUserId = d.DBUserId
LEFT JOIN ren ON ren.DBUserId = d.DBUserId
LEFT JOIN users u ON u.DBId = d.DBUserId
ORDER BY TotalTopUpAmount DESC
LIMIT 10;