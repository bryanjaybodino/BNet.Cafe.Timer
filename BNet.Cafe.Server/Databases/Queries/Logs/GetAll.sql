SELECT
    l.DBId,
    l.DBCategory AS DBSource,
    l.DBAction,
    l.DBComputerId,
    IFNULL(NULLIF(c.DBComputerName, ''), IFNULL(NULLIF(l.DBComputerId, ''), '--')) AS DBComputerName,
    l.DBUserId,
    IFNULL(NULLIF(u.DBEmail, ''), '--') AS DBEmail,
    IFNULL(NULLIF(u.DBName, ''), 'Guest / Walk-in') AS DBName,
    CASE
        WHEN c.DBComputerName IS NOT NULL AND c.DBComputerName <> '' THEN
            REPLACE(IFNULL(NULLIF(l.DBSummary, ''), l.DBCategory), l.DBComputerId, c.DBComputerName)
        ELSE
            IFNULL(NULLIF(l.DBSummary, ''), l.DBCategory)
    END AS DBDescription,
    CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED) AS DBDuration,
    CONCAT(
        IF(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED) < 0, '-', ''),
        CASE
            WHEN FLOOR(ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) / 60) > 0 AND (ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) % 60) > 0 THEN
                CONCAT(
                    FLOOR(ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) / 60), IF(FLOOR(ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) / 60) = 1, ' hr ', ' hrs '),
                    (ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) % 60), IF((ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) % 60) = 1, ' min', ' mins')
                )
            WHEN FLOOR(ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) / 60) > 0 THEN
                CONCAT(FLOOR(ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) / 60), IF(FLOOR(ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) / 60) = 1, ' hr', ' hrs'))
            ELSE
                CONCAT((ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) % 60), IF((ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) % 60) = 1, ' min', ' mins'))
        END
    ) AS DBFormattedDuration,
    CONCAT(
        IF(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED) < 0, '-', '+'),
        CASE
            WHEN FLOOR(ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) / 60) > 0 AND (ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) % 60) > 0 THEN
                CONCAT(
                    FLOOR(ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) / 60), IF(FLOOR(ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) / 60) = 1, ' hr ', ' hrs '),
                    (ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) % 60), IF((ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) % 60) = 1, ' min', ' mins')
                )
            WHEN FLOOR(ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) / 60) > 0 THEN
                CONCAT(FLOOR(ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) / 60), IF(FLOOR(ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) / 60) = 1, ' hr', ' hrs'))
            ELSE
                CONCAT((ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) % 60), IF((ABS(CAST(IFNULL(l.DBMinutesChange, 0) AS SIGNED)) % 60) = 1, ' min', ' mins'))
        END,
        CASE
            WHEN CAST(IFNULL(l.DBBonusMinutes, 0) AS SIGNED) <> 0 THEN
                CONCAT(
                    ' (+',
                    CASE
                        WHEN FLOOR(ABS(CAST(IFNULL(l.DBBonusMinutes, 0) AS SIGNED)) / 60) > 0 AND (ABS(CAST(IFNULL(l.DBBonusMinutes, 0) AS SIGNED)) % 60) > 0 THEN
                            CONCAT(
                                FLOOR(ABS(CAST(IFNULL(l.DBBonusMinutes, 0) AS SIGNED)) / 60), IF(FLOOR(ABS(CAST(IFNULL(l.DBBonusMinutes, 0) AS SIGNED)) / 60) = 1, ' hr ', ' hrs '),
                                (ABS(CAST(IFNULL(l.DBBonusMinutes, 0) AS SIGNED)) % 60), IF((ABS(CAST(IFNULL(l.DBBonusMinutes, 0) AS SIGNED)) % 60) = 1, ' min', ' mins')
                            )
                        WHEN FLOOR(ABS(CAST(IFNULL(l.DBBonusMinutes, 0) AS SIGNED)) / 60) > 0 THEN
                            CONCAT(FLOOR(ABS(CAST(IFNULL(l.DBBonusMinutes, 0) AS SIGNED)) / 60), IF(FLOOR(ABS(CAST(IFNULL(l.DBBonusMinutes, 0) AS SIGNED)) / 60) = 1, ' hr', ' hrs'))
                        ELSE
                            CONCAT((ABS(CAST(IFNULL(l.DBBonusMinutes, 0) AS SIGNED)) % 60), IF((ABS(CAST(IFNULL(l.DBBonusMinutes, 0) AS SIGNED)) % 60) = 1, ' min', ' mins'))
                    END,
                    ' bonus)'
                )
            ELSE ''
        END
    ) AS DBFormattedChange,
    FORMAT(CAST(IFNULL(l.DBAmount, 0) AS DECIMAL(18,2)), 2) AS DBAmount,
    l.DBCreatedById,
    IFNULL(uc.DBName, 'System / Unknown') AS DBCreatedByName,
    l.DBIsCollected,
    l.DBDateCreated,
    l.DBTimeCreated,
    l.DBIsDeleted
FROM logs l
LEFT JOIN computers c ON l.DBComputerId = c.DBId
LEFT JOIN users u ON l.DBUserId = u.DBId
LEFT JOIN users uc ON l.DBCreatedById = uc.DBId
WHERE 1 = 1
  AND l.DBIsDeleted = '{DBIsDeleted}'
  AND l.DBIsCollected = '{DBIsCollected}'
  AND l.DBDateCreated BETWEEN '{DBDateStart}' AND '{DBDateEnd}'
  AND (l.DBComputerId LIKE '%{DBSearch}%' OR c.DBComputerName LIKE '%{DBSearch}%' OR l.DBAction LIKE '%{DBSearch}%' OR l.DBUserId LIKE '%{DBSearch}%' OR u.DBEmail LIKE '%{DBSearch}%' OR u.DBName LIKE '%{DBSearch}%' OR l.DBSummary LIKE '%{DBSearch}%' OR l.DBCreatedById LIKE '%{DBSearch}%')
  AND l.DBCategory = '{DBSource}'
  AND l.DBUserId = '{DBUserId}'
ORDER BY l.DBDateCreated DESC, l.DBTimeCreated DESC, l.DBId DESC
{LIMIT}