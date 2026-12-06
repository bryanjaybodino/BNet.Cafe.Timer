-- Update DBStatus = FALSE if the record already exists
UPDATE webpush
SET DBIsDeleted = 'FALSE',
    DBP256dh = '{DBP256dh}',
    DBAuth = '{DBAuth}'
WHERE DBEndpoint = '{DBEndpoint}';


-- Check if AssetType exists
SELECT 
    (
        SELECT COUNT(*) 
        FROM webpush 
        WHERE DBEndpoint = '{DBEndpoint}' 
    ) AS EndpointExists;

-- Insert new record if no conflict exists
INSERT INTO webpush (
    DBUserId,
    DBEndpoint,
    DBP256dh,
    DBAuth,
    DBDateCreated,
    DBTimeCreated,
    DBIsDeleted
)
SELECT 
    '{DBUserId}',
    '{DBEndpoint}',
    '{DBP256dh}',
    '{DBAuth}',
    '{DBDateCreated}',
    '{DBTimeCreated}',
    '{DBIsDeleted}'
FROM DUAL
WHERE NOT EXISTS (
    SELECT 1
    FROM webpush
    WHERE DBEndpoint = '{DBEndpoint}' 
);