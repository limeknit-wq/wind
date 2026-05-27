-- =============================================
-- Author:		김진영
-- Create date: 20190721
-- Description:	수수료 기초자료 조회
-- EXEC P_PayBasicData_수수료기초자료_저장 'P_Pay_동양생명_기초자료','SB', '',''
-- =============================================
create PROCEDURE [dbo].[P_PayBasicData_수수료기초자료_저장]
@프로시저명		VARCHAR(255) = ''
,@업적년월		VARCHAR(6) = ''	
AS
BEGIN
	SET NOCOUNT ON;
	
	
	declare @sql varchar(max) = '';

	set @sql = @프로시저명+ ''' + @업적년월 + ''';
	
	exec (@sql);
	
	--RAISERROR('지급내역이 존재하는 규정은 삭제할 수 없습니다.',16, 1, '', '', '')
	
END