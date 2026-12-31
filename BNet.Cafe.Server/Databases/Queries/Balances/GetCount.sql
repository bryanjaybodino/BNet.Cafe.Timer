SELECT 
    COUNT(t.DBId) AS DBTotalTransactions,
    COUNT(DISTINCT CAST(t.DBUserId AS UNSIGNED)) AS DBTotalUsers,
    CASE 
        WHEN MAX(u.DBRole) = 'ADMIN' THEN '0.00'
        ELSE FORMAT(IFNULL(SUM(CAST(t.DBAmount AS DECIMAL(10,2))), 0), 2) 
    END AS DBTotalIncome,
    CASE 
        WHEN MAX(u.DBRole) = 'ADMIN' THEN '0 min'
        WHEN IFNULL(SUM(t.DBDuration), 0) = 0 THEN '0 min'
        ELSE CONCAT(
            IF(SUM(t.DBDuration) < 0, '-', ''),
            CASE 
                WHEN FLOOR(ABS(SUM(t.DBDuration)) / 60) > 0 AND (ABS(SUM(t.DBDuration)) % 60) > 0 THEN 
                    CONCAT(
                        FLOOR(ABS(SUM(t.DBDuration)) / 60), IF(FLOOR(ABS(SUM(t.DBDuration)) / 60) = 1, ' hr ', ' hrs '), 
                        (ABS(SUM(t.DBDuration)) % 60), IF((ABS(SUM(t.DBDuration)) % 60) = 1, ' min', ' mins')
                    )
                WHEN FLOOR(ABS(SUM(t.DBDuration)) / 60) > 0 THEN 
                    CONCAT(FLOOR(ABS(SUM(t.DBDuration)) / 60), IF(FLOOR(ABS(SUM(t.DBDuration)) / 60) = 1, ' hr', ' hrs'))
                ELSE 
                    CONCAT((ABS(SUM(t.DBDuration)) % 60), IF((ABS(SUM(t.DBDuration)) % 60) = 1, ' min', ' mins'))
            END
        )
    END AS DBTotalFormattedDuration
FROM (
    SELECT DBId, DBUserId, DBAmount, DBDuration, DBDateCreated, DBIsDeleted, DBIsCollected
    FROM balances
    WHERE DBDescription = 'TOP-UP LOAD CREDIT'
      AND DBAmount > 0
      AND DBUserId NOT IN ('ADMIN')
      AND DBUserId REGEXP '^[0-9]+$'
      AND DBIsDeleted = '{DBIsDeleted}'
      AND DBIsCollected = '{DBIsCollected}'
      AND DBDateCreated BETWEEN '{DBDateStart}' AND '{DBDateEnd}'
    UNION ALL
    SELECT DBId, DBUserId, DBAmount, DBDuration, DBDateCreated, DBIsDeleted, DBIsCollected
    FROM rentals
    WHERE DBAmount > 0
      AND DBUserId NOT IN ('ADMIN')
      AND DBUserId REGEXP '^[0-9]+$'
      AND DBIsDeleted = '{DBIsDeleted}'
      AND DBIsCollected = '{DBIsCollected}'
      AND DBDateCreated BETWEEN '{DBDateStart}' AND '{DBDateEnd}'
) t
LEFT JOIN users u ON CAST(t.DBUserId AS UNSIGNED) = u.DBId
WHERE 1 = 1
  AND b.DBUserId = '{DBUserId}'