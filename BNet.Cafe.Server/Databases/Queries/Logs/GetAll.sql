SELECT 
    sub.DBId,
    sub.DBSource,
    sub.DBComputerName,
    sub.DBUserId,
    sub.DBEmail,
    sub.DBName,
    sub.DBDescription,
    sub.DBDuration,
    sub.DBFormattedDuration,
    -- BEFORE COLUMN: Wallet balance for BALANCE rows; '0 min' (or session start) for RENTAL rows
    CONCAT(
        IF(sub.DBBeforeMinutes < 0, '-', ''),
        CASE 
            WHEN FLOOR(ABS(sub.DBBeforeMinutes) / 60) > 0 AND (ABS(sub.DBBeforeMinutes) % 60) > 0 THEN 
                CONCAT(
                    FLOOR(ABS(sub.DBBeforeMinutes) / 60), IF(FLOOR(ABS(sub.DBBeforeMinutes) / 60) = 1, ' hr ', ' hrs '), 
                    (ABS(sub.DBBeforeMinutes) % 60), IF((ABS(sub.DBBeforeMinutes) % 60) = 1, ' min', ' mins')
                )
            WHEN FLOOR(ABS(sub.DBBeforeMinutes) / 60) > 0 THEN 
                CONCAT(FLOOR(ABS(sub.DBBeforeMinutes) / 60), IF(FLOOR(ABS(sub.DBBeforeMinutes) / 60) = 1, ' hr', ' hrs'))
            ELSE 
                CONCAT((ABS(sub.DBBeforeMinutes) % 60), IF((ABS(sub.DBBeforeMinutes) % 60) = 1, ' min', ' mins'))
        END
    ) AS DBFormattedBefore,
    -- AFTER COLUMN: Wallet balance for BALANCE rows; (Duration + Free Time) for RENTAL rows
    CONCAT(
        IF(sub.DBAfterMinutes < 0, '-', ''),
        CASE 
            WHEN FLOOR(ABS(sub.DBAfterMinutes) / 60) > 0 AND (ABS(sub.DBAfterMinutes) % 60) > 0 THEN 
                CONCAT(
                    FLOOR(ABS(sub.DBAfterMinutes) / 60), IF(FLOOR(ABS(sub.DBAfterMinutes) / 60) = 1, ' hr ', ' hrs '), 
                    (ABS(sub.DBAfterMinutes) % 60), IF((ABS(sub.DBAfterMinutes) % 60) = 1, ' min', ' mins')
                )
            WHEN FLOOR(ABS(sub.DBAfterMinutes) / 60) > 0 THEN 
                CONCAT(FLOOR(ABS(sub.DBAfterMinutes) / 60), IF(FLOOR(ABS(sub.DBAfterMinutes) / 60) = 1, ' hr', ' hrs'))
            ELSE 
                CONCAT((ABS(sub.DBAfterMinutes) % 60), IF((ABS(sub.DBAfterMinutes) % 60) = 1, ' min', ' mins'))
        END
    ) AS DBFormattedAfter,
    sub.DBFormattedFreeTime,
    sub.DBAmount,
    sub.DBCreatedById,
    sub.DBCreatedByName,
    sub.DBDateCreated,
    sub.DBTimeCreated,
    sub.DBIsDeleted
