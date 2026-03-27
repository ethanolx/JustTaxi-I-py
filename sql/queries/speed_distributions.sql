USE JustTaxi;
GO


SELECT
	IIF([label] = 0, 'Not Dangerous', 'Dangerous') as ' ',

	-- Get the min value
	ROUND(MIN(CASE WHEN Speed >= 0 THEN Speed END), 2) 'Minimum',

	-- Get the 1st quartile
	ROUND(MAX(CASE WHEN Quartile = 1 THEN Speed END), 2) 'Lower Quartile (Q1)',

	-- Get the median, which is the highest value in the 2nd quartile
	ROUND(MAX(CASE WHEN Quartile = 2 THEN Speed END), 2) 'Median (Q2)',

	-- Get the 3rd quartile,  which is the highest value in the 3rd quartile
	ROUND(MAX(CASE WHEN Quartile = 3 THEN Speed END), 2) 'Upper Quartile (Q3)',

	-- Get the max value
	ROUND(MAX(Speed), 2) 'Maximum'
FROM
	(SELECT
		ISNULL(f.Speed, 0) as Speed, [label],
		NTILE(4) OVER (PARTITION BY [label] ORDER BY f.Speed) AS Quartile
	FROM
		Feature f
			INNER JOIN
	(SELECT
		SK,
		t.bookingID AS bookingID,
		[label]
	FROM
		[Label]
				INNER JOIN
		(SELECT
			bookingID,
			COUNT(DISTINCT [Label]) distinct_count
		FROM
			[Label]
		GROUP BY
			bookingID) t ON [Label].bookingID = t.bookingID
	WHERE
		distinct_count = 1
	) l
		ON f.SK = l.SK) vals
GROUP BY
	[label]
ORDER BY
	[label];
