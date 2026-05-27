-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.05
-- Description:	위험충당금 반환 조회

-- EXEC P_RiskAllowancesReturnPay_위험충담금반환_조회 'S','201609','0000000001'
-- EXEC P_RiskAllowancesReturnPay_위험충담금반환_조회 'DT','201309','0000000286'
-- =============================================
CREATE PROCEDURE [dbo].[P_RiskAllowancesReturnPay_위험충담금반환_조회]
@MOD			AS VARCHAR(2)
, @지급년월		AS VARCHAR(6)
, @점포코드		AS VARCHAR(10)
 
AS
BEGIN
	 
	SET NOCOUNT ON;


	IF @MOD = 'S'
	BEGIN
		-- 월변반환
		SELECT	  RR.지급년월
				, RR.점포코드
				, CD.점포명
				, RR.지급일자
				, RR.위험충당금I_적립월
				, RR.위험충당금I_적립액
				, RR.위험충당금II_적립월
				, RR.위험충당금II_적립액
				, RR.반환액
				, RR.원천세액
				, RR.실송금액
				, RR.추가지급이자액
				, RR.계좌번호
				, RR.은행명
				, RR.예금주
 

		FROM	위험충당금반환	RR
				INNER JOIN F_ORG_TopDown(@점포코드) CD ON RR.점포코드 = CD.점포코드
		
		WHERE	RR.지급년월 = @지급년월

		ORDER BY CD.순서3
		;

		-- 차수
		SELECT	COUNT(DISTINCT 지급년월)	AS 차수
		FROM	위험충당금반환
		WHERE	지급년월 <= @지급년월
		;

		--위험충당금 환급액 누적
		SELECT	FI.점포코드
		,		BR.점포명
		
		,		FI.위험충당금I_적립액
		,		FI.위험충당금II_적립액

		,		FI.추가지급이자액
		,		FI.반환액

		,		ISNULL(PP.위험충당선지급액,0) AS 위험충당선지급액

		,		PP.비고
		FROM	(
				SELECT	점포코드

				,		ISNULL(SUM(위험충당금I_적립액), 0)		AS 위험충당금I_적립액
				,		ISNULL(SUM(위험충당금II_적립액), 0)		AS 위험충당금II_적립액

				,		ISNULL(SUM(추가지급이자액), 0)			AS 추가지급이자액
				,		ISNULL(SUM(반환액), 0)					AS 반환액
				
				FROM	위험충당금반환
				WHERE	지급년월 <= @지급년월
				GROUP BY 점포코드 
				)											FI
				LEFT OUTER JOIN 위험충당금선지급	PP	ON	FI.점포코드 = PP.점포코드 
				INNER JOIN F_ORG_TopDown(@점포코드) BR	ON	FI.점포코드 = BR.점포코드
				
		ORDER BY BR.순서3
		;
	END

	ELSE IF @MOD = 'DT' --  배출지사 위험충당금 
	BEGIN
		SELECT	AA.ACCYYMM	AS 적립월
		,		OC.점포명	
		,		OD.점포명   AS 배출지사
		,		SUM(AA.RESERVEAMOUNT1)		AS 위험충당금II
		FROM	(
				SELECT	AA.ACCYYMM
				,		CASE WHEN AA.CD_OUT_COMPANY <> AA.CD_COMPANY THEN OC.점포코드 ELSE '' END	AS CD_OUT_COMPANY
				,		AA.CD_COMPANY
				,		AA.RESERVEAMOUNT1				AS RESERVEAMOUNT1
				FROM	IS_PAYINGOUT					AA
						LEFT OUTER JOIN 점포마스터	OC	ON	AA.CD_OUT_COMPANY = OC.점포코드
		
				WHERE	AA.ACCYYMM = @지급년월 --적립월
				)	AA
				LEFT OUTER JOIN 점포마스터	OC	ON	AA.CD_OUT_COMPANY = OC.점포코드
				LEFT OUTER JOIN 점포마스터	OD	ON	AA.CD_COMPANY = OD.점포코드

		WHERE	AA.CD_OUT_COMPANY = @점포코드
		GROUP BY AA.ACCYYMM, OC.점포명, OD.점포명
		;
	END


 
END

