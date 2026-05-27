-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.05
-- Description:	위험충당금 반환 - 일괄생성
-- =============================================
CREATE PROCEDURE [dbo].[P_RiskAllowancesReturnPay_위험충담금반환_일괄생성]
@지급년월		AS NVARCHAR(6)

, @등록사원코드	AS NVARCHAR(10)
 
AS
DECLARE	@P0_YEAR3			AS NVARCHAR(6)
,		@P0_YEAR5			AS NVARCHAR(6)
,		@위험충당지급이자율 AS NUMERIC(10, 4)

;

BEGIN

	SET NOCOUNT ON;

	--기준월3개월전월
	SET @P0_YEAR3 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -37, CONVERT(DATETIME, @지급년월 + '01')), 112), 1, 6);
	SET @P0_YEAR5 = SUBSTRING(CONVERT(NVARCHAR, DATEADD(MM, -61, CONVERT(DATETIME, @지급년월 + '01')), 112), 1, 6);

	--기등록건 삭제
	IF EXISTS	(
				SELECT	1
				FROM	위험충당금반환
				WHERE	지급년월 = @지급년월
					)
			DELETE
			FROM	위험충당금반환
			WHERE	지급년월 = @지급년월
			;
	
	--이자율 조회
	SELECT	@위험충당지급이자율 = NUM_RELATION1
	FROM	SY_HRCODE
	WHERE	CL_CODE = 'IS105'
	AND		CD_CODE = '1'
	;

	
		
	--위험충당금 환급액 생성
	INSERT INTO 위험충당금반환
	(		  지급년월
			, 점포코드
			, 지급일자
			, 위험충당금I_적립월
			, 위험충당금I_적립액
			, 위험충당금II_적립월
			, 위험충당금II_적립액

			, 반환액
			, 원천세액
			, 실송금액

			, 추가지급이자액
			, 위험충당지급이자율

			, 계좌번호
			, 은행명
			, 예금주
			, 등록사원코드
			, 등록일자
			, 수정사원코드
			, 수정일자	
	)
	SELECT	@지급년월
	,		BP.점포코드
	,		CONVERT(NVARCHAR(8), GETDATE(), 112)
	
	,		BP.RISK1_ACCYYMM
	,		BP.RISK1_RTNAMT

	,		BP.RISK2_ACCYYMM
	,		BP.RISK2_RTNAMT

	,		(BP.RISK1_RTNAMT + BP.RISK2_RTNAMT)
		+	FLOOR((BP.RISK1_RTNAMT + BP.RISK2_RTNAMT)
				* (CASE WHEN @지급년월 IN ('201212','201301') THEN 0.003 ELSE @위험충당지급이자율 END)) -- 반환액

	,		FLOOR(
					(	(BP.RISK1_RTNAMT + BP.RISK2_RTNAMT) + FLOOR((BP.RISK1_RTNAMT + BP.RISK2_RTNAMT)
					  * (CASE WHEN @지급년월 IN ('201212','201301') THEN 0.003 ELSE @위험충당지급이자율 END))
					)
					* 0.033) --원천세액

	,		((BP.RISK1_RTNAMT + BP.RISK2_RTNAMT)
			+	FLOOR((BP.RISK1_RTNAMT + BP.RISK2_RTNAMT)
					* (CASE WHEN @지급년월 IN ('201212','201301') THEN 0.003 ELSE @위험충당지급이자율 END)))
		-	FLOOR(
					(	(BP.RISK1_RTNAMT + BP.RISK2_RTNAMT) + FLOOR((BP.RISK1_RTNAMT + BP.RISK2_RTNAMT)
					  * (CASE WHEN @지급년월 IN ('201212','201301') THEN 0.003 ELSE @위험충당지급이자율 END))
					)
					* 0.033) -- 실송금액
	
	,		FLOOR((BP.RISK1_RTNAMT + BP.RISK2_RTNAMT)
		*	(CASE WHEN @지급년월 IN ('201212','201301') THEN 0.003 ELSE @위험충당지급이자율 END)) -- 추가지급이자액

	,		CASE WHEN @지급년월 IN ('201212','201301') THEN 0.003 ELSE @위험충당지급이자율 END --위험충당지급이자율

	,		AM.ACCOUNTNUM
	,		AM.BANKNM
	,		AM.DEPOSITOR

	,		@등록사원코드
	,		GETDATE()
	,		@등록사원코드
	,		GETDATE()
	
	FROM	(
			SELECT	점포코드
			--위험충당금액(I)
			,		RISK1_ACCYYMM	= MAX(	CASE 
											WHEN 업적년월 >= '201305' AND @P0_YEAR5 = 업적년월 THEN @P0_YEAR5		--5년
											WHEN 업적년월 <= '201304' AND @P0_YEAR3 = 업적년월 THEN @P0_YEAR3		--3년
											ELSE ''
											END)
			,		RISK1_RTNAMT	= SUM(	CASE
											WHEN 업적년월 >= '201305' AND @P0_YEAR5 = 업적년월 THEN 위험충당금액	--5년
											WHEN 업적년월 <= '201304' AND @P0_YEAR3 = 업적년월 THEN 위험충당금액	--3년
											ELSE 0
											END)
			--위험충당금액(II)
			,		RISK2_ACCYYMM	= MAX(CASE WHEN @P0_YEAR3 = 업적년월 THEN @P0_YEAR3 ELSE '' END)		--3년
			,		RISK2_RTNAMT	= SUM(CASE WHEN @P0_YEAR3 = 업적년월 THEN 위험충당금액2 ELSE 0 END)	--3년
	
			FROM	수수료지사별출금
			WHERE	업적년월 IN (@P0_YEAR3, @P0_YEAR5)
			GROUP BY 점포코드
			)									BP
			LEFT OUTER JOIN	점포마스터			AC	ON	BP.점포코드 = AC.점포코드
			LEFT OUTER JOIN 점포_계좌정보		CA	ON	CA.ACC_ITEMCD = 'A04' AND CA.YN_USE = 'T' AND BP.점포코드 = CA.CD_COMPANY
			LEFT OUTER JOIN  점포_계좌마스터	AM	ON	CA.ACCOUNTNUM = AM.ACCOUNTNUM 
	
	WHERE	(BP.RISK1_RTNAMT + BP.RISK2_RTNAMT) <> 0
	;
	 
 
END	 

