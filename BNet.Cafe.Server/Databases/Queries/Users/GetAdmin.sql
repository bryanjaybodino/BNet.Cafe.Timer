SELECT 
	DBId
	FROM users
WHERE DBIsDeleted = 'FALSE'
		AND DBRole = 'ADMIN'