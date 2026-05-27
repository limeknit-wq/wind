-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.10
-- Description:	수수료 입금내역 확인(지사별) - 총액
-- EXEC P_JisaPayingInCheck_수수료입금내역확인_총액 '201702','0000000011','0000000011','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaPayingInCheck_수수료입금내역확인_총액]
 @ACCYYMM			AS	NVARCHAR(6)
,@CD_DEPT			AS	NVARCHAR(10)
,@CD_DIVISION		AS	NVARCHAR(10)
,@ISRCORPCD			AS	NVARCHAR(10)
,@CD_PAYTYPE		AS	NVARCHAR(10)
--,@CD_SENDTYPE		AS	NVARCHAR(10)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

    --정산내역(총괄)
	SELECT	A.ACCYYMM
	
	,		A.총수수료
	,		A.RT_F02
	
	,		A.기본경비
	,       A.비례경비I
	--,		A.비례경비I + A.비례경비II +  A.리쿠르팅 as 비례경비I
	,		A.위험충당금I 
	,		A.비례경비II
	,		A.리쿠르팅
	,		A.위험충당금II
	,		A.지사경비
	,		A.기타공제1
	,		A.원천징수
	,		A.기타공제2
	
	,		A.도입
	,		A.배출
	,		ISNULL(B.BR_PREPAY, 0)				AS 개별지급계 
	
	,		ISNULL(B.SD_PAYTOTAL, 0)			AS FP일괄송금
	,		ISNULL(A.개별지급계, 0)
		-	ISNULL(B.BR_PREPAY, 0)
		-	ISNULL(B.SD_PAYTOTAL, 0)			AS FP일괄지급차
	--2014.01.07	OH.J.S
	,		ISNULL(A.개별지급계, 0)					AS 실지급계
	FROM	(
			SELECT	PO.ACCYYMM
			
			,		ISNULL(SUM(PO.WIL_PAYMENT), 0)			AS 총수수료
			,		ISNULL(SUM(PO.RETURNAMOUNT), 0)			AS RT_F02
			 

			,		ISNULL(SUM(PO.OPEREXPENSE), 0)			AS 기본경비

			,		ISNULL(SUM(PO.CAPITALAMOUNT), 0) + ISNULL(SUM(PO.PROPORAMOUNT), 0) +	ISNULL(SUM(PO.RECRUITAMOUNT), 0) + ISNULL(SUM(PO.RESERVEAMOUNT1), 0)	AS 비례경비I
			,		ISNULL(SUM(PO.RESERVEAMOUNT), 0) 		AS 위험충당금I 
			,		ISNULL(SUM(PO.PROPORAMOUNT), 0)			AS 비례경비II
			,		ISNULL(SUM(PO.RECRUITAMOUNT), 0)		AS 리쿠르팅
			,		ISNULL(SUM(PO.RESERVEAMOUNT1), 0)		AS 위험충당금II
			,		ISNULL(SUM(PO.BRANCHEXPENSE), 0)		AS 지사경비
			,		ISNULL(SUM(PO.ETC_DEMP1), 0)			AS 기타공제1
			,		ISNULL(SUM(PO.TAXAMOUNT), 0)			AS 원천징수
			,		ISNULL(SUM(PO.ETC_DEMP2), 0)			AS 기타공제2
			
			,		ISNULL(SUM(PO.INTRODUCTION), 0)			AS 도입
			,		ISNULL(SUM(PO.DISCHARGE), 0)			AS 배출
			--2013.12.03
			--,		ISNULL(SUM(PO.WIL_PAYMENT), 0)
			--	-	ISNULL(SUM(PO.OPEREXPENSE), 0)
			--	-	ISNULL(SUM(PO.CAPITALAMOUNT), 0)
			--	-	ISNULL(SUM(PO.RESERVEAMOUNT), 0)
			--	-	ISNULL(SUM(PO.PROPORAMOUNT), 0)
			--	-	ISNULL(SUM(PO.RECRUITAMOUNT), 0)
			--	-	ISNULL(SUM(PO.RESERVEAMOUNT1), 0)
			--	-	ISNULL(SUM(PO.BRANCHEXPENSE), 0)
			--	-	ISNULL(SUM(PO.ETC_DEMP1), 0)
			--	-	ISNULL(SUM(PO.TAXAMOUNT), 0)
			--	-	ISNULL(SUM(PO.ETC_DEMP2), 0)
			--	+	ISNULL(SUM(PO.INTRODUCTION), 0)
			--	+	ISNULL(SUM(PO.DISCHARGE), 0)			AS RT_F15
			,		ISNULL(SUM(PO.WAS_PAYMENT), 0)			AS 개별지급계
				
			FROM	IS_PAYINGOUT							PO 

				inner JOIN	F_ORG_TopDown(@CD_DEPT) A ON PO.CD_COMPANY = A.점포코드 --and @ACCYYMM between left(A.시작일,6) and left(A.종료일,6) and A.점포코드 <> '0000000001'

			WHERE	PO.ACCYYMM = @ACCYYMM
			  and   PO.ACCYYMM >= '201701'
			  AND		PO.ISRCORPCD LIKE @ISRCORPCD + '%'
			--AND		PO.CD_COMPANY <> '0000000001'  --'AAAA'
			--AND     RG.점포코드 <> '0000000001'  
			--AND		A.화면표시여부 = 'T'

			AND		(CASE WHEN @CD_PAYTYPE = '' OR @CD_PAYTYPE = '%' THEN '1' ELSE PO.CD_PAYTYPE END)
				=	(CASE WHEN @CD_PAYTYPE = '' OR @CD_PAYTYPE = '%' THEN '1' ELSE @CD_PAYTYPE END)
				 

			GROUP BY PO.ACCYYMM
			)	A
			LEFT OUTER JOIN	(
							SELECT	FI.ACCYYMM
							,		SUM(FI.BR_PREPAY)				AS BR_PREPAY
							,		SUM(CASE WHEN FI.SD_PAYTOTAL = 0
									THEN FI.FP_PAYTOTAL
									ELSE FI.SD_PAYTOTAL
									END)							AS SD_PAYTOTAL
							FROM	FI_PREMIUM_ACCOUNT_CHECK		FI
									--inner JOIN 점포마스터		DV	ON	FI.CD_DIVISION = (select 지사 from 점포마스터 where 점포코드 = @CD_DEPT )	--지사
									--LEFT OUTER JOIN 점포마스터		RG	ON	DV.본부 = RG.점포코드		--지역
									-- 2017.03.24 전체 & 본부 전체 조회시에도 총액 출력
									INNER JOIN F_ORG_TopDown(@CD_DEPT)	A	ON	FI.CD_DIVISION = A.점포코드 
									--inner JOIN	F_ORG_TopDown(@CD_DEPT) A ON FI.CD_DIVISION = A.점포코드 --and @ACCYYMM between left(A.시작일,6) and left(A.종료일,6) and A.점포코드 <> '0000000001'
						
							WHERE	ACCYYMM = @ACCYYMM
							  --and   FI.CD_DIVISION = (select max(지사) from 점포마스터 where 점포코드 = @CD_DEPT )
							/*AND		( CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE RG.CD_DEPT END )
								=	( CASE WHEN @CD_REGION = '' OR @CD_REGION = '%' THEN '1' ELSE @CD_REGION END )

							AND		( CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE DV.CD_DEPT END )
								=	( CASE WHEN @CD_DIVISION = '' OR @CD_DIVISION = '%' THEN '1' ELSE @CD_DIVISION END )*/

							GROUP BY FI.ACCYYMM
							)	B
			ON	A.ACCYYMM = B.ACCYYMM
	WHERE	1=1

END

