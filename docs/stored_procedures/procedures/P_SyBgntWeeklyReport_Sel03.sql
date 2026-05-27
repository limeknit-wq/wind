
create PROC [dbo].[P_SyBgntWeeklyReport_Sel03]
/*========================================================*/
-- 작성일  : 2010-11-16
-- 작성자  : HA 
-- 최종수정일   : 
-- 최종수정자   : 
-- 설명			: 주간업무보고 조회(업무요청조회)
-- 변경
/*========================================================*/ 
@S_DATE     			AS   	NVARCHAR(10)
,@E_DATE    			AS   	NVARCHAR(10)
AS


BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on

	SET	@S_DATE	=	REPLACE(REPLACE(@S_DATE, '-', ''), '/', '');
	SET	@E_DATE	=	REPLACE(REPLACE(@E_DATE, '-', ''), '/', '');
		
	SELECT		CD_STATUS
	,			'- ' + TITLE_REQUEST	AS CON
	FROM		SY_BGNTREQUESTLIST
	WHERE		DT_DEV	BETWEEN @S_DATE AND @E_DATE
	AND			PARENT_SEQNO = 0
	ORDER BY	DT_REQUEST
END
