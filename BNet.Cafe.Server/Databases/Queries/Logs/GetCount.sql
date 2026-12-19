SELECT
    COUNT(l.DBId) AS DBTotalLogs,
    IFNULL(SUM(CASE WHEN UPPER(l.DBCategory) = 'BALANCE' THEN 1 ELSE 0 END), 0) AS DBTotalBalances,
    IFNULL(SUM(CASE WHEN UPPER(l.DBCategory) = 'RENTAL' THEN 1 ELSE 0 END), 0) AS DBTotalRentals
FROM logs l
LEFT JOIN computers c ON l.DBComputerId = c.DBId
LEFT JOIN users u ON l.DBUserId = u.DBId
WHERE 1 = 1
  AND l.DBIsDeleted = '{DBIsDeleted}'
  AND l.DBIsCollected = '{DBIsCollected}'
  AND l.DBDateCreated BETWEEN '{DBDateStart}' AND '{DBDateEnd}'
  AND (l.DBComputerId LIKE '%{DBSearch}%' OR c.DBComputerName LIKE '%{DBSearch}%' OR l.DBAction LIKE '%{DBSearch}%' OR l.DBUserId LIKE '%{DBSearch}%' OR u.DBEmail LIKE '%{DBSearch}%' OR u.DBName LIKE '%{DBSearch}%' OR l.DBSummary LIKE '%{DBSearch}%' OR l.DBCreatedById LIKE '%{DBSearch}%')
  AND l.DBCategory = '{DBSource}'
  AND l.DBUserId = '{DBUserId}'