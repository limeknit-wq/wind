 CREATE PROCEDURE [dbo].[sp_DropTempTables]
 AS
 DECLARE @Cursor AS CURSOR
 DECLARE @Name AS VARCHAR(100)
 DECLARE @TableName AS SYSNAME
 DECLARE @Owner AS VARCHAR(100)
 DECLARE @SQL AS NVARCHAR(200)
 SET @Cursor = CURSOR SCROLL FOR
 SELECT tempdb.dbo.sysobjects.name, tempdb.dbo.sysobjects.*
 FROM TempTableToKeep
 RIGHT OUTER JOIN tempdb.dbo.sysobjects ON TempTableToKeep.TempTable = tempdb.dbo.sysobjects.name
 WHERE ((tempdb.dbo.sysobjects.crdate < DATEADD(hh, -12, GETDATE())) AND (tempdb.dbo.sysobjects.type = 'U') AND (TempTableToKeep.DateToDelete < GETDATE())) OR
 ((tempdb.dbo.sysobjects.crdate < DATEADD(hh, -12, GETDATE())) AND (tempdb.dbo.sysobjects.type = 'U') AND (TempTableToKeep.DateToDelete IS NULL))
 OPEN @Cursor
 FETCH FIRST FROM @Cursor
 INTO @Name, @Owner
 WHILE (@@FETCH_STATUS = 0)
 BEGIN
 If (@@FETCH_STATUS = 0)
 BEGIN
 IF EXISTS(SELECT name FROM tempdb..sysobjects WHERE name = @Name AND type = 'U')
BEGIN
 SET @SQL = 'DROP TABLE tempdb..' + @Name

PRINT @SQL

 EXECUTE sp_executesql @SQL
 END
 FETCH NEXT FROM @Cursor
 INTO @Name
 END
 END
 CLOSE @Cursor
 DEALLOCATE @Cursor

