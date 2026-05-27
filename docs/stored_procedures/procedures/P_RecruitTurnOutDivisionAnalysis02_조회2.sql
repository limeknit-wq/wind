

CREATE PROC [dbo].[P_RecruitTurnOutDivisionAnalysis02_조회2]
/*========================================================*/
-- 작성일	:	2016.07.24
-- 작성자	:	
-- 설명		:	리크루팅지사관리 - 조회(점포등급사정평가)
-- 변경이력	:	
-- EXEC USP_RecruitTurnOutDivisionAnalysis02_Sel01 'A600000','A601000',''		,'2015','1','1'
/*========================================================*/
 @점포코드			AS	NVARCHAR(10)
-- @본부코드			AS	NVARCHAR(10)
--,@지사코드		AS	NVARCHAR(10)
,@도입지사코드	AS	NVARCHAR(10)

,@업적년도			AS	NVARCHAR(4)
,@분기			AS	NVARCHAR(1)

,@탭			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on

		DECLARE @본부코드 NVARCHAR(10)	=	''
		DECLARE @지사코드 NVARCHAR(10)	=	''

		DECLARE @점포레벨 NVARCHAR(1)	=	''


		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드

		IF @점포레벨 = '2'
			BEGIN
				SET @본부코드 = @점포코드
				SET @지사코드 = ''
			END
		ELSE IF @점포레벨 = '4'
			BEGIN
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SET @지사코드 = @점포코드
			END
		ELSE IF @점포레벨 = '5'
			BEGIN
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
			END


	IF @탭 = '1'
	BEGIN
		
		--분기별 점포평가(피도입지사 전체 합산)
		SELECT	SE.년도
		,		SE.분기
		,		''					AS CD_REGION
		,		'전체'				AS NM_REGION
		,		''					AS CD_DIVISION
		,		''					AS NM_DIVISION
		,		''					AS DT_BIRTH
		,		''					AS BR_GUBUN
		,		0					AS SALES_MON
		,		0					AS EVAL_MON
		
		,		SUM(SE.재적1)	AS B_MON1
		,		SUM(SE.재적2)	AS B_MON2
		,		SUM(SE.재적3)	AS B_MON3
		,		ROUND((ISNULL(SUM(SE.재적1), 0)
				+ ISNULL(SUM(SE.재적2), 0)
				+ ISNULL(SUM(SE.재적3), 0)) / 3.0, 2)	AS B_AVER
		,		SUM(SE.유실적1)	AS U_MON1
		,		SUM(SE.유실적2)	AS U_MON2
		,		SUM(SE.유실적3)	AS U_MON3
		,		ROUND((ISNULL(SUM(SE.유실적1), 0)
				+ ISNULL(SUM(SE.유실적2), 0)
				+ ISNULL(SUM(SE.유실적3), 0)) / 3.0, 2)	AS U_AVER
		,		SUM(SE.월납P1)	AS M_MON1
		,		SUM(SE.월납P2)	AS M_MON2
		,		SUM(SE.월납P3)	AS M_MON3
		,		ROUND((ISNULL(SUM(SE.월납P1), 0)
				+ ISNULL(SUM(SE.월납P2), 0)
				+ ISNULL(SUM(SE.월납P3), 0)) / 3.0, 2)	AS M_AVER
		,		SUM(SE.장기계약수수료1)	AS S_MON1
		,		SUM(SE.장기계약수수료2)	AS S_MON2
		,		SUM(SE.장기계약수수료3)	AS S_MON3
		,		ROUND((ISNULL(SUM(SE.장기계약수수료1), 0)
				+ ISNULL(SUM(SE.장기계약수수료2), 0)
				+ ISNULL(SUM(SE.장기계약수수료3), 0)) / 3.0, 2)	AS S_AVER
		,		SUM(SE.자동차수수료1)	AS C_MON1
		,		SUM(SE.자동차수수료2)	AS C_MON2
		,		SUM(SE.자동차수수료3)	AS C_MON3
		,		ROUND((ISNULL(SUM(SE.자동차수수료1), 0)
				+ ISNULL(SUM(SE.자동차수수료2), 0)
				+ ISNULL(SUM(SE.자동차수수료3), 0)) / 3.0, 2)	AS C_AVER
		,		CASE WHEN SUM(SE.유지금액13회차1) > SUM(SE.모집금액13회차1)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(SE.모집금액13회차1), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(SE.유지금액13회차1) / SUM(SE.모집금액13회차1)) * 100, 4)
						END
				END				AS U_RAT1
		,		CASE WHEN SUM(SE.유지금액13회차2) > SUM(SE.모집금액13회차2)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(SE.모집금액13회차2), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(SE.유지금액13회차2) / SUM(SE.모집금액13회차2)) * 100, 4)
						END
				END				AS U_RAT2
		,		CASE WHEN SUM(SE.유지금액13회차3) > SUM(SE.모집금액13회차3)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(SE.모집금액13회차3), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(SE.유지금액13회차3) / SUM(SE.모집금액13회차3)) * 100, 4)
						END
				END				AS U_RAT3
		,		CASE WHEN SUM(SE.유지금액13회차3개월합산) > SUM(SE.모집금액13회차3개월합산)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(SE.모집금액13회차3개월합산), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(SE.유지금액13회차3개월합산) / SUM(SE.모집금액13회차3개월합산)) * 100, 4)
						END
				END				AS U_RATA

		,		SUM(SE.신계약건수1)	AS N_CNT1
		,		SUM(SE.신계약건수2)	AS N_CNT2
		,		SUM(SE.신계약건수3)	AS N_CNT3
		,		SUM(SE.신계약건수계)	AS N_CNTTOT
		,		SUM(SE.불판건수1)	AS B_CNT1
		,		SUM(SE.불판건수2)	AS B_CNT2
		,		SUM(SE.불판건수3)	AS B_CNT3
		,		SUM(SE.불판건수계)	AS B_CNTTOT
		,		CASE WHEN SUM(SE.불판건수계) > SUM(SE.신계약건수계)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(SE.신계약건수계), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(SE.불판건수계) / SUM(SE.신계약건수계)) * 100, 4)
						END
				END				AS BN_RATE
		
		,		''				AS CUR_GRADE
		,		0				AS EVAL_U
		,		0				AS EVAL_M
		,		0				AS EVAL_S
		,		0				AS EVAL_R	
		,		0				AS EVAL_SCORE
		,		''				AS YN_ACHIEVE
		,		''				AS EVAL_GRADE

		,		''				AS SAL_GRADE
		,		''				AS MON_GRADE
		,		''				AS APY_GRADE

		FROM	OG_STORECLASS_EVAL				SE
				LEFT OUTER JOIN 점포마스터		DV	ON	SE.점포코드 = DV.점포코드			--지사
				LEFT OUTER JOIN 점포마스터		RG	ON	DV.직상점포코드 = RG.점포코드		--본부
				LEFT OUTER JOIN	(
								SELECT	DV.점포코드
								,		MAX(CASE WHEN AC.직할여부 = 'T' THEN AC.설립승인일 ELSE '' END)	AS DT_BIRTH
								,		MAX(AC.점포영업유무)											AS 점포영업유무
								,		MAX(SY.NM_CODE)													AS BR_GUBUN
								FROM	점포마스터						AC
										--LEFT OUTER JOIN 점포마스터		BR	ON	AC.CD_DEPT = BR.CD_DEPT
										LEFT OUTER JOIN 점포마스터		DV	ON	AC.직상점포코드 = DV.점포코드
										LEFT OUTER JOIN SY_HRCODE	SY	ON	SY.CL_CODE = 'IS21' AND AC.점포구분 = SY.CD_CODE
								WHERE	1=1
								GROUP BY DV.점포코드
								)			AC	ON	DV.점포코드 = AC.점포코드
				--피도입지사
				INNER JOIN DBO.[UFN_GET_TURN_OUT_DIVISION](@본부코드, @지사코드)	SS	ON	DV.점포코드 = SS.점포코드

		WHERE	SE.년도 = @업적년도
		AND		SE.분기 = @분기
		AND		AC.점포영업유무 = 'T'

		AND		(len(@도입지사코드)=0 OR DV.점포코드 = @도입지사코드)

		GROUP BY SE.년도, SE.분기
		;
	END
	
END

