Use JustTaxi

select  Min(acceleration_x) as Min_Acceleration_X,Max(acceleration_x) as Max_Acceleration_X,AVG(acceleration_x) as AVG_Acceleration_X,
((SELECT MAX(acceleration_x) FROM
   (SELECT TOP 50 PERCENT acceleration_x FROM Feature ORDER BY acceleration_x) AS BottomHalf)
 +
 (SELECT MIN(acceleration_x) FROM
   (SELECT TOP 50 PERCENT acceleration_x FROM Feature ORDER BY acceleration_x DESC) AS TopHalf)
) / 2 AS Median,Min(acceleration_y) as Min_Acceleration_Y,Max(acceleration_y) as Max_Acceleration_Y,AVG(acceleration_y) as AVG_Acceleration_Y,
((SELECT MAX(acceleration_y) FROM
   (SELECT TOP 50 PERCENT acceleration_y FROM Feature ORDER BY acceleration_y) AS BottomHalf)
 +
 (SELECT MIN(acceleration_y) FROM
   (SELECT TOP 50 PERCENT acceleration_y FROM Feature ORDER BY acceleration_y DESC) AS TopHalf)
) / 2 AS Median,Min(acceleration_z) as Min_Acceleration_Z,Max(acceleration_z) as Max_Acceleration_Z,AVG(acceleration_z) as AVG_Acceleration_Z,
((SELECT MAX(acceleration_z) FROM
   (SELECT TOP 50 PERCENT acceleration_z FROM Feature ORDER BY acceleration_z) AS BottomHalf)
 +
 (SELECT MIN(acceleration_z) FROM
   (SELECT TOP 50 PERCENT acceleration_z FROM Feature ORDER BY acceleration_z DESC) AS TopHalf)
) / 2 AS Median,Min(gyro_x) as Min_Gyro_X,Max(gyro_x) as Max_Gyro_X,AVG(gyro_x) as AVG_Gyro_X,
((SELECT MAX(gyro_x) FROM
   (SELECT TOP 50 PERCENT gyro_x FROM Feature ORDER BY gyro_x) AS BottomHalf)
 +
 (SELECT MIN(gyro_x) FROM
   (SELECT TOP 50 PERCENT gyro_x FROM Feature ORDER BY gyro_x DESC) AS TopHalf)
) / 2 AS Median,Min(gyro_y) as Min_Gyro_Y,Max(gyro_y) as Max_Gyro_Y,AVG(gyro_y) as AVG_Gyro_Y,
((SELECT MAX(gyro_y) FROM
   (SELECT TOP 50 PERCENT gyro_y FROM Feature ORDER BY gyro_y) AS BottomHalf)
 +
 (SELECT MIN(gyro_y) FROM
   (SELECT TOP 50 PERCENT gyro_y FROM Feature ORDER BY gyro_y DESC) AS TopHalf)
) / 2 AS Median,Min(gyro_z) as Min_Gyro_Z,Max(gyro_z) as Max_Gyro_Z,AVG(gyro_z) as AVG_Gyro_Z,
((SELECT MAX(gyro_z) FROM
   (SELECT TOP 50 PERCENT gyro_z FROM Feature ORDER BY gyro_z) AS BottomHalf)
 +
 (SELECT MIN(gyro_z) FROM
   (SELECT TOP 50 PERCENT gyro_z FROM Feature ORDER BY gyro_z DESC) AS TopHalf)
) / 2 AS Median

from Feature