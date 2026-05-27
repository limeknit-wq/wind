-- =============================================
-- Author: 서정배
-- Create date: 2017-03-28
-- Description:	보험상품 비교설명 확인서 조회
-- exec P_ProductCompareExplain_s '0000000001', '20170401', '20170403'
-- =============================================
CREATE PROCEDURE [dbo].[P_ProductCompareExplain_s]
	-- Add the parameters for the stored procedure here
	@점포코드	VARCHAR(10) = '',
	@시작일자	VARCHAR(8) = '',
	@종료일자	VARCHAR(8) = '',
	@사원코드	VARCHAR(10) = '',
	@출력번호	NVARCHAR(20) = '',
	@IDX		BIGINT = 0
AS
BEGIN
	SET NOCOUNT ON;

	IF ISNULL(@IDX, 0) = 0
	BEGIN
		DECLARE @종료일자_끝시간 AS VARCHAR(20)

		SELECT @종료일자_끝시간 = @종료일자 + ' 23:59:59.999'

		SELECT			AC.IDX
		,				본부				=	CD.본부명
		,				사업단				=	CD.사업단명
		,				지사				=	CD.지사명
		,				지점				=	CD.지점명
		,				사원코드			=	AC.NO_EMP
		,				사원명				=	HU.사원명
		,				직책				=	S1.NM_CODE
		,				계약자				=	AC.GEYAKJA_NM
		,				생년월일			=	CONVERT(VARCHAR(16), AC.BIRTH_DATE, 120)
		,				보험사				=	AC.WONSUSA_CD
		,				상품				=	AC.PRODUCT_NM
		,				신청사원코드		=	AC.REG_NO_EMP
		,				신청사원명			=	HU2.사원명
		,				등록일자				=	CONVERT(VARCHAR(16), AC.REG_DATE, 120)
		,				비고				=	AC.BIGO
		,				STATUS_CD			=	AC.STATUS_CD
		,				INSURE_NUM			=	AC.INSURE_NUM
		FROM			CP_PRODUCT_COMPARE_EXPLAIN	AC
						LEFT OUTER JOIN 사원마스터		HU  ON	HU.사원코드 = AC.NO_EMP
						LEFT OUTER JOIN 사원_상세1		HD	ON	HU.사원코드 = HD.사원코드
						LEFT OUTER JOIN 사원마스터		HU2	ON	HU2.사원코드 = AC.REG_NO_EMP
						--INNER JOIN 점포마스터V CD ON HU.지점 = CD.점포코드
						INNER JOIN F_ORG_TopDown2(@점포코드) CD ON CD.점포코드 = HU.점포코드
						LEFT OUTER JOIN SY_HRCODE	S1	ON	S1.CL_CODE = 'IS10' AND HU.직책코드 = S1.CD_CODE
						--LEFT OUTER JOIN SY_HRCODE	S2	ON	S2.CL_CODE = 'IS46' AND AC.BANK_CD = S2.CD_CODE
						--LEFT OUTER JOIN SY_HRCODE	S3	ON	S3.CL_CODE = 'HU24' AND AC.RELATION = S3.CD_CODE
						--LEFT OUTER JOIN SY_HRCODE	S4	ON	S4.CL_CODE = 'HU115' AND AC.STATUS_CD = S4.CD_CODE
		WHERE			AC.REG_DATE >= @시작일자
		AND				AC.REG_DATE <= @종료일자_끝시간
		AND				HU.사원코드		LIKE @사원코드 + '%'
		AND				AC.IDX			LIKE @출력번호 + '%'
		AND				AC.STATUS_CD != 9
		ORDER BY		AC.REG_DATE DESC
	END
	ELSE
	BEGIN
		SELECT			AC.IDX
		,				AC.NO_EMP	
		,				GEYAKJA_NM
		,				REPLACE(CONVERT(VARCHAR(16), AC.BIRTH_DATE, 120), '-', '') AS BIRTH_DATE
		,				WONSUSA_CD
		,				PRODUCT_NM
		,				BIGO
		,				STATUS_CD
		,				INSURE_NUM
		,				REG_DATE
		,				REG_NO_EMP
		,				MOD_DATE
		,				MOD_NO_EMP
		,				HU.사원명
		FROM			CP_PRODUCT_COMPARE_EXPLAIN	AC
						LEFT OUTER JOIN 사원마스터	HU	ON HU.사원코드 = AC.NO_EMP
		WHERE			AC.IDX = @IDX
	END
	
END
