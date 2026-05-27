-- =============================================
-- Author:		김진영
-- Create date: 20190718
-- Description:	수수료 기초자료 조회
-- EXEC P_PayBasicData_수수료기초자료_조회 'Pay_동양생명_기초자료','SB', 'ISR205','201906'

-- =============================================
CREATE PROCEDURE [dbo].[P_PayBasicData_수수료기초자료_조회]
	 @테이블명		VARCHAR(255) = ''
	,@GBN			VARCHAR(2) = ''
	,@보험사코드	VARCHAR(10) = ''
	,@업적년월		VARCHAR(6) = ''
AS
BEGIN
	SET NOCOUNT ON;
	
	declare @sql varchar(max) = '' ,@보험사명 varchar(50) = '';

	IF @GBN = 'BD'
	BEGIN
		--set @sql = 'select * from '+@테이블명+' with (nolock) where 업적년월 =' + @업적년월 + ' order by 업적년월 desc';
		set @sql = 'select * from '+@테이블명+' with (nolock) order by 업적년월 desc';
		exec (@sql);
	END

	IF @GBN = 'IT'
	BEGIN
	     --손보는 성적 집계 없으므로
	     IF EXISTS(SELECT 'X' FROM sysobjects WHERE type = 'U' and name = @테이블명)
	     BEGIN
		      --set @sql = 'select * from '+@테이블명+' with (nolock) where 업적년월 =' + @업적년월 + ' order by 업적년월 desc';
		      set @sql = 'select * from '+@테이블명+' with (nolock) order by 업적년월 desc';
		      exec (@sql);
         END
		 ELSE  --없을 경우
		 BEGIN
		      SELECT '' AS 업적년월, '' AS 본부코드
		 END
	END

	IF @GBN = 'SB'
	BEGIN
		SELECT @보험사명 = (SELECT NM_CODE from SY_HRCODE where CL_CODE = 'IS01' and CD_CODE = @보험사코드)
		
		SELECT	업적년월,보험사 as 제휴사,수수료명,구분코드,기준실적 
		FROM	Pay_손해보험_기준율 with (nolock)
		WHERE	업적년월 = @업적년월
		AND		보험사 = @보험사명
	END
END
