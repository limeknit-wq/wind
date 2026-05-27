-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.22
-- Description:	일반보험 월별현황 - 조회(원수사별 접수)

-- TAMS 프로시저 USP_GeneralInsurMonthlyReport_Sel01, USP_GeneralInsurMonthlyReport_Sel02 참조

-- exec [P_GeneralInsurMonthlyReport_일반보험월별현황_지사별]  '0000000001','2016','A'
-- =============================================
CREATE PROCEDURE [dbo].[P_GeneralInsurMonthlyReport_일반보험월별현황_지사별]
@점포코드		AS NVARCHAR(10)
, @업적년도		AS NVARCHAR(4)
, @실적기준		AS NVARCHAR(1)

AS

BEGIN
	
	SET NOCOUNT ON;

	IF @실적기준  =  'A' --접수
	BEGIN
		SELECT	  CD.본부명, CD.본부명_단축 
				, CD.지사명
				, CD.지점명

				, CD.본부
				, CD.지사
				, CD.지점

		--보험료
				, ISNULL(SUM(CASE WHEN SUBSTRING(CG.영수일자, 1, 4) = @업적년도		   THEN CG.원보험료 ELSE 0 END), 0)	AS 총합계_업적
				
				, ISNULL(SUM(CASE WHEN SUBSTRING(CG.영수일자, 1, 6) = @업적년도 + '01' THEN CG.원보험료 ELSE 0 END), 0)	AS 월01_업적
				, ISNULL(SUM(CASE WHEN SUBSTRING(CG.영수일자, 1, 6) = @업적년도 + '02' THEN CG.원보험료 ELSE 0 END), 0)	AS 월02_업적
				, ISNULL(SUM(CASE WHEN SUBSTRING(CG.영수일자, 1, 6) = @업적년도 + '03' THEN CG.원보험료 ELSE 0 END), 0)	AS 월03_업적
				, ISNULL(SUM(CASE WHEN SUBSTRING(CG.영수일자, 1, 6) = @업적년도 + '04' THEN CG.원보험료 ELSE 0 END), 0)	AS 월04_업적
				, ISNULL(SUM(CASE WHEN SUBSTRING(CG.영수일자, 1, 6) = @업적년도 + '05' THEN CG.원보험료 ELSE 0 END), 0)	AS 월05_업적
				, ISNULL(SUM(CASE WHEN SUBSTRING(CG.영수일자, 1, 6) = @업적년도 + '06' THEN CG.원보험료 ELSE 0 END), 0)	AS 월06_업적
				, ISNULL(SUM(CASE WHEN SUBSTRING(CG.영수일자, 1, 6) = @업적년도 + '07' THEN CG.원보험료 ELSE 0 END), 0)	AS 월07_업적
				, ISNULL(SUM(CASE WHEN SUBSTRING(CG.영수일자, 1, 6) = @업적년도 + '08' THEN CG.원보험료 ELSE 0 END), 0)	AS 월08_업적
				, ISNULL(SUM(CASE WHEN SUBSTRING(CG.영수일자, 1, 6) = @업적년도 + '09' THEN CG.원보험료 ELSE 0 END), 0)	AS 월09_업적
				, ISNULL(SUM(CASE WHEN SUBSTRING(CG.영수일자, 1, 6) = @업적년도 + '10' THEN CG.원보험료 ELSE 0 END), 0)	AS 월10_업적
				, ISNULL(SUM(CASE WHEN SUBSTRING(CG.영수일자, 1, 6) = @업적년도 + '11' THEN CG.원보험료 ELSE 0 END), 0)	AS 월11_업적
				, ISNULL(SUM(CASE WHEN SUBSTRING(CG.영수일자, 1, 6) = @업적년도 + '12' THEN CG.원보험료 ELSE 0 END), 0)	AS 월12_업적

				, CD.순서3

		FROM	계약_일반계약업로드					CG (NOLOCK)
				INNER JOIN 사원마스터				HM (NOLOCK)	ON	CG.모집인사원코드 = HM.사원코드
				INNER JOIN F_ORG_TopDown(@점포코드)	CD	ON	HM.지점 = CD.점포코드

		WHERE	CG.영수일자 LIKE @업적년도 +'%'
		
		GROUP BY  CD.본부명,CD.본부명_단축, CD.지사명, CD.지점명, CD.본부, CD.지사, CD.지점, CD.순서3
		ORDER BY  CD.순서3
	END

	ELSE IF @실적기준 = 'S' -- 정산
	BEGIN
		SELECT	  CD.본부명,CD.본부명_단축 
				, CD.지사명
				, CD.지점명

				, CD.본부
				, CD.지사
				, CD.지점

		--총계
		,		ISNULL(SUM(CASE WHEN SUBSTRING(ND.ACCYYMM, 1, 4) = @업적년도		THEN ND.INSURANCEFEE ELSE 0 END), 0)	AS 총합계_업적
		
		--보험료
		,		ISNULL(SUM(CASE WHEN SUBSTRING(ND.ACCYYMM, 1, 6) = @업적년도 + '01' THEN ND.INSURANCEFEE ELSE 0 END), 0)	AS 월01_업적
		,		ISNULL(SUM(CASE WHEN SUBSTRING(ND.ACCYYMM, 1, 6) = @업적년도 + '02' THEN ND.INSURANCEFEE ELSE 0 END), 0)	AS 월02_업적
		,		ISNULL(SUM(CASE WHEN SUBSTRING(ND.ACCYYMM, 1, 6) = @업적년도 + '03' THEN ND.INSURANCEFEE ELSE 0 END), 0)	AS 월03_업적
		,		ISNULL(SUM(CASE WHEN SUBSTRING(ND.ACCYYMM, 1, 6) = @업적년도 + '04' THEN ND.INSURANCEFEE ELSE 0 END), 0)	AS 월04_업적
		,		ISNULL(SUM(CASE WHEN SUBSTRING(ND.ACCYYMM, 1, 6) = @업적년도 + '05' THEN ND.INSURANCEFEE ELSE 0 END), 0)	AS 월05_업적
		,		ISNULL(SUM(CASE WHEN SUBSTRING(ND.ACCYYMM, 1, 6) = @업적년도 + '06' THEN ND.INSURANCEFEE ELSE 0 END), 0)	AS 월06_업적
		,		ISNULL(SUM(CASE WHEN SUBSTRING(ND.ACCYYMM, 1, 6) = @업적년도 + '07' THEN ND.INSURANCEFEE ELSE 0 END), 0)	AS 월07_업적
		,		ISNULL(SUM(CASE WHEN SUBSTRING(ND.ACCYYMM, 1, 6) = @업적년도 + '08' THEN ND.INSURANCEFEE ELSE 0 END), 0)	AS 월08_업적
		,		ISNULL(SUM(CASE WHEN SUBSTRING(ND.ACCYYMM, 1, 6) = @업적년도 + '09' THEN ND.INSURANCEFEE ELSE 0 END), 0)	AS 월09_업적
		,		ISNULL(SUM(CASE WHEN SUBSTRING(ND.ACCYYMM, 1, 6) = @업적년도 + '10' THEN ND.INSURANCEFEE ELSE 0 END), 0)	AS 월10_업적
		,		ISNULL(SUM(CASE WHEN SUBSTRING(ND.ACCYYMM, 1, 6) = @업적년도 + '11' THEN ND.INSURANCEFEE ELSE 0 END), 0)	AS 월11_업적
		,		ISNULL(SUM(CASE WHEN SUBSTRING(ND.ACCYYMM, 1, 6) = @업적년도 + '12' THEN ND.INSURANCEFEE ELSE 0 END), 0)	AS 월12_업적

		,		CD.순서3
		FROM	(
				
				--수수료
				SELECT	ACCYYMM
				,		CD_COMPANY
				,		ISRCORPCD
				

				,		INSURANCEFEE = SUM(	CASE
											WHEN ISRCORPCD = 'ISR201' AND INITEMGBCD = 'C02' AND INITEMCD IN ('114','126','130') THEN ISNULL(INCOMEAMT, 0) --KB
											WHEN ISRCORPCD = 'ISR202' AND INITEMGBCD = 'C02' AND INITEMCD IN ('114','105','117') THEN ISNULL(INCOMEAMT, 0)		 --동부
											WHEN ISRCORPCD = 'ISR203' AND INITEMGBCD = 'C02' AND INITEMCD = '108' THEN ISNULL(INCOMEAMT, 0)						 --MG손보
											WHEN ISRCORPCD = 'ISR204'					   THEN 0																  --AIG손보
											WHEN ISRCORPCD = 'ISR205' AND INITEMGBCD = 'C02' AND INITEMCD IN ('106','126','145') THEN ISNULL(INCOMEAMT, 0)		 --메리츠화재
											WHEN ISRCORPCD = 'ISR206' AND INITEMGBCD = 'C02' AND INITEMCD IN ('105','122') THEN ISNULL(INCOMEAMT, 0)			 --한화손보
											WHEN ISRCORPCD = 'ISR207' AND INITEMGBCD = 'C02' AND INITEMCD IN ('110','101') THEN ISNULL(INCOMEAMT, 0)			 --현대해상
											WHEN ISRCORPCD = 'ISR208' AND INITEMGBCD = 'C02' AND INITEMCD IN ('108','116') THEN ISNULL(INCOMEAMT, 0)			 --흥국화재
											--2013.07.15	이지선																													
											--WHEN ISRCORPCD = 'ISR209' AND INITEMGBCD = 'C02' AND INITEMCD IN ('101','103','105','107','126','128') THEN ISNULL(INCOMEAMT, 0)		
											WHEN ISRCORPCD = 'ISR209' AND INITEMGBCD = 'C02' AND INITEMCD IN ('101','107') THEN ISNULL(INCOMEAMT, 0)			 --롯데손보							
											WHEN ISRCORPCD = 'ISR210' AND INITEMGBCD = 'C02' AND INITEMCD IN ('101','111') THEN ISNULL(INCOMEAMT, 0)			 --삼성화재
											WHEN ISRCORPCD = 'ISR212'					   THEN 0																 --농협손보
											ELSE 0 END)
				FROM	IS_INCOMEDETAIL (NOLOCK)
				WHERE	1=1
				AND		LEFT(ACCYYMM, 4) = @업적년도
				AND		CD_COMPANY NOT IN ('0000000001','0000000010','0000000271','0000000896','0000000897','0000000915','0000000916','0000000920')
				AND		LEFT(ISRCORPCD, 4) = 'ISR2'
				GROUP BY ACCYYMM, CD_COMPANY, ISRCORPCD
				)									ND

				INNER JOIN F_ORG_TopDown(@점포코드) CD ON ND.CD_COMPANY = CD.점포코드

		WHERE	CD.점포영업유무 = 'T'

		GROUP BY  CD.본부명,CD.본부명_단축, CD.지사명, CD.지점명, CD.본부, CD.지사, CD.지점, CD.순서3
		
		ORDER BY CD.순서3

	END


END

