-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.16
-- Description:	조직읽기권한 - 지사이하레벨 모두 불러오기

-- EXEC P_BoardModify_p03_조직선택 'admin' 
-- =============================================
CREATE PROCEDURE [dbo].[P_BoardModify_p03_조직선택]
@사원코드		AS VARCHAR(10)

AS
BEGIN
	 
	SET NOCOUNT ON;
	
	declare @조직권한코드 varchar(2),
	        @직상점포코드 varchar(10)

	select @조직권한코드 = 조직권한코드, 
	       @직상점포코드 = 직상점포코드 
	 from 사원마스터v where 사원코드 = @사원코드 

	 if @조직권한코드 = '00' 
	    set @직상점포코드 = '0000000001'

	SELECT	0 LVL,'' 점포코드,':: 없음 ::' 점포명, ''조직구분코드, 0 레벨,'T' 사용여부, 0 순서3
	
	UNION ALL
	
	SELECT	LVL, 점포코드
	,		점포명 
	,		조직구분코드, 레벨, 사용여부, 순서3
	FROM	F_ORG_TopDown_현시점(@직상점포코드)
	where 조직구분코드 in ('02','05') --,'05')
	
	ORDER BY  순서3
	 

END

