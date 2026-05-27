

CREATE PROCEDURE [dbo].[P_StoreClassEvaluation_점포등급사정]
/*===============================================================*/
-- 작성일	:	2016.05.23
-- 작성자	:	
-- 설명		:	점포등급사정평가 - 조회
-- 변경이력	:	
-- EXEC P_StoreClassEvaluation_점포등급사정 '','2015','','1'
/*===============================================================*/
 @점포코드			AS	NVARCHAR(10)	=	''
,@평가년도			AS	NVARCHAR(4)		=	''
,@분기				AS	NVARCHAR(1)		=	''
,@탭				AS	NVARCHAR(10)	=	''
AS

BEGIN
--SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

		--DECLARE @점포코드 NVARCHAR(10)	=	''	--0000000211
		DECLARE @지사코드 NVARCHAR(10)	=	''
		DECLARE @지점코드 NVARCHAR(10)	=	''
		DECLARE @점포레벨 NVARCHAR(1)	=	''

		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드
		--PRINT @점포레벨
		--PRINT len(@점포레벨)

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
		--PRINT len(@지사코드)
		--PRINT len(@지점코드)

	IF @탭 = '0'
	BEGIN
		--분기별 점포평가
		SELECT	A.EVAL_YYYY
		,		A.[QUARTER]
		,		E.점포코드							AS CD_REGION
		,		REPLACE(E.점포명, '지역본부', '')	AS NM_REGION
		,		A.CD_DIVISION
		,		A.NM_DIVISION
		,		C.DT_BIRTH
		,		C.BR_GUBUN
		,		A.SALES_MON
		,		A.EVAL_MON
		,		D.ROW_NUM
		
		,		A.B_MON1
		,		A.B_MON2
		,		A.B_MON3
		,		A.B_AVER
		,		A.U_MON1
		,		A.U_MON2
		,		A.U_MON3
		,		A.U_AVER
		,		A.M_MON1
		,		A.M_MON2
		,		A.M_MON3
		,		A.M_AVER
		,		A.S_MON1
		,		A.S_MON2
		,		A.S_MON3
		,		A.S_AVER
		,		A.C_MON1
		,		A.C_MON2
		,		A.C_MON3
		,		A.C_AVER
		,		A.U_RAT1
		,		A.U_RAT2
		,		A.U_RAT3
		,		A.U_RATA

		,		A.N_CNT1
		,		A.N_CNT2
		,		A.N_CNT3
		,		A.N_CNTTOT
		,		A.B_CNT1
		,		A.B_CNT2
		,		A.B_CNT3
		,		A.B_CNTTOT
		,		A.BN_RATE
		
		,		A.CUR_GRADE
		,		A.EVAL_U
		,		A.EVAL_M
		,		A.EVAL_S
		,		A.EVAL_R	
		,		A.EVAL_SCORE
		,		A.YN_ACHIEVE
		,		A.EVAL_GRADE

		,		A.SAL_GRADE
		,		A.MON_GRADE
		,		A.APY_GRADE

		FROM	점포_등급사정					A
				LEFT OUTER JOIN 점포마스터		B	ON	A.CD_DIVISION = B.점포코드		--지사
				LEFT OUTER JOIN 점포마스터		E	ON	B.직상점포코드 = E.점포코드		--지점
				LEFT OUTER JOIN	(
								SELECT	DV.점포코드	AS CD_DEPT
								,		MAX(CASE WHEN AC.직할여부 = 'T' THEN AC.개설일자 ELSE '' END)	AS DT_BIRTH
								,		MAX(AC.점포영업유무)											AS YN_LEASEDISPLAY
								,		MAX(SY.NM_CODE)													AS BR_GUBUN
								FROM	점포마스터					AC
										LEFT OUTER JOIN 점포마스터	BR	ON	AC.점포코드 = BR.점포코드
										LEFT OUTER JOIN 점포마스터	DV	ON	BR.직상점포코드 = DV.점포코드
										LEFT OUTER JOIN SY_HRCODE	SY	ON	SY.CL_CODE = 'IS21' AND AC.점포구분 = SY.CD_CODE
								WHERE	1=1
								GROUP BY DV.점포코드
								)			C	ON	B.점포코드 = C.CD_DEPT
				LEFT OUTER JOIN (
								--점포 건제순
								SELECT	DV.점포코드	AS CD_DEPT
								,		CAST(ROW_NUMBER()OVER (ORDER BY MIN(DV.순서1)) AS NVARCHAR(5))	AS ROW_NUM
								FROM	점포마스터						AC
										LEFT OUTER JOIN 점포마스터		BR	ON	AC.점포코드 = BR.점포코드
										LEFT OUTER JOIN 점포마스터		DV	ON	BR.직상점포코드 = DV.점포코드
								WHERE	1=1
								--AND		BR.YN_VIEW = 'T'
								--AND		AC.YN_USE = 'T'
								--영업중인 점포만 보이게 2012.11.14	박종규 차장님
								AND		AC.점포영업유무 = 'T'
								AND		AC.점포코드 NOT IN ('0000000001','0000000010','0000000271','0000000920','0000000916','0000000915','0000000896','0000000897')	--'AAAA','AAKG','AAKH','ECTA','ECTB','ECTC','ECTD','ECTE'
								AND		BR.점포코드 IS NOT NULL
								GROUP BY DV.점포코드
								)		D	ON	B.점포코드 = D.CD_DEPT
		WHERE	A.EVAL_YYYY = @평가년도
		AND		A.[QUARTER] = @분기
		AND		C.YN_LEASEDISPLAY = 'T'

		AND		(len(@지사코드)=0 OR E.점포코드 = @지사코드)

		AND		(len(@지점코드)=0 OR B.점포코드 = @지점코드)

		ORDER BY B.순서1
		
	END
	ELSE IF @탭 = '1'
	BEGIN
		--년간 점포평가
		SELECT	AA.EVAL_YYYY
		,		AA.CD_REGION
		,		REPLACE(AA.NM_REGION, '지역본부', '')	AS NM_REGION
		,		AA.CD_DIVISION
		,		AA.NM_DIVISION

		,		SUM(AA.B_QUARTER1)	AS B_QUARTER1
		,		SUM(AA.B_QUARTER2)	AS B_QUARTER2
		,		SUM(AA.B_QUARTER3)	AS B_QUARTER3
		,		SUM(AA.B_QUARTER4)	AS B_QUARTER4

		,		SUM(AA.U_QUARTER1)	AS U_QUARTER1
		,		SUM(AA.U_QUARTER2)	AS U_QUARTER2
		,		SUM(AA.U_QUARTER3)	AS U_QUARTER3
		,		SUM(AA.U_QUARTER4)	AS U_QUARTER4

		,		SUM(AA.M_QUARTER1)	AS M_QUARTER1
		,		SUM(AA.M_QUARTER2)	AS M_QUARTER2
		,		SUM(AA.M_QUARTER3)	AS M_QUARTER3
		,		SUM(AA.M_QUARTER4)	AS M_QUARTER4

		,		SUM(AA.S_QUARTER1)	AS S_QUARTER1
		,		SUM(AA.S_QUARTER2)	AS S_QUARTER2
		,		SUM(AA.S_QUARTER3)	AS S_QUARTER3
		,		SUM(AA.S_QUARTER4)	AS S_QUARTER4

		,		SUM(AA.C_QUARTER1)	AS C_QUARTER1
		,		SUM(AA.C_QUARTER2)	AS C_QUARTER2
		,		SUM(AA.C_QUARTER3)	AS C_QUARTER3
		,		SUM(AA.C_QUARTER4)	AS C_QUARTER4

		,		SUM(AA.R_QUARTER1)	AS R_QUARTER1
		,		SUM(AA.R_QUARTER2)	AS R_QUARTER2
		,		SUM(AA.R_QUARTER3)	AS R_QUARTER3
		,		SUM(AA.R_QUARTER4)	AS R_QUARTER4

		,		MAX(AA.Y_QUARTER1)	AS Y_QUARTER1
		,		MAX(AA.Y_QUARTER2)	AS Y_QUARTER2
		,		MAX(AA.Y_QUARTER3)	AS Y_QUARTER3
		,		MAX(AA.Y_QUARTER4)	AS Y_QUARTER4

		,		MAX(AA.GRADE1)		AS GRADE1
		,		MAX(AA.GRADE2)		AS GRADE2
		,		MAX(AA.GRADE3)		AS GRADE3
		,		MAX(AA.GRADE4)		AS GRADE4

		FROM	(
				SELECT	A.EVAL_YYYY
				,		E.점포코드							AS CD_REGION
				,		E.점포명							AS NM_REGION
				,		A.CD_DIVISION
				,		A.NM_DIVISION

				,		CASE WHEN A.[QUARTER] = '1' THEN A.B_AVER ELSE 0 END B_QUARTER1
				,		CASE WHEN A.[QUARTER] = '2' THEN A.B_AVER ELSE 0 END B_QUARTER2
				,		CASE WHEN A.[QUARTER] = '3' THEN A.B_AVER ELSE 0 END B_QUARTER3
				,		CASE WHEN A.[QUARTER] = '4' THEN A.B_AVER ELSE 0 END B_QUARTER4

				,		CASE WHEN A.[QUARTER] = '1' THEN A.U_AVER ELSE 0 END U_QUARTER1
				,		CASE WHEN A.[QUARTER] = '2' THEN A.U_AVER ELSE 0 END U_QUARTER2
				,		CASE WHEN A.[QUARTER] = '3' THEN A.U_AVER ELSE 0 END U_QUARTER3
				,		CASE WHEN A.[QUARTER] = '4' THEN A.U_AVER ELSE 0 END U_QUARTER4

				,		CASE WHEN A.[QUARTER] = '1' THEN A.M_AVER ELSE 0 END M_QUARTER1
				,		CASE WHEN A.[QUARTER] = '2' THEN A.M_AVER ELSE 0 END M_QUARTER2
				,		CASE WHEN A.[QUARTER] = '3' THEN A.M_AVER ELSE 0 END M_QUARTER3
				,		CASE WHEN A.[QUARTER] = '4' THEN A.M_AVER ELSE 0 END M_QUARTER4

				,		CASE WHEN A.[QUARTER] = '1' THEN A.S_AVER ELSE 0 END S_QUARTER1
				,		CASE WHEN A.[QUARTER] = '2' THEN A.S_AVER ELSE 0 END S_QUARTER2
				,		CASE WHEN A.[QUARTER] = '3' THEN A.S_AVER ELSE 0 END S_QUARTER3
				,		CASE WHEN A.[QUARTER] = '4' THEN A.S_AVER ELSE 0 END S_QUARTER4

				,		CASE WHEN A.[QUARTER] = '1' THEN A.C_AVER ELSE 0 END C_QUARTER1
				,		CASE WHEN A.[QUARTER] = '2' THEN A.C_AVER ELSE 0 END C_QUARTER2
				,		CASE WHEN A.[QUARTER] = '3' THEN A.C_AVER ELSE 0 END C_QUARTER3
				,		CASE WHEN A.[QUARTER] = '4' THEN A.C_AVER ELSE 0 END C_QUARTER4

				,		CASE WHEN A.[QUARTER] = '1' THEN A.U_RATA ELSE 0 END R_QUARTER1
				,		CASE WHEN A.[QUARTER] = '2' THEN A.U_RATA ELSE 0 END R_QUARTER2
				,		CASE WHEN A.[QUARTER] = '3' THEN A.U_RATA ELSE 0 END R_QUARTER3
				,		CASE WHEN A.[QUARTER] = '4' THEN A.U_RATA ELSE 0 END R_QUARTER4

				,		CASE WHEN A.[QUARTER] = '1' THEN A.YN_ACHIEVE ELSE '' END Y_QUARTER1
				,		CASE WHEN A.[QUARTER] = '2' THEN A.YN_ACHIEVE ELSE '' END Y_QUARTER2
				,		CASE WHEN A.[QUARTER] = '3' THEN A.YN_ACHIEVE ELSE '' END Y_QUARTER3
				,		CASE WHEN A.[QUARTER] = '4' THEN A.YN_ACHIEVE ELSE '' END Y_QUARTER4

				,		CASE WHEN A.[QUARTER] = '1' THEN A.CUR_GRADE ELSE '' END GRADE1
				,		CASE WHEN A.[QUARTER] = '2' THEN A.CUR_GRADE ELSE '' END GRADE2
				,		CASE WHEN A.[QUARTER] = '3' THEN A.CUR_GRADE ELSE '' END GRADE3
				,		CASE WHEN A.[QUARTER] = '4' THEN A.CUR_GRADE ELSE '' END GRADE4

				FROM	점포_등급사정					A
						LEFT OUTER JOIN 점포마스터		B	ON	A.CD_DIVISION = B.점포코드
						LEFT OUTER JOIN 점포마스터		E	ON	B.직상점포코드 = E.점포코드
						LEFT OUTER JOIN	(
										SELECT	DV.점포코드				AS CD_DEPT
										,		MAX(AC.점포영업유무)	AS YN_LEASEDISPLAY
										FROM	점포마스터					AC
												LEFT OUTER JOIN 점포마스터	BR	ON	AC.점포코드 = BR.점포코드
												LEFT OUTER JOIN 점포마스터	DV	ON	BR.직상점포코드 = DV.점포코드
										WHERE	1=1
										GROUP BY DV.점포코드
										)			C	ON	B.점포코드 = C.CD_DEPT
				WHERE	A.EVAL_YYYY = @평가년도
				AND		C.YN_LEASEDISPLAY = 'T'

				AND		(len(@지사코드)=0 OR E.점포코드 = @지사코드)

				AND		(len(@지점코드)=0 OR B.점포코드 = @지점코드)

				) AA
				LEFT OUTER JOIN 점포마스터	BB	ON	AA.CD_DIVISION = BB.점포코드
		GROUP BY AA.EVAL_YYYY, AA.CD_REGION, AA.NM_REGION, AA.CD_DIVISION, AA.NM_DIVISION, BB.순서1
		ORDER BY BB.순서1
		;
	END

END

