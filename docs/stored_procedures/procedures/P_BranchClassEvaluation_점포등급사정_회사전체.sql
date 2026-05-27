

CREATE PROCEDURE [dbo].[P_BranchClassEvaluation_점포등급사정_회사전체]
/*========================================================*/
-- 작성일	:	2016.05.27
-- 작성자	:	
-- 설명		:	점포등급사정평가(지점단위) - 조회
-- 변경이력	:	
-- EXEC P_BranchClassEvaluation_점포등급사정 '','',''	,'2014','3'		,'1'
/*========================================================*/
 @점포코드			AS	NVARCHAR(10)	=	''
,@평가년도			AS	NVARCHAR(4)		=	''
,@분기				AS	NVARCHAR(1)		=	''
,@탭				AS	NVARCHAR(10)	=	''

AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

		DECLARE @본부코드 NVARCHAR(10)	=	''
		DECLARE @지사코드 NVARCHAR(10)	=	''
		DECLARE @지점코드 NVARCHAR(10)	=	''
		DECLARE @점포레벨 NVARCHAR(1)	=	''


		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드
		PRINT @점포레벨
		PRINT len(@점포레벨)

		IF @점포레벨 = '2'
			BEGIN
				SET @본부코드 = @점포코드
				SET @지사코드 = ''
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '4'
			BEGIN
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SET @지사코드 = @점포코드
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '5'
			BEGIN
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
				SET @지점코드 = @점포코드
			END
		
	IF @탭 = '0'
	BEGIN
		--분기별 점포평가(전체 합산)
		SELECT	EV.EVAL_YYYY
		,		EV.[QUARTER]
		,		''					AS CD_REGION
		,		'전체'				AS NM_REGION
		,		''					AS CD_DIVISION
		,		''					AS NM_DIVISION
		,		''					AS CD_BRANCH
		,		''					AS NM_BRANCH
		,		''					AS DT_BIRTH
		,		''					AS BR_GUBUN
		,		0					AS SALES_MON
		,		0					AS EVAL_MON
		,		0					AS ROW_NUM
		
		,		SUM(EV.B_MON1)	AS B_MON1
		,		SUM(EV.B_MON2)	AS B_MON2
		,		SUM(EV.B_MON3)	AS B_MON3
		,		ROUND((ISNULL(SUM(EV.B_MON1), 0)
				+ ISNULL(SUM(EV.B_MON2), 0)
				+ ISNULL(SUM(EV.B_MON3), 0)) / 3.0, 2)	AS B_AVER
		,		SUM(EV.U_MON1)	AS U_MON1
		,		SUM(EV.U_MON2)	AS U_MON2
		,		SUM(EV.U_MON3)	AS U_MON3
		,		ROUND((ISNULL(SUM(EV.U_MON1), 0)
				+ ISNULL(SUM(EV.U_MON2), 0)
				+ ISNULL(SUM(EV.U_MON3), 0)) / 3.0, 2)	AS U_AVER
		,		SUM(EV.M_MON1)	AS M_MON1
		,		SUM(EV.M_MON2)	AS M_MON2
		,		SUM(EV.M_MON3)	AS M_MON3
		,		ROUND((ISNULL(SUM(EV.M_MON1), 0)
				+ ISNULL(SUM(EV.M_MON2), 0)
				+ ISNULL(SUM(EV.M_MON3), 0)) / 3.0, 2)	AS M_AVER
		,		SUM(EV.S_MON1)	AS S_MON1
		,		SUM(EV.S_MON2)	AS S_MON2
		,		SUM(EV.S_MON3)	AS S_MON3
		,		ROUND((ISNULL(SUM(EV.S_MON1), 0)
				+ ISNULL(SUM(EV.S_MON2), 0)
				+ ISNULL(SUM(EV.S_MON3), 0)) / 3.0, 2)	AS S_AVER
		,		SUM(EV.C_MON1)	AS C_MON1
		,		SUM(EV.C_MON2)	AS C_MON2
		,		SUM(EV.C_MON3)	AS C_MON3
		,		ROUND((ISNULL(SUM(EV.C_MON1), 0)
				+ ISNULL(SUM(EV.C_MON2), 0)
				+ ISNULL(SUM(EV.C_MON3), 0)) / 3.0, 2)	AS C_AVER
		,		CASE WHEN SUM(EV.U_YUJI1) > SUM(EV.U_MOJI1)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(EV.U_MOJI1), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(EV.U_YUJI1) / SUM(EV.U_MOJI1)) * 100, 4)
						END
				END				AS U_RAT1
		,		CASE WHEN SUM(EV.U_YUJI2) > SUM(EV.U_MOJI2)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(EV.U_MOJI2), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(EV.U_YUJI2) / SUM(EV.U_MOJI2)) * 100, 4)
						END
				END				AS U_RAT2
		,		CASE WHEN SUM(EV.U_YUJI3) > SUM(EV.U_MOJI3)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(EV.U_MOJI3), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(EV.U_YUJI3) / SUM(EV.U_MOJI3)) * 100, 4)
						END
				END				AS U_RAT3
		,		CASE WHEN SUM(EV.U_YUJITOT) > SUM(EV.U_MOJITOT)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(EV.U_MOJITOT), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(EV.U_YUJITOT) / SUM(EV.U_MOJITOT)) * 100, 4)
						END
				END				AS U_RATA

		,		SUM(EV.N_CNT1)	AS N_CNT1
		,		SUM(EV.N_CNT2)	AS N_CNT2
		,		SUM(EV.N_CNT3)	AS N_CNT3
		,		SUM(EV.N_CNTTOT)	AS N_CNTTOT
		,		SUM(EV.B_CNT1)	AS B_CNT1
		,		SUM(EV.B_CNT2)	AS B_CNT2
		,		SUM(EV.B_CNT3)	AS B_CNT3
		,		SUM(EV.B_CNTTOT)	AS B_CNTTOT
		,		CASE WHEN SUM(EV.B_CNTTOT) > SUM(EV.N_CNTTOT)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(EV.N_CNTTOT), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(EV.B_CNTTOT) / SUM(EV.N_CNTTOT)) * 100, 4)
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

		FROM	점포_등급사정_지점				EV
				LEFT OUTER JOIN 점포마스터		BR	ON	EV.CD_BRANCH = BR.점포코드		--지점
				LEFT OUTER JOIN 점포마스터		DV	ON	BR.직상점포코드 = DV.점포코드	--지사
				LEFT OUTER JOIN 점포마스터		RG	ON	DV.직상점포코드 = RG.점포코드		--본부
				--LEFT OUTER JOIN	점포마스터		AC	ON	EV.CD_BRANCH = AC.CD_DEPT	--지사

		WHERE	EV.EVAL_YYYY = @평가년도
		AND		EV.[QUARTER] = @분기
		AND		DV.점포영업유무 = 'T'

		AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

		AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)

		AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

		GROUP BY EV.EVAL_YYYY, EV.[QUARTER]
		;
	END

END

