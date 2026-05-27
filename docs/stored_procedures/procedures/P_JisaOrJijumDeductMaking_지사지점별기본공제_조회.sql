-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.26
-- Description:	지사(지점별)기본공제 조회

-- EXEC P_JisaOrJijumDeductMaking_지사지점별기본공제_조회 '0000000001', '201608'
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaOrJijumDeductMaking_지사지점별기본공제_조회]
 
@점포코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(6)
AS
BEGIN
	 
	SET NOCOUNT ON;


	SELECT	CD.단축본부명
	,		CD.본부
	,		CD.지사
	,		CD.지사명
	,		CD.지점명
	,		BD.업적년월
	,		BD.점포코드
	,		BD.총지급액
	,		BD.생보액
	,		BD.손보액
	,		BD.자동차
	,		BD.기준수수료
	,		BD.본점공제액
	,		BD.지점공제액
	,		BD.공제계
	,		BD.비고
 
			
	 
	FROM	지사공제_기본공제내역 BD --IS_BRANCH_DEDUCT			RD
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) CD ON BD.점포코드 = CD.점포코드

	WHERE	BD.업적년월 = @업적년월
 

	ORDER BY CD.순서3
 
END

