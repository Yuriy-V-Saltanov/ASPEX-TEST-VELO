-- Запуск процедуры
EXEC DataMart.sp_LoadStaffBonusDataMart;
GO

-- Просмотр данных
SELECT * 
FROM DataMart.StaffBonusMart
ORDER BY [Year], [Month], StaffName;
