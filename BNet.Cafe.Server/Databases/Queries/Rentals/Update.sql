UPDATE `rentals` 
SET 
	`DBComputerId` = '{DBComputerId}',
	`DBUserId` = '{DBUserId}',
	`DBCreatedById` = '{DBCreatedById}',
	`DBDuration` = '{DBDuration}',
	`DBFreeTime` = '{DBFreeTime}',
	`DBAmount` = '{DBAmount}',
	`DBId` = '{DBId}'
WHERE `DBId` = '{DBId}'