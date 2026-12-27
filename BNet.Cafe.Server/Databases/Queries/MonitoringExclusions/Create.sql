-- Update DBIsDeleted = FALSE if the exclusion word already exists
UPDATE monitoring_exclusions
    SET DBIsDeleted = 'FALSE'
        WHERE DBContainWord = '{DBContainWord}';

-- Check if ContainWord exists
SELECT 
    (
        SELECT COUNT(*) 
        FROM monitoring_exclusions 
        WHERE DBContainWord = '{DBContainWord}'
    ) AS ContainWordExist;

-- Insert new record if no conflict exists
INSERT INTO monitoring_exclusions (
    DBContainWord,
    DBDateCreated,
    DBTimeCreated,
    DBIsDeleted
)
SELECT 
    '{DBContainWord}',
    '{DBDateCreated}',
    '{DBTimeCreated}',
    '{DBIsDeleted}'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1
    FROM monitoring_exclusions
    WHERE DBContainWord = '{DBContainWord}'
);