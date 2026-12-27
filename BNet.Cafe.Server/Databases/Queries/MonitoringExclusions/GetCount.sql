SELECT 
    COUNT(`DBId`) AS `DBTotal`
FROM `monitoring_exclusions`
WHERE 1
  AND `DBIsDeleted` = {DBIsDeleted};