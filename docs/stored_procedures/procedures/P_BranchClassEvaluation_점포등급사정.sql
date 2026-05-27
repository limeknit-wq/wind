

CREATE PROCEDURE [dbo].[P_BranchClassEvaluation_점포등급사정]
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
		--분기별 점포평가
		SELECT	EV.EVAL_YYYY
		,		EV.[QUARTER]
		,		RG.점포코드							AS CD_REGION
		,		REPLACE(RG.점포명, '지역본부', '')	AS NM_REGION
		,		DV.점포코드							AS CD_DIVISION
		,		DV.점포명							AS NM_DIVISION
		,		EV.CD_BRANCH
		,		EV.NM_BRANCH
		,		BR.개설일자							AS DT_BIRTH
		,		S1.NM_CODE							AS BR_GUBUN
		,		EV.SALES_MON
		,		EV.EVAL_MON
		
		,		EV.B_MON1
		,		EV.B_MON2
		,		EV.B_MON3
		,		EV.B_AVER
		,		EV.U_MON1
		,		EV.U_MON2
		,		EV.U_MON3
		,		EV.U_AVER
		,		EV.M_MON1
		,		EV.M_MON2
		,		EV.M_MON3
		,		EV.M_AVER
		,		EV.S_MON1
		,		EV.S_MON2
		,		EV.S_MON3
		,		EV.S_AVER
		,		EV.C_MON1
		,		EV.C_MON2
		,		EV.C_MON3
		,		EV.C_AVER
		,		EV.U_RAT1
		,		EV.U_RAT2
		,		EV.U_RAT3
		,		EV.U_RATA

		,		EV.N_CNT1
		,		EV.N_CNT2
		,		EV.N_CNT3
		,		EV.N_CNTTOT
		,		EV.B_CNT1
		,		EV.B_CNT2
		,		EV.B_CNT3
		,		EV.B_CNTTOT
		,		EV.BN_RATE
		
		,		EV.CUR_GRADE
		,		EV.EVAL_U
		,		EV.EVAL_M
		,		EV.EVAL_S
		,		EV.EVAL_R	
		,		EV.EVAL_SCORE
		,		EV.YN_ACHIEVE
		,		EV.EVAL_GRADE

		,		EV.SAL_GRADE
		,		EV.MON_GRADE
		,		EV.APY_GRADE

		FROM	점포_등급사정_지점					EV
				LEFT OUTER JOIN 점포마스터			BR	ON	EV.CD_BRANCH = BR.점포코드		--지점
				LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드	--지사
				LEFT OUTER JOIN 점포마스터			RG	ON	DV.직상점포코드 = RG.점포코드	--본부
				--LEFT OUTER JOIN	점포마스터			AC	ON	EV.CD_BRANCH = AC.CD_DEPT
				--select * from 점포마스터
				LEFT OUTER JOIN SY_HRCODE		S1	ON	S1.CL_CODE = 'IS21' AND DV.점포구분 = S1.CD_CODE		--AC.GB_COMPANY = S1.CD_CODE

		WHERE	EV.EVAL_YYYY = @평가년도
		AND		EV.[QUARTER] = @분기
		AND		DV.점포영업유무 = 'T'		--AC.YN_LEASEDISPLAY

		AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

		AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)

		AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)

		ORDER BY BR.순서1
		;
		
	END
	ELSE IF @탭 = '1'
	BEGIN
		--년간 점포평가
		SELECT	AA.EVAL_YYYY
		,		AA.CD_REGION
		,		REPLACE(AA.NM_REGION, '지역본부', '')	AS NM_REGION
		,		AA.CD_DIVISION
		,		AA.NM_DIVISION
		,		AA.CD_BRANCH
		,		AA.NM_BRANCH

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
				SELECT	EV.EVAL_YYYY
				,		RG.점포코드							AS CD_REGION
				,		RG.점포명							AS NM_REGION
				,		DV.점포코드							AS CD_DIVISION
				,		DV.점포명							AS NM_DIVISION
				,		EV.CD_BRANCH
				,		EV.NM_BRANCH

				,		CASE WHEN EV.[QUARTER] = '1' THEN EV.B_AVER ELSE 0 END B_QUARTER1
				,		CASE WHEN EV.[QUARTER] = '2' THEN EV.B_AVER ELSE 0 END B_QUARTER2
				,		CASE WHEN EV.[QUARTER] = '3' THEN EV.B_AVER ELSE 0 END B_QUARTER3
				,		CASE WHEN EV.[QUARTER] = '4' THEN EV.B_AVER ELSE 0 END B_QUARTER4

				,		CASE WHEN EV.[QUARTER] = '1' THEN EV.U_AVER ELSE 0 END U_QUARTER1
				,		CASE WHEN EV.[QUARTER] = '2' THEN EV.U_AVER ELSE 0 END U_QUARTER2
				,		CASE WHEN EV.[QUARTER] = '3' THEN EV.U_AVER ELSE 0 END U_QUARTER3
				,		CASE WHEN EV.[QUARTER] = '4' THEN EV.U_AVER ELSE 0 END U_QUARTER4

				,		CASE WHEN EV.[QUARTER] = '1' THEN EV.M_AVER ELSE 0 END M_QUARTER1
				,		CASE WHEN EV.[QUARTER] = '2' THEN EV.M_AVER ELSE 0 END M_QUARTER2
				,		CASE WHEN EV.[QUARTER] = '3' THEN EV.M_AVER ELSE 0 END M_QUARTER3
				,		CASE WHEN EV.[QUARTER] = '4' THEN EV.M_AVER ELSE 0 END M_QUARTER4

				,		CASE WHEN EV.[QUARTER] = '1' THEN EV.S_AVER ELSE 0 END S_QUARTER1
				,		CASE WHEN EV.[QUARTER] = '2' THEN EV.S_AVER ELSE 0 END S_QUARTER2
				,		CASE WHEN EV.[QUARTER] = '3' THEN EV.S_AVER ELSE 0 END S_QUARTER3
				,		CASE WHEN EV.[QUARTER] = '4' THEN EV.S_AVER ELSE 0 END S_QUARTER4

				,		CASE WHEN EV.[QUARTER] = '1' THEN EV.C_AVER ELSE 0 END C_QUARTER1
				,		CASE WHEN EV.[QUARTER] = '2' THEN EV.C_AVER ELSE 0 END C_QUARTER2
				,		CASE WHEN EV.[QUARTER] = '3' THEN EV.C_AVER ELSE 0 END C_QUARTER3
				,		CASE WHEN EV.[QUARTER] = '4' THEN EV.C_AVER ELSE 0 END C_QUARTER4

				,		CASE WHEN EV.[QUARTER] = '1' THEN EV.U_RATA ELSE 0 END R_QUARTER1
				,		CASE WHEN EV.[QUARTER] = '2' THEN EV.U_RATA ELSE 0 END R_QUARTER2
				,		CASE WHEN EV.[QUARTER] = '3' THEN EV.U_RATA ELSE 0 END R_QUARTER3
				,		CASE WHEN EV.[QUARTER] = '4' THEN EV.U_RATA ELSE 0 END R_QUARTER4

				,		CASE WHEN EV.[QUARTER] = '1' THEN EV.YN_ACHIEVE ELSE '' END Y_QUARTER1
				,		CASE WHEN EV.[QUARTER] = '2' THEN EV.YN_ACHIEVE ELSE '' END Y_QUARTER2
				,		CASE WHEN EV.[QUARTER] = '3' THEN EV.YN_ACHIEVE ELSE '' END Y_QUARTER3
				,		CASE WHEN EV.[QUARTER] = '4' THEN EV.YN_ACHIEVE ELSE '' END Y_QUARTER4

				,		CASE WHEN EV.[QUARTER] = '1' THEN EV.CUR_GRADE ELSE '' END GRADE1
				,		CASE WHEN EV.[QUARTER] = '2' THEN EV.CUR_GRADE ELSE '' END GRADE2
				,		CASE WHEN EV.[QUARTER] = '3' THEN EV.CUR_GRADE ELSE '' END GRADE3
				,		CASE WHEN EV.[QUARTER] = '4' THEN EV.CUR_GRADE ELSE '' END GRADE4

				FROM	점포_등급사정_지점					EV
						LEFT OUTER JOIN 점포마스터			BR	ON	EV.CD_BRANCH = BR.점포코드			--지점
						LEFT OUTER JOIN 점포마스터			DV	ON	BR.직상점포코드 = DV.점포코드		--지사
						LEFT OUTER JOIN 점포마스터			RG	ON	DV.직상점포코드 = RG.점포코드		--본부
						--LEFT OUTER JOIN	IS_ACCCOMPANY	AC	ON	EV.CD_BRANCH = AC.CD_DEPT

				WHERE	EV.EVAL_YYYY = @평가년도
				AND		DV.점포영업유무 = 'T'

				AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)

				AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)

				AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)
				)							AA
				LEFT OUTER JOIN 점포마스터		BB	ON	AA.CD_BRANCH = BB.점포코드

		GROUP BY AA.EVAL_YYYY, AA.CD_REGION, AA.NM_REGION, AA.CD_DIVISION, AA.NM_DIVISION, AA.CD_BRANCH, AA.NM_BRANCH, BB.순서1
		
		ORDER BY BB.순서1
		;
	END

END

