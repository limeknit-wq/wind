


CREATE PROCEDURE [dbo].[P_StoreClassEvaluation_점포등급사정_회사전체]
/*===============================================================*/
-- 작성일	:	2016.05.23
-- 작성자	:	
-- 설명		:	점포등급사정평가 - 조회
-- 변경이력	:	
-- EXEC P_StoreClassEvaluation_점포등급사정_회사전체 '','2015','1','1'
/*===============================================================*/
 @점포코드			AS	NVARCHAR(10)	=	''
,@평가년도			AS	NVARCHAR(4)		=	''
,@분기				AS	NVARCHAR(1)		=	''
,@탭				AS	NVARCHAR(10)	=	''
AS

BEGIN
--SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

		--DECLARE @점포코드 NVARCHAR(10) = '0000000011';
		DECLARE @지사코드 NVARCHAR(10)	=	''
		DECLARE @지점코드 NVARCHAR(10)	=	''
		DECLARE @점포레벨 NVARCHAR(1)	=	''

		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드
		--PRINT @점포레벨

		IF @점포레벨 = '2'
			BEGIN
				SET @지사코드 = @점포코드
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '4'
			BEGIN
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SET @지점코드 = @점포코드
			END

		--PRINT @지사코드
		--PRINT @지점코드

	IF @탭 = '0'
	BEGIN
		--분기별 점포평가(회사전체 합산
		SELECT	A.EVAL_YYYY
		,		A.[QUARTER]
		,		''					AS CD_REGION
		,		'회사전체'			AS NM_REGION
		,		''					AS CD_DIVISION
		,		''					AS NM_DIVISION
		,		''					AS DT_BIRTH
		,		''					AS BR_GUBUN
		,		0					AS SALES_MON
		,		0					AS EVAL_MON
		,		0					AS ROW_NUM
		
		,		SUM(A.B_MON1)	AS B_MON1
		,		SUM(A.B_MON2)	AS B_MON2
		,		SUM(A.B_MON3)	AS B_MON3
		,		ROUND((ISNULL(SUM(A.B_MON1), 0)
				+ ISNULL(SUM(A.B_MON2), 0)
				+ ISNULL(SUM(A.B_MON3), 0)) / 3.0, 2)	AS B_AVER
		,		SUM(A.U_MON1)	AS U_MON1
		,		SUM(A.U_MON2)	AS U_MON2
		,		SUM(A.U_MON3)	AS U_MON3
		,		ROUND((ISNULL(SUM(A.U_MON1), 0)
				+ ISNULL(SUM(A.U_MON2), 0)
				+ ISNULL(SUM(A.U_MON3), 0)) / 3.0, 2)	AS U_AVER
		,		SUM(A.M_MON1)	AS M_MON1
		,		SUM(A.M_MON2)	AS M_MON2
		,		SUM(A.M_MON3)	AS M_MON3
		,		ROUND((ISNULL(SUM(A.M_MON1), 0)
				+ ISNULL(SUM(A.M_MON2), 0)
				+ ISNULL(SUM(A.M_MON3), 0)) / 3.0, 2)	AS M_AVER
		,		SUM(A.S_MON1)	AS S_MON1
		,		SUM(A.S_MON2)	AS S_MON2
		,		SUM(A.S_MON3)	AS S_MON3
		,		ROUND((ISNULL(SUM(A.S_MON1), 0)
				+ ISNULL(SUM(A.S_MON2), 0)
				+ ISNULL(SUM(A.S_MON3), 0)) / 3.0, 2)	AS S_AVER
		,		SUM(A.C_MON1)	AS C_MON1
		,		SUM(A.C_MON2)	AS C_MON2
		,		SUM(A.C_MON3)	AS C_MON3
		,		ROUND((ISNULL(SUM(A.C_MON1), 0)
				+ ISNULL(SUM(A.C_MON2), 0)
				+ ISNULL(SUM(A.C_MON3), 0)) / 3.0, 2)	AS C_AVER
		,		CASE WHEN SUM(A.U_YUJI1) > SUM(A.U_MOJI1)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(A.U_MOJI1), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(A.U_YUJI1) / SUM(A.U_MOJI1)) * 100, 4)
						END
				END				AS U_RAT1
		,		CASE WHEN SUM(A.U_YUJI2) > SUM(A.U_MOJI2)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(A.U_MOJI2), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(A.U_YUJI2) / SUM(A.U_MOJI2)) * 100, 4)
						END
				END				AS U_RAT2
		,		CASE WHEN SUM(A.U_YUJI3) > SUM(A.U_MOJI3)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(A.U_MOJI3), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(A.U_YUJI3) / SUM(A.U_MOJI3)) * 100, 4)
						END
				END				AS U_RAT3
		,		CASE WHEN SUM(A.U_YUJITOT) > SUM(A.U_MOJITOT)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(A.U_MOJITOT), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(A.U_YUJITOT) / SUM(A.U_MOJITOT)) * 100, 4)
						END
				END				AS U_RATA

		,		SUM(A.N_CNT1)	AS N_CNT1
		,		SUM(A.N_CNT2)	AS N_CNT2
		,		SUM(A.N_CNT3)	AS N_CNT3
		,		SUM(A.N_CNTTOT)	AS N_CNTTOT
		,		SUM(A.B_CNT1)	AS B_CNT1
		,		SUM(A.B_CNT2)	AS B_CNT2
		,		SUM(A.B_CNT3)	AS B_CNT3
		,		SUM(A.B_CNTTOT)	AS B_CNTTOT
		,		CASE WHEN SUM(A.B_CNTTOT) > SUM(A.N_CNTTOT)
				THEN	100
				ELSE	CASE WHEN ISNULL(SUM(A.N_CNTTOT), 0) = 0 
						THEN 0 
						ELSE ROUND((SUM(A.B_CNTTOT) / SUM(A.N_CNTTOT)) * 100, 4)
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

		FROM	점포_등급사정					A
				LEFT OUTER JOIN 점포마스터		B	ON	A.CD_DIVISION = B.점포코드
				LEFT OUTER JOIN 점포마스터		E	ON	B.직상점포코드 = E.점포코드
				LEFT OUTER JOIN	(
								SELECT	DV.점포코드	AS CD_DEPT
								,		MAX(CASE WHEN AC.직할여부 = 'T' THEN AC.개설일자 ELSE '' END)	AS DT_BIRTH
								,		MAX(AC.점포영업유무)										AS YN_LEASEDISPLAY
								,		MAX(SY.NM_CODE)												AS BR_GUBUN
								FROM	점포마스터					AC
										LEFT OUTER JOIN 점포마스터	BR	ON	AC.점포코드 = BR.점포코드
										LEFT OUTER JOIN 점포마스터	DV	ON	BR.직상점포코드 = DV.점포코드
										LEFT OUTER JOIN SY_HRCODE	SY	ON	SY.CL_CODE = 'IS21' AND AC.점포구분 = SY.CD_CODE
								WHERE	1=1
								GROUP BY DV.점포코드
								)			C	ON	B.점포코드 = C.CD_DEPT
		WHERE	A.EVAL_YYYY = @평가년도
		AND		A.[QUARTER] = @분기
		AND		C.YN_LEASEDISPLAY = 'T'

		AND		(len(@지사코드)=0 OR E.점포코드 = @지사코드)

		AND		(len(@지점코드)=0 OR B.점포코드 = @지점코드)

		GROUP BY A.EVAL_YYYY, A.[QUARTER]
		;
	END

END


