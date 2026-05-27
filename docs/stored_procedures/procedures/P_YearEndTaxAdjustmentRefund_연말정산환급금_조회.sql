-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.11
-- Description:	연말정산 환급금 조회

-- P_YearEndTaxAdjustmentRefund_연말정산환급금_조회 '0000000001','2013',''

-- SELECT * FROM FI_RETURN_TAX
-- =============================================
CREATE PROCEDURE [dbo].[P_YearEndTaxAdjustmentRefund_연말정산환급금_조회]
@점포코드	AS NVARCHAR(10)
, @년도		AS NVARCHAR(4)
, @송금상태	AS NVARCHAR(10)

AS
BEGIN

	SET NOCOUNT ON;

	SELECT	RT.ACCYYYY						AS 년도
	,		RT.NO_RES								AS 주민번호
	,		RT.RTNTAX_SO						AS 환급세액소득세
	,		RT.RTNTAX_JI							AS 환급세액지방소득세
	,		RT.RTNTAX_SP							AS 환급세액농어촌특별세
	,		ISNULL(RT.CHARGE_AMT,0)		AS 수수료공제


	,		BR.본부							
	,		BR.본부명
	,		BR.지사
	,		BR.지사명
	,		RT.CD_BRANCH						AS 지점
	,		BR.지점명								
	,		RT.NO_EMP								AS 사원코드
	,		RT.NM_KORNAME						AS 사원명
	,		RT.CD_JOBRES							AS 직책코드
	,		RT.YN_RETIRE							AS 퇴직여부

	,		RT.RTNTAX_SO + RT.RTNTAX_JI + RT.RTNTAX_SP	AS 환급계
	,		RT.DEDUCT_AMT						AS 공제요청액
	
	,		RT.SEND_AMOUNT					AS 최종송금액

	,		RT.ACCOUNTNUM						AS 계좌번호
	,		RT.BANKCODE							AS 은행코드
	,		RT.DEPOSITOR							AS 예금주
	--,		(CASE WHEN HU.NO_EMP IS NOT NULL AND LEN(RT.ACCOUNTNUM) > 0 THEN 'F' ELSE 'T' END)	AS YN_EDIT

	,		RT.DEDUCT_REASON					AS 공제사유

	,		ISNULL(RT.ST_SEND, 'F')			AS 송금상태
	,       DZ.DZ_CODE							AS 더존코드
	
	
	  FROM	FI_RETURN_TAX						RT
			INNER JOIN F_ORG_TopDown(@점포코드) BR	ON RT.CD_BRANCH = BR.점포코드	
			LEFT OUTER JOIN IS_DZEMPCODE DZ ON DZ.NO_RES = RT.NO_RES		 

	WHERE	RT.ACCYYYY = @년도 
	AND		RT.ST_SEND LIKE @송금상태 +'%'

	ORDER BY BR.순서3, RT.NM_KORNAME
    

END

