-- =============================================
-- Author:		S.H.J
-- Create date: 2016.09.26
-- Description:	지사(지점별)기본공제 공제자료생성 
-- exec P_JisaOrJijumDeductMaking_지사지점별기본공제_자료생성 '201607','120006'
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaOrJijumDeductMaking_지사지점별기본공제_자료생성]
 @업적년월       AS  NVARCHAR(6)

,@등록자		 AS  NVARCHAR(10)
AS
BEGIN
 
	SET NOCOUNT ON;
	SET ANSI_WARNINGS OFF; -- '경고: 집계 또는 다른 SET 작업에 의해 Null 값이 제거되었습니다.' 처리

	--기 등록 삭제
	DELETE
	FROM	지사공제_기본공제내역
	WHERE	업적년월 = @업적년월
	;

    --
    INSERT INTO 지사공제_기본공제내역
    (   
	  업적년월
	, 점포코드

	, 총지급액

	, 생보액
	, 손보액
	, 자동차

	, 기준수수료

	, 본점공제액
	, 지점공제액
	, 공제계

	, 비고

    , 등록사원코드
	, 등록일자
	, 수정사원코드
	, 수정일자
    )
	SELECT	@업적년월
	,		AC.점포코드
	 
	
	,		ISNULL(SUM(ISNULL(CT.PAYTOTAL, 0)), 0)																AS TOTAL_PAY
	
	,		ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 4) = 'ISR1' THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)		AS LIFE_TOT_PAY
	,		ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 4) = 'ISR2' THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)		AS FIRE_TOT_PAY
	,		ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 3) = 'CAR'  THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)		AS CARE_TOT_PAY

	,		ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 3) = 'ISR'	THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0)		AS BASE_TOT_PAY
	,		CASE WHEN	MAX(AC.직할여부) = 'T'
			THEN 500000
			ELSE 0
			END																									AS BO_DEDUCT
	,		CASE WHEN	MAX(AC.직할여부) = 'F' AND
						ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 3) = 'ISR'	THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0) >= 10000000
			THEN 100000
			ELSE 0
			END																									AS BR_DEDUCT
	,		CASE WHEN	MAX(AC.직할여부) = 'T'
			THEN 500000
			ELSE 0
			END
		+	CASE WHEN	MAX(AC.직할여부) = 'F' AND
						ISNULL(SUM(CASE WHEN LEFT(CT.ISRCORPCD, 3) = 'ISR'	THEN ISNULL(CT.PAYTOTAL,0) ELSE 0 END), 0) >= 10000000
			THEN 100000
			ELSE 0
			END

	,		''																									AS ETC_REMARK

	,		''
	,		GETDATE()
	,		''
	,		GETDATE()

	FROM	IS_INCOMETOTAL					CT	WITH (NOLOCK)
			LEFT OUTER JOIN 점포마스터		AC	ON	CT.CD_COMPANY = AC.점포코드 

	WHERE	CT.ACCYYMM = @업적년월
	--AND		CT.CD_COMPANY NOT IN ('AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
	AND		CT.CD_COMPANY NOT IN ('','0000000001','00000000010','0000000271')
 
	GROUP BY AC.점포코드
	HAVING SUM(CT.PAYTOTAL) <> 0

	;

	 

 
END

