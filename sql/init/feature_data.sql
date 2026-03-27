USE JustTaxi;
GO

CREATE TABLE Feature (
	SK INT IDENTITY(1, 1) PRIMARY KEY,
	bookingID BIGINT NOT NULL,
	Accuracy FLOAT,
	Bearing FLOAT,
	acceleration_x FLOAT,
	acceleration_y FLOAT,
	acceleration_z FLOAT,
	gyro_x FLOAT,
	gyro_y FLOAT,
	gyro_z FLOAT,
	[second] FLOAT,
	Speed FLOAT
);
GO

DROP FUNCTION IF EXISTS dbo.ImportFeatureData;
GO

CREATE FUNCTION dbo.ImportFeatureData(@filepath VARCHAR(MAX)) RETURNS VARCHAR(MAX) AS
BEGIN
	RETURN
		'BULK INSERT Feature
		FROM ''' + @filepath + '''
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = '','',
			ROWTERMINATOR = ''\n'',
			TABLOCK
		);
		';
END;
GO

DECLARE @datadir VARCHAR(MAX) = 'C:\path\to\feature\files\';
DECLARE @sql VARCHAR(MAX) = '';
SET @sql = dbo.ImportFeatureData(@datadir + '1.csv');
SET @sql = @sql + dbo.ImportFeatureData(@datadir + '2.csv');
SET @sql = @sql + dbo.ImportFeatureData(@datadir + '3.csv');
SET @sql = @sql + dbo.ImportFeatureData(@datadir + '4.csv');
SET @sql = @sql + dbo.ImportFeatureData(@datadir + '5.csv');

EXEC (@sql);
GO

USE master;
GO