FROM (
    SELECT 
        calc.*,
        CASE 
            WHEN calc.DBSource = 'BALANCE' THEN calc.DBWalletBefore
            ELSE 0
        END AS DBBeforeMinutes,
        CASE 
            WHEN calc.DBSource = 'BALANCE' THEN calc.DBWalletAfterRow
            ELSE (calc.DBDuration + calc.DBFreeTimeMinutes)
        END AS DBAfterMinutes
    FROM (
        SELECT 
            base.*,
            (
                IFNULL(SUM(base.DBWalletDelta) OVER (
                    PARTITION BY base.DBUserId 
                    ORDER BY base.DBDateCreated ASC, base.DBTimeCreated ASC, base.DBSortOrder ASC, base.DBId ASC
                    ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                ), 0) - base.DBWalletDelta
            ) AS DBWalletBefore,
            IFNULL(SUM(base.DBWalletDelta) OVER (
                PARTITION BY base.DBUserId 
                ORDER BY base.DBDateCreated ASC, base.DBTimeCreated ASC, base.DBSortOrder ASC, base.DBId ASC
                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
            ), 0) AS DBWalletAfterRow
        FROM (
            -- BALANCE / TOP-UP LOGS
            SELECT 
                b.DBId,
                1 AS DBSortOrder,
                'BALANCE' AS DBSource,
                '--' AS DBComputerName,
                b.DBUserId,
                IFNULL(u.DBEmail, '--') AS DBEmail,
                IFNULL(u.DBName, 'Guest / Walk-in') AS DBName,
                IFNULL(b.DBDescription, 'TopUp') AS DBDescription,
                CASE 
                    WHEN u.DBRole = 'ADMIN' THEN 0 
                    ELSE IFNULL(b.DBDuration, 0) 
                END AS DBDuration,
                0 AS DBFreeTimeMinutes,
                CASE 
                    WHEN u.DBRole = 'ADMIN' THEN 0 
                    ELSE IFNULL(b.DBDuration, 0) 
                END AS DBWalletDelta,
                CASE 
                    WHEN u.DBRole = 'ADMIN' THEN '0 min'
                    WHEN b.DBDuration IS NULL OR b.DBDuration = 0 THEN '0 min'
                    ELSE CONCAT(
                        IF(b.DBDuration < 0, '-', ''),
                        CASE 
                            WHEN FLOOR(ABS(b.DBDuration) / 60) > 0 AND (ABS(b.DBDuration) % 60) > 0 THEN 
                                CONCAT(
                                    FLOOR(ABS(b.DBDuration) / 60), IF(FLOOR(ABS(b.DBDuration) / 60) = 1, ' hr ', ' hrs '), 
                                    (ABS(b.DBDuration) % 60), IF((ABS(b.DBDuration) % 60) = 1, ' min', ' mins')
                                )
                            WHEN FLOOR(ABS(b.DBDuration) / 60) > 0 THEN 
                                CONCAT(FLOOR(ABS(b.DBDuration) / 60), IF(FLOOR(ABS(b.DBDuration) / 60) = 1, ' hr', ' hrs'))
                            ELSE 
                                CONCAT((ABS(b.DBDuration) % 60), IF((ABS(b.DBDuration) % 60) = 1, ' min', ' mins'))
                        END
                    )
                END AS DBFormattedDuration,
                '0 min' AS DBFormattedFreeTime,
                CASE 
                    WHEN u.DBRole = 'ADMIN' THEN '0.00'
                    ELSE FORMAT(b.DBAmount, 2) 
                END AS DBAmount,
                b.DBCreatedById,
                IFNULL(uc.DBName, 'System / Unknown') AS DBCreatedByName,
                b.DBDateCreated,
                b.DBTimeCreated,
                b.DBIsDeleted
            FROM balances b
            LEFT JOIN users u ON b.DBUserId = u.DBId
            LEFT JOIN users uc ON b.DBCreatedById = uc.DBId
            WHERE 1 = 1
              AND b.DBUserId NOT IN ('ADMIN')
              AND b.DBIsDeleted = '{DBIsDeleted}'
              AND b.DBIsCollected = '{DBIsCollected}'
              AND b.DBUserId = '{DBUserId}'

            UNION ALL

            -- RENTAL LOGS
            SELECT 
                r.DBId,
                2 AS DBSortOrder,
                'RENTAL' AS DBSource,
                IFNULL(c.DBComputerName, '--') AS DBComputerName,
                r.DBUserId,
                CASE
                    WHEN u.DBEmail IS NOT NULL AND u.DBEmail <> '' THEN u.DBEmail
                    WHEN r.DBUserId IS NOT NULL AND r.DBUserId <> '' AND r.DBUserId REGEXP '[^0-9]' AND r.DBUserId LIKE '%@%' THEN r.DBUserId
                    ELSE '--'
                END AS DBEmail,
                CASE
                    WHEN u.DBName IS NOT NULL AND u.DBName <> '' THEN u.DBName
                    WHEN r.DBUserId IS NOT NULL AND r.DBUserId <> '' AND r.DBUserId REGEXP '[^0-9]' THEN r.DBUserId
                    ELSE 'Guest / Walk-in'
                END AS DBName,
                CASE
                    WHEN IFNULL(r.DBAmount, 0) > 0 OR (r.DBFreeTime IS NOT NULL AND r.DBFreeTime <> '' AND CAST(r.DBFreeTime AS DECIMAL(10,2)) > 0)
                        THEN CONCAT('EXTEND - ', IFNULL(c.DBComputerName, 'PC'))
                    ELSE CONCAT('RENTAL - ', IFNULL(c.DBComputerName, 'PC'))
                END AS DBDescription,
                IFNULL(r.DBDuration, 0) AS DBDuration,
                CASE 
                    WHEN r.DBFreeTime IS NULL OR r.DBFreeTime = '' THEN 0 
                    ELSE CAST(r.DBFreeTime AS SIGNED) 
                END AS DBFreeTimeMinutes,
                0 AS DBWalletDelta,
                CASE 
                    WHEN r.DBDuration IS NULL OR r.DBDuration = 0 THEN '0 min'
                    WHEN FLOOR(r.DBDuration / 60) > 0 AND (r.DBDuration % 60) > 0 THEN 
                        CONCAT(FLOOR(r.DBDuration / 60), IF(FLOOR(r.DBDuration / 60) = 1, ' hr ', ' hrs '), (r.DBDuration % 60), IF((r.DBDuration % 60) = 1, ' min', ' mins'))
                    WHEN FLOOR(r.DBDuration / 60) > 0 THEN 
                        CONCAT(FLOOR(r.DBDuration / 60), IF(FLOOR(r.DBDuration / 60) = 1, ' hr', ' hrs'))
                    ELSE 
                        CONCAT((r.DBDuration % 60), IF((r.DBDuration % 60) = 1, ' min', ' mins'))
                END AS DBFormattedDuration,
                CASE 
                    WHEN r.DBFreeTime IS NULL OR r.DBFreeTime = '' OR r.DBFreeTime = 0 THEN '0 min'
                    WHEN FLOOR(r.DBFreeTime / 60) > 0 AND (r.DBFreeTime % 60) > 0 THEN 
                        CONCAT(FLOOR(r.DBFreeTime / 60), IF(FLOOR(r.DBFreeTime / 60) = 1, ' hr ', ' hrs '), (r.DBFreeTime % 60), IF((r.DBFreeTime % 60) = 1, ' min', ' mins'))
                    WHEN FLOOR(r.DBFreeTime / 60) > 0 THEN 
                        CONCAT(FLOOR(r.DBFreeTime / 60), IF(FLOOR(r.DBFreeTime / 60) = 1, ' hr', ' hrs'))
                    ELSE 
                        CONCAT((r.DBFreeTime % 60), IF((r.DBFreeTime % 60) = 1, ' min', ' mins'))
                END AS DBFormattedFreeTime,
                FORMAT(r.DBAmount, 2) AS DBAmount,
                r.DBCreatedById,
                IFNULL(uc.DBName, 'System / Unknown') AS DBCreatedByName,
                r.DBDateCreated,
                r.DBTimeCreated,
                r.DBIsDeleted
            FROM rentals r
            LEFT JOIN computers c ON r.DBComputerId = c.DBId
            LEFT JOIN users u ON r.DBUserId = u.DBId
            LEFT JOIN users uc ON r.DBCreatedById = uc.DBId
            WHERE 1 = 1
              AND r.DBIsDeleted = '{DBIsDeleted}'
              AND r.DBIsCollected = '{DBIsCollected}'
              AND r.DBUserId = '{DBUserId}'
        ) AS base
    ) AS calc
) AS sub
WHERE 1 = 1
  AND sub.DBDateCreated BETWEEN '{DBDateStart}' AND '{DBDateEnd}'
  AND (sub.DBComputerName LIKE '%{DBSearch}%' OR sub.DBEmail LIKE '%{DBSearch}%' OR sub.DBName LIKE '%{DBSearch}%' OR sub.DBDescription LIKE '%{DBSearch}%')
  AND sub.DBSource = '{DBSource}'
ORDER BY sub.DBDateCreated DESC, sub.DBTimeCreated DESC, sub.DBSortOrder DESC, sub.DBId DESC
{LIMIT}