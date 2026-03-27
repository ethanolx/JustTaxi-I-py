USE JustTaxi;
GO

DROP FUNCTION IF EXISTS dbo.normalise;
GO

CREATE FUNCTION dbo.normalise(@col FLOAT, @min FLOAT, @max FLOAT) RETURNS FLOAT AS
BEGIN
	RETURN (@col - @min) / (@max - @min)
END;
GO

WITH corr_base (var1, var2, corr)
AS
	(SELECT
		SUBSTRING(vars, 1, 2) var1,
		SUBSTRING(vars, 4, 2) var2,
		corr
	FROM
		(SELECT
			SUM(ax * ay) / (SQRT(SUM(POWER(ax, 2.0))) * SQRT(SUM(POWER(ay, 2.0)))) AS 'ax,ay',
			SUM(ay * az) / (SQRT(SUM(POWER(ay, 2.0))) * SQRT(SUM(POWER(az, 2.0)))) AS 'ay,az',
			SUM(az * ax) / (SQRT(SUM(POWER(az, 2.0))) * SQRT(SUM(POWER(ax, 2.0)))) AS 'az,ax',

			SUM(gx * gy) / (SQRT(SUM(POWER(gx, 2.0))) * SQRT(SUM(POWER(gy, 2.0)))) AS 'gx,gy',
			SUM(gy * gz) / (SQRT(SUM(POWER(gy, 2.0))) * SQRT(SUM(POWER(gz, 2.0)))) AS 'gy,gz',
			SUM(gz * gx) / (SQRT(SUM(POWER(gz, 2.0))) * SQRT(SUM(POWER(gx, 2.0)))) AS 'gz,gx',

			SUM(ax * gx) / (SQRT(SUM(POWER(ax, 2.0))) * SQRT(SUM(POWER(gx, 2.0)))) AS 'ax,gx',
			SUM(ax * gy) / (SQRT(SUM(POWER(ax, 2.0))) * SQRT(SUM(POWER(gy, 2.0)))) AS 'ax,gy',
			SUM(ax * gz) / (SQRT(SUM(POWER(ax, 2.0))) * SQRT(SUM(POWER(gz, 2.0)))) AS 'ax,gz',

			SUM(ay * gx) / (SQRT(SUM(POWER(ay, 2.0))) * SQRT(SUM(POWER(gx, 2.0)))) AS 'ay,gx',
			SUM(ay * gy) / (SQRT(SUM(POWER(ay, 2.0))) * SQRT(SUM(POWER(gy, 2.0)))) AS 'ay,gy',
			SUM(ay * gz) / (SQRT(SUM(POWER(ay, 2.0))) * SQRT(SUM(POWER(gz, 2.0)))) AS 'ay,gz',

			SUM(az * gx) / (SQRT(SUM(POWER(az, 2.0))) * SQRT(SUM(POWER(gx, 2.0)))) AS 'az,gx',
			SUM(az * gy) / (SQRT(SUM(POWER(az, 2.0))) * SQRT(SUM(POWER(gy, 2.0)))) AS 'az,gy',
			SUM(az * gz) / (SQRT(SUM(POWER(az, 2.0))) * SQRT(SUM(POWER(gz, 2.0)))) AS 'az,gz'
		FROM
			(SELECT
				nax - ax_bar as ax,
				nay - ay_bar as ay,
				naz - az_bar as az,
				ngx - gx_bar as gx,
				ngy - gy_bar as gy,
				ngz - gz_bar as gz
			FROM
				(SELECT	
					normalised_accel_x AS nax,
					normalised_accel_y AS nay,
					normalised_accel_z AS naz,
					normalised_gyro_x AS ngx,
					normalised_gyro_y AS ngy,
					normalised_gyro_z AS ngz
				FROM
					(SELECT
						dbo.normalise(acceleration_x, min_ax, max_ax) AS normalised_accel_x,
						dbo.normalise(acceleration_y, min_ay, max_ay) AS normalised_accel_y,
						dbo.normalise(acceleration_z, min_az, max_az) AS normalised_accel_z,
						dbo.normalise(gyro_x, min_gx, max_gx) AS normalised_gyro_x,
						dbo.normalise(gyro_y, min_gy, max_gy) AS normalised_gyro_y,
						dbo.normalise(gyro_z, min_gz, max_gz) AS normalised_gyro_z
					FROM
						(SELECT
							acceleration_x,
							acceleration_y,
							acceleration_z,
							gyro_x,
							gyro_y,
							gyro_z
						FROM
							Feature
						WHERE
							acceleration_x IS NOT NULL AND
							acceleration_y IS NOT NULL AND
							acceleration_z IS NOT NULL AND
							gyro_x IS NOT NULL AND
							gyro_y IS NOT NULL AND
							gyro_z IS NOT NULL) non_agg,
						(SELECT
							MIN(acceleration_x) as min_ax,
							MAX(acceleration_x) AS max_ax,
							MIN(acceleration_y) AS min_ay,
							MAX(acceleration_y) AS max_ay,
							MIN(acceleration_z) AS min_az,
							MAX(acceleration_z) AS max_az,
							MIN(gyro_x) as min_gx,
							MAX(gyro_x) AS max_gx,
							MIN(gyro_y) AS min_gy,
							MAX(gyro_y) AS max_gy,
							MIN(gyro_z) AS min_gz,
							MAX(gyro_z) AS max_gz
						FROM
							Feature) agg
					) norm
				) vals,
				(SELECT
					AVG(normalised_accel_x) AS ax_bar,
					AVG(normalised_accel_y) AS ay_bar,
					AVG(normalised_accel_z) AS az_bar,
					AVG(normalised_gyro_x) AS gx_bar,
					AVG(normalised_gyro_y) AS gy_bar,
					AVG(normalised_gyro_z) AS gz_bar
				FROM
					(SELECT
						dbo.normalise(acceleration_x, min_ax, max_ax) AS normalised_accel_x,
						dbo.normalise(acceleration_y, min_ay, max_ay) AS normalised_accel_y,
						dbo.normalise(acceleration_z, min_az, max_az) AS normalised_accel_z,
						dbo.normalise(gyro_x, min_gx, max_gx) AS normalised_gyro_x,
						dbo.normalise(gyro_y, min_gy, max_gy) AS normalised_gyro_y,
						dbo.normalise(gyro_z, min_gz, max_gz) AS normalised_gyro_z
					FROM
						(SELECT
							acceleration_x,
							acceleration_y,
							acceleration_z,
							gyro_x,
							gyro_y,
							gyro_z
						FROM
							Feature
						WHERE
							acceleration_x IS NOT NULL AND
							acceleration_y IS NOT NULL AND
							acceleration_z IS NOT NULL AND
							gyro_x IS NOT NULL AND
							gyro_y IS NOT NULL AND
							gyro_z IS NOT NULL) non_agg,
						(SELECT
							MIN(acceleration_x) as min_ax,
							MAX(acceleration_x) AS max_ax,
							MIN(acceleration_y) AS min_ay,
							MAX(acceleration_y) AS max_ay,
							MIN(acceleration_z) AS min_az,
							MAX(acceleration_z) AS max_az,
							MIN(gyro_x) as min_gx,
							MAX(gyro_x) AS max_gx,
							MIN(gyro_y) AS min_gy,
							MAX(gyro_y) AS max_gy,
							MIN(gyro_z) AS min_gz,
							MAX(gyro_z) AS max_gz
						FROM
							Feature) agg
					) norm
				) means
			) diffs
		) pvt
			UNPIVOT
		(corr FOR vars IN (
				[ax,ay], [ay,az], [az,ax],
				[gx,gy], [gy,gz], [gz,gx],
				[ax,gx], [ax,gy], [ax,gz],
				[ay,gx], [ay,gy], [ay,gz],
				[az,gx], [az,gy], [az,gz]
			)
		) AS upvt
	)
SELECT
	*
FROM 
	(SELECT
		var1 AS [Variable], var2, corr
	FROM corr_base
		UNION ALL
	SELECT
		var2 AS [Variable], var1, corr
	FROM corr_base
		UNION ALL
	SELECT
		DISTINCT var1 AS [Variable], var1, 1.0
	FROM corr_base
	) tb
		PIVOT
	(MAX(corr) FOR var2 IN ([ax], [ay], [az], [gx], [gy], [gz])) corr_matrix;
