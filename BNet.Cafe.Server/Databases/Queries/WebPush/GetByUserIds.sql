SELECT * FROM webpush 
WHERE 1
AND DBUserId IN ('{DBUserId}')
AND DBIsDeleted = '{DBIsDeleted}'
ORDER BY DBId DESC 