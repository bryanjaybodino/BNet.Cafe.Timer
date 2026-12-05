UPDATE `rentals` 
SET 
	`DBComputerId` = '{DBComputerId}',
	`DBUserId` = '{DBUserId}',
	`DBCreatedById` = '{DBCreatedById}',
	`DBDuration` = '{DBDuration}',
	`DBFreeTime` = '{DBFreeTime}',
	`DBAmount` = '{DBAmount}'
WHERE `DBId` = '{DBId}'