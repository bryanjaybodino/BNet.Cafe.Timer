SELECT * FROM monitoring_exclusions 
WHERE 1 
AND DBIsDeleted = '{DBIsDeleted}' 
AND DBContainWord LIKE '%{DBContainWord}%'
ORDER BY DBId DESC 
{LIMIT}