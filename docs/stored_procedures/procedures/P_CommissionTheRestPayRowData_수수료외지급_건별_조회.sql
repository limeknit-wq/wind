-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.23
-- Description:	수수료외 지급(건별) 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_CommissionTheRestPayRowData_수수료외지급_건별_조회]
@TABINDEX		AS NVARCHAR(1)
, @점포코드		AS NVARCHAR(10)
, @보험사코드	AS NVARCHAR(10)
, @시작년월		AS NVARCHAR(6)
, @종료년월		AS NVARCHAR(6)

AS
BEGIN
	
	SET NOCOUNT ON;

    IF @TABINDEX = '0'
	BEGIN
		--지점단위
		SELECT	EP.ACCYYMM
		,		EP.ISRCORPCD
		,		EP.AGENCY_CODE
		,		EP.AGENCY_NAME
		,		EP.PAY_AMOUNT
		,		EP.ETC_BIGO

		,		EP.CD_REGION
		,		EP.CD_DIVISION
		,		EP.CD_BRANCH
		
		,		EP.SEQNO
		
	
		FROM	IS_BR_ETC_PREMIUME			EP(nolock)
				INNER JOIN F_ORG_TopDown(@점포코드)	CD	ON EP.CD_BRANCH = CD.점포코드
				
		WHERE	EP.ACCYYMM BETWEEN @시작년월 AND @종료년월

		AND		EP.ISRCORPCD LIKE @보험사코드 +'%'

		ORDER BY EP.ACCYYMM, CD.순서2
		;
	END

	ELSE IF @TABINDEX = '1'
	BEGIN
		--FP단위
		SELECT	EP.ACCYYMM
		,		EP.ISRCORPCD
		,		EP.JOIN_CODE
		,		EP.JOIN_NAME
		,		EP.PAY_AMOUNT
		,		EP.ETC_BIGO

		,		EP.CD_REGION
		,		EP.CD_DIVISION
		,		EP.CD_BRANCH
		,		EP.NO_EMP
		,		HU.사원명
		,		EP.SEQNO
		
		FROM	IS_FP_ETC_PREMIUME			EP(nolock)
				LEFT OUTER JOIN	사원마스터	HU(nolock)	ON	EP.NO_EMP = HU.사원코드
				INNER JOIN F_ORG_TopDown(@점포코드)	CD	ON EP.CD_BRANCH = CD.점포코드

		WHERE	EP.ACCYYMM BETWEEN @시작년월 AND @종료년월

		AND		EP.ISRCORPCD LIKE @보험사코드 +'%'

		ORDER BY EP.ACCYYMM, CD.순서2, HU.사원명
		;
	END
END

