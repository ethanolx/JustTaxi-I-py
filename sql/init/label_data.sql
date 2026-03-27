USE JustTaxi;
GO

CREATE TABLE tmp_label (
	bookingID BIGINT,
	[label] TINYINT
);
GO

CREATE TABLE [Label] (
	SK INT IDENTITY(1, 1) PRIMARY KEY,
	bookingID BIGINT,
	[label] TINYINT
);
GO

BULK INSERT tmp_label
FROM 'C:\path\to\label\file.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ',',
	ROWTERMINATOR = '0x0a',
	TABLOCK
);

INSERT INTO
	[Label]
SELECT
	bookingID, [label]
FROM
	tmp_label;
GO

DROP TABLE tmp_label;

USE master;
GO