-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.04
-- Description:	본부별 업무추진비 

-- P_BusinessTaskForceCostPgm_본부별업무추진비_자동계산 '0000000001','201510'
-- =============================================
CREATE PROCEDURE [dbo].[P_BusinessTaskForceCostPgm_본부별업무추진비_자동계산]
@점포코드		AS NVARCHAR(10)
, @업적년월		AS NVARCHAR(6)

AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT	@업적년월									AS 업적년월		
    ,		A.점포코드									
    ,		CONVERT(NVARCHAR(8), GETDATE(), 112)		AS 출금일자

    ,		ISNULL(B.WIL_PAYMENT,0)						AS 총수수료		
	,		0.01 * 100									AS 정산기준총수수료율	
	,		FLOOR(ISNULL(B.RESERVEAMOUNT, 0) / 0.01)	AS 정산기준총수수료	

	,		(
			B.WIL_PAYMENT
		-	B.CAPITALRATE
		-	B.OPEREXPENSE
		-	B.CAPITALAMOUNT
		-	B.LOANAMOUNT
		-	B.SYSTEMEXPENSE
		-	B.BRANCHEXPENSE
		-	B.ETC_DEMP1
		-	B.TAXAMOUNT
			)															AS 공제후_업무추진대상액	

	,		0.001 * 100														AS 업무추진비비례_비율	
    ,		FLOOR(FLOOR(ISNULL(B.RESERVEAMOUNT, 0) / 0.01) * 0.001)		AS 업무추진비비례_세전			
	,		FLOOR
				(
					FLOOR(FLOOR(ISNULL(B.RESERVEAMOUNT, 0) / 0.01) * 0.001)
				*	0.033
				)															AS 세금
    ,		FLOOR(FLOOR(ISNULL(B.RESERVEAMOUNT, 0) / 0.01) * 0.001)	--세전
			-	
			FLOOR
				(
					FLOOR(FLOOR(ISNULL(B.RESERVEAMOUNT, 0) / 0.01) * 0.001)
				*	0.033
				)
																			AS 업무추진비비례_세후	
	,		ISNULL(A.업무추진비_기본, 0)									AS 업무추진비_기본	
	,		(
			FLOOR(FLOOR(ISNULL(B.RESERVEAMOUNT, 0) / 0.01) * 0.001)
			-	
			FLOOR
				(
					FLOOR(FLOOR(ISNULL(B.RESERVEAMOUNT, 0) / 0.01) * 0.001)
				*	0.033
				)
			)
		+	ISNULL(A.업무추진비_기본, 0)											AS 업무추진비_송금액	

    ,		A.계좌
	,		A.예금주
	,		A.은행
	--,		A.업무추진비_기본
    ,		A.기본경비계산여부

    FROM	점포_본부별업무추진비_계정 A


			LEFT OUTER JOIN	(
							SELECT	A.ACCYYMM,
									--A.CD_COMPANY
									b.본부								AS CD_DEPT --지역본부 
						 
							,	    MAX(A.PAYINGOUTDT)							AS PAYINGOUTDT  --출금일자 
							,		SUM(ISNULL(WIL_PAYMENT, 0))					AS WIL_PAYMENT --총수수료 
						 
							,		CASE WHEN SUM(WIL_PAYMENT) < 0
									THEN SUM(0)
									ELSE SUM(ISNULL(CAPITALRATE, 0) * 100)
									END											AS CAPITALRATE      --수수료 환수 
							,		SUM(OPEREXPENSE)							AS OPEREXPENSE		--본사운영경비;(기본)
							,		CASE WHEN SUM(WIL_PAYMENT) < 0
									THEN SUM(0)
									ELSE SUM(CAPITALAMOUNT)
									END											AS CAPITALAMOUNT	--본사운영경비(비례)

							,		CASE WHEN SUM(WIL_PAYMENT) < 0
									THEN SUM(0)
									ELSE SUM(ISNULL(LOANRATE, 0) * 100)
									END											AS LOANRATE			--특별시책비;(0.2%)
							,		CASE WHEN SUM(WIL_PAYMENT) < 0
									THEN SUM(0)
									ELSE SUM(LOANAMOUNT)
									END											AS LOANAMOUNT		--특별시책비
						 
							,		SUM(ISNULL(TAXRATE, 0))						AS TAXRATE			--세금(원천징수 3.3%)
							,		SUM(ISNULL(TAXAMOUNT, 0))					AS TAXAMOUNT		--세금(원천징수)금액

							,		SUM(ISNULL(RETURNAMOUNT, 0))				AS RETURNAMOUNT  --수수료;환수
							
							,		SUM(ISNULL(SYSTEMEXPENSE, 0))				AS SYSTEMEXPENSE  -- 전산운영비
							,		SUM(ISNULL(BRANCHEXPENSE, 0))				AS BRANCHEXPENSE  --지사경비이체
							,		SUM(ISNULL(ETC_DEMP1, 0))					AS ETC_DEMP1

							,       SUM(ISNULL(RESERVEAMOUNT, 0))  				AS RESERVEAMOUNT  --위험 충당

							FROM	IS_PAYINGOUT			A
									INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드, @업적년월) B ON A.CD_COMPANY = B.점포코드
								
							WHERE	A.ACCYYMM = @업적년월
							AND		B. 사용여부= 'T' 
							AND		A.CD_COMPANY <> '0000000001'

							GROUP BY A.ACCYYMM, B.본부  --A.CD_COMPANY


							) B
			ON	A.점포코드 = B.CD_DEPT
END

