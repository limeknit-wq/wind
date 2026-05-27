-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.23
-- Description:	FP코드 등록 신청 내역
-- EXEC P_FPCodeRegistRequestPgm_FP코드등록신청_조회 '0000000001', '' ,'20151202','20151202'

-- 후에 주민번호 넣어주기
-- =============================================
CREATE PROCEDURE [dbo].[P_FPCodeRegistRequestPgm_FP코드등록신청_조회]
@점포코드		AS NVARCHAR(10)
,@보험사코드	AS NVARCHAR(10)
,@시작일자		AS NVARCHAR(8)
,@종료일자		AS NVARCHAR(8)
,@사원코드		AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

    
	SELECT	A.신청일자
			, A.대상FP사원코드
			, A.보험사코드
			, A.코드부여예정일
			, A.FP코드
			, A.FP코드부여일
			, A.미부여사유
			, A.대상FP지점코드
			, C.점포명
			, A.대상FP사원명
			, B.주민번호
			
	
	FROM	사원_FP코드등록신청						A	
			LEFT OUTER JOIN 사원마스터				B	ON	A.대상FP사원코드 = B.사원코드 
			INNER JOIN	F_ORG_TopDown(@점포코드)	C	ON	A.대상FP지점코드 = C.점포코드
	
	WHERE	보험사코드 LIKE @보험사코드 +'%'
	AND		신청일자 BETWEEN @시작일자 AND @종료일자
	AND		A.대상FP사원코드 LIKE @사원코드 +'%'

	ORDER BY A.신청일자 DESC, A.코드부여예정일 DESC

END

