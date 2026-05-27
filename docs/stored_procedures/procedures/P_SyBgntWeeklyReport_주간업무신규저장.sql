 

CREATE PROC [dbo].[P_SyBgntWeeklyReport_주간업무신규저장]
/*========================================================*/
-- 작성일  : 2010-11-16
-- 작성자  : HA 
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 주간업무보고 신규저장
-- 변경
/*
DECLARE @OUT_SEQ BIGINT  
EXEC P_SyBgntWeeklyReport_주간업무신규저장 '20161010','20161014','TEST','DDDDD','20161017','20161021','EEEE','GGG', '','','ADMIN',@OUT_SEQ  OUTPUT
SELECT @OUT_SEQ
SELECT TOP 10 * FROM SY_BGNTWEEKLYREPORT ORDER BY DT_REGIST DESC

*/
/*========================================================*/ 
@DT_S_THISWEEK			AS NVARCHAR(10)=''
,@DT_E_THISWEEK			AS NVARCHAR(10)=''
,@CON_THISWEEK			AS NVARCHAR(MAX)=''
,@DT_S_NEXTWEEK			AS NVARCHAR(10)=''
,@DT_E_NEXTWEEK			AS NVARCHAR(10)=''
,@CON_NEXTWEEK			AS NVARCHAR(MAX)=''
,@CON_ISSUE				AS NVARCHAR(MAX)=''
,@CON_HELP				AS NVARCHAR(MAX)=''
,@DEPT_HELP				AS NVARCHAR(100)=''
,@DT_HELP				AS NVARCHAR(10)=''
,@NO_REGIST				AS NVARCHAR(10)=''
,@OUT_SEQ               AS BIGINT OUTPUT
AS

DECLARE @MSG	AS  NVARCHAR(200);

BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on
 
		INSERT INTO SY_BGNTWEEKLYREPORT (	DT_S_THISWEEK	
										,	DT_E_THISWEEK	
										,	CON_THISWEEK	
										,	DT_S_NEXTWEEK	
										,	DT_E_NEXTWEEK	
										,	CON_NEXTWEEK	
										,	CON_ISSUE		
										,	CON_HELP		
										,	DEPT_HELP		
										,	DT_HELP	
										,	NO_REGIST
										,	DT_REGIST
										,	NO_MODIFY
										,	DT_MODIFY
										)
							VALUES		(	REPLACE(REPLACE(@DT_S_THISWEEK, '-', ''), '.', '')	
										,	REPLACE(REPLACE(@DT_E_THISWEEK, '-', ''), '.', '')	
										,	@CON_THISWEEK	
										,	REPLACE(REPLACE(@DT_S_NEXTWEEK, '-', ''), '.', '')	
										,	REPLACE(REPLACE(@DT_E_NEXTWEEK, '-', ''), '.', '')	
										,	@CON_NEXTWEEK	
										,	@CON_ISSUE		
										,	@CON_HELP		
										,	@DEPT_HELP		
										,	REPLACE(REPLACE(@DT_HELP, '-', ''), '.', '')
										,	@NO_REGIST
										,	GETDATE()
										,	@NO_REGIST
										,	GETDATE()
										)						
		 
		 SET @OUT_SEQ  =  SCOPE_IDENTITY();

		RETURN @OUT_SEQ

END

