-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.09
-- Description:	FP원천징수용 수수료 엑셀용 조회 

-- 그리드에 뿌릴 데이터는 FP원천징수용 수수료 등록(본사용) - P_FPWithholdingTaxPgm_FP원천징수용수수료_조회 와 같음 

-- EXEC P_FPWithHoldingList_FP원천징수용수수료_엑셀용조회 '0000000001','201510'
-- =============================================
CREATE PROCEDURE [dbo].[P_FPWithHoldingList_FP원천징수용수수료_엑셀용조회] 
@점포코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(6)

AS
BEGIN
	
	SET NOCOUNT ON;

	--엑셀저장용
		SELECT	WH.ACCYYMM
		,		WH.CD_COMPANY
		,		CD.점포명
		,		''								AS 사원코드
		,		''								AS 사원명
		--,		''								AS 주민번호
		,		''								AS 주소
		,		ISNULL(SUM(WTHOLD_AMOUNT), 0)	AS 원천징수신고액
		,		ISNULL(SUM(TAX_AMOUNT), 0)		AS 세금_원천징수
		,		1								AS 순서1
		,		CD.순서3 as 순서2

		FROM	IS_WITHHOLDINGTAX_VER2										 WH
				INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD ON WH.CD_COMPANY = CD.점포코드

		WHERE	WH.ACCYYMM		= @업적년월
		AND		WH.CD_COMPANY	NOT IN ('0000000001','0000000010','0000000271','0000000896','0000000897','0000000915','0000000916','0000000920')
		AND		CD.점포영업유무 = 'T'

		GROUP BY WH.ACCYYMM, WH.CD_COMPANY, CD.점포명, CD.순서3

		UNION ALL
		
		--신고대상(현재 재적인만)
		SELECT	@업적년월							AS ACCYYMM
		,		CD.점포코드							AS CD_COMPANY
		,		CD.	점포명						
		,		HU.사원코드		
		,		HU.사원명		
		--,		CONVERT(nvarchar, DecryptByKey(HU.ENCRYPT_RES))		AS NO_RES
		,		CASE WHEN LEN(HU.주민등록지주소1 + HU.주민등록지주소2) = 0
				THEN HU.현주소1 + HU.현주소2
				ELSE HU.주민등록지주소1 + HU.주민등록지주소2
				END									AS 주소
		
		,		0									AS 원천징수신고액
		,		0									AS 세금_원천징수

		,		2									AS 순서1

		,		CD.순서3 as 순서2							

		FROM	사원마스터									HU
				INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) CD ON HU.점포코드 = CD.점포코드
				INNER JOIN UFN_GET_SOCIETYREGIST_EMPLIST()	SR	ON	HU.사원코드 = SR.사원코드
		
		WHERE	CD.점포영업유무 = 'T'
		AND		CD.점포코드 NOT IN ('0000000001','0000000010','0000000271','0000000896','0000000897','0000000915','0000000916','0000000920')
			
		ORDER BY CD.순서3, 순서1
		;





END

