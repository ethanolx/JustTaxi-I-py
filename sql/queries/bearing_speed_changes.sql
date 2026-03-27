USE JustTaxi;
GO


SELECT
	IIF([label] = 0, 'Safe', 'Dangerous') AS 'Danger Level',
	MIN(BearingChangePerSecond) AS 'Min Bearing Change /s',
	MAX(CASE WHEN BearingChangeQuartile = 1 THEN BearingChangePerSecond END) 'Q1 Bearing Change /s',
	MAX(CASE WHEN BearingChangeQuartile = 2 THEN BearingChangePerSecond END) 'Q2 Bearing Change /s',
	MAX(CASE WHEN BearingChangeQuartile = 3 THEN BearingChangePerSecond END) 'Q3 Bearing Change /s',
	MAX(BearingChangePerSecond) AS 'Max Bearing Change /s',

	MIN(SpeedChangePerSecond) AS 'Min Speed Change /s',
	MAX(CASE WHEN SpeedChangeQuartile = 1 THEN SpeedChangePerSecond END) 'Q1 Speed Change /s',
	MAX(CASE WHEN SpeedChangeQuartile = 2 THEN SpeedChangePerSecond END) 'Q2 Speed Change /s',
	MAX(CASE WHEN SpeedChangeQuartile = 3 THEN SpeedChangePerSecond END) 'Q3 Speed Change /s',
	MAX(SpeedChangePerSecond) AS 'Max Speed Change /s'
FROM
	(SELECT
		ROUND(BearingChangePerSecond, 4) BearingChangePerSecond,
		ROUND(SpeedChangePerSecond, 4) SpeedChangePerSecond,
		[label],
		NTILE(4) OVER (PARTITION BY [label] ORDER BY BearingChangePerSecond) AS BearingChangeQuartile,
		NTILE(4) OVER (PARTITION BY [label] ORDER BY SpeedChangePerSecond) AS SpeedChangeQuartile
	FROM
		(SELECT
			MAX(BearingChangePerSecond) AS BearingChangePerSecond,
			MAX(SpeedChangePerSecond) AS SpeedChangePerSecond,
			[label]
		FROM
			(SELECT
				ChangeBearing / ChangeSeconds AS BearingChangePerSecond,
				ChangeSpeed / ChangeSeconds AS SpeedChangePerSecond,
				[label],
				bookingID
			FROM
				(SELECT
					bookingID,
					ChangeSeconds,
					IIF(ChangeBearing > 180, 360 - ChangeBearing, ChangeBearing) ChangeBearing,
					ChangeSpeed,
					[label]
				FROM
					(SELECT
						f.bookingID AS bookingID,
						[second] - LAG([second], 1, [second]) OVER (PARTITION BY f.bookingID ORDER BY f.bookingID, [second]) AS ChangeSeconds,
						ABS(Bearing - LAG(Bearing, 1, Bearing) OVER (PARTITION BY f.bookingID ORDER BY f.bookingID, [second])) AS ChangeBearing,
						ABS(Speed - LAG(Speed, 1, Speed) OVER (PARTITION BY f.bookingID ORDER BY f.bookingID, [second])) AS ChangeSpeed,
						[label]
					FROM
						(SELECT
							*
						FROM
							Feature
						WHERE
							Bearing IS NOT NULL AND
							[second] IS NOT NULL AND
							Speed IS NOT NULL
						) f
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
						) l ON f.bookingID = l.bookingID
					) tmp
				WHERE
					ChangeSeconds > 0
				--	ChangeBearing > 0 AND
				--	ChangeSpeed <> 0
				) tmp
			) tmp
		GROUP BY
			[label], bookingID
		) tmp
	) tmp
GROUP BY
	[Label];
