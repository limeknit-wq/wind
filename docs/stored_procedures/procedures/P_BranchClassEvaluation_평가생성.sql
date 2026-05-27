

CREATE PROCEDURE [dbo].[P_BranchClassEvaluation_평가생성]
/*========================================================*/
-- 작성일	:	2016.05.30
-- 작성자	:	BSPARK
-- 설명		:	점포등급사정평가(지점단위) - 자동생성
-- 변경이력	:	
-- EXEC P_BranchClassEvaluation_평가생성 '2015', '1', 'S','S','','ADMIN'
-- EXEC P_BranchClassEvaluation_평가생성 '2014', '2', 'S','S','','ADMIN'
-- EXEC P_BranchClassEvaluation_평가생성 '2014', '3', 'S','S','','ADMIN'
-- EXEC P_BranchClassEvaluation_평가생성 '2016', '3', 'S','S','S','ADMIN'
/*========================================================*/
 @EVAL_YYYY			AS	NVARCHAR(4)
,@QUARTER			AS	NVARCHAR(1)

,@RECEIVE_STS1		AS	NVARCHAR(1)		--첫번째월 정산 OR 접수
,@RECEIVE_STS2		AS	NVARCHAR(1)		--두번째월 정산 OR 접수
,@RECEIVE_STS3		AS	NVARCHAR(1)		--세번째월 정산 OR 접수

,@NO_REGIST			AS	NVARCHAR(10)
AS

DECLARE	@P1_MON			AS NVARCHAR(6)
,		@P2_MON			AS NVARCHAR(6)
,		@P3_MON			AS NVARCHAR(6)

,		@PM1_ENTRUSTDT	AS	NVARCHAR(8)
,		@PM2_ENTRUSTDT	AS	NVARCHAR(8)
,		@PM3_ENTRUSTDT	AS	NVARCHAR(8)
;

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON


	IF @QUARTER = '1'
		BEGIN
			SET @P1_MON = @EVAL_YYYY + '01'
			SET @P2_MON = @EVAL_YYYY + '02'
			SET @P3_MON = @EVAL_YYYY + '03'

			SET @PM1_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@EVAL_YYYY + '0201' AS DATETIME)), 112);
			SET @PM2_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@EVAL_YYYY + '0301' AS DATETIME)), 112);
			SET @PM3_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@EVAL_YYYY + '0401' AS DATETIME)), 112);
		END
	ELSE IF @QUARTER = '2'
		BEGIN
			SET @P1_MON = @EVAL_YYYY + '04'
			SET @P2_MON = @EVAL_YYYY + '05'
			SET @P3_MON = @EVAL_YYYY + '06'

			SET @PM1_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@EVAL_YYYY + '0501' AS DATETIME)), 112);
			SET @PM2_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@EVAL_YYYY + '0601' AS DATETIME)), 112);
			SET @PM3_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@EVAL_YYYY + '0701' AS DATETIME)), 112);
		END
	ELSE IF @QUARTER = '3'
		BEGIN
			SET @P1_MON = @EVAL_YYYY + '07'
			SET @P2_MON = @EVAL_YYYY + '08'
			SET @P3_MON = @EVAL_YYYY + '09'

			SET @PM1_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@EVAL_YYYY + '0801' AS DATETIME)), 112);
			SET @PM2_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@EVAL_YYYY + '0901' AS DATETIME)), 112);
			SET @PM3_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@EVAL_YYYY + '1001' AS DATETIME)), 112);
		END
	ELSE IF @QUARTER = '4'
		BEGIN
			SET @P1_MON = @EVAL_YYYY + '10'
			SET @P2_MON = @EVAL_YYYY + '11'
			SET @P3_MON = @EVAL_YYYY + '12'

			SET @PM1_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@EVAL_YYYY + '1101' AS DATETIME)), 112);
			SET @PM2_ENTRUSTDT = CONVERT(NVARCHAR(8), DATEADD(dd, -1, CAST(@EVAL_YYYY + '1201' AS DATETIME)), 112);
			SET @PM3_ENTRUSTDT = @EVAL_YYYY + '1231';
		END

	--기등록건 삭제
	DELETE
	FROM	점포_등급사정_지점
	WHERE	EVAL_YYYY = @EVAL_YYYY
	AND		[QUARTER] = @QUARTER
	--2015.06.29 임시(특정 지사만 재산출하는 경우)
	--AND		CD_BRANCH = 'A418000'
	;

	INSERT INTO	점포_등급사정_지점
	(	EVAL_YYYY
	,	[QUARTER]
	,	CD_BRANCH
	,	NM_BRANCH
	
	,	B_MON1
	,	B_MON2
	,	B_MON3
	,	B_AVER

	,	U_MON1
	,	U_MON2
	,	U_MON3
	,	U_AVER

	,	M_MON1
	,	M_MON2
	,	M_MON3
	,	M_AVER

	,	S_MON1
	,	S_MON2
	,	S_MON3
	,	S_AVER
	
	,	C_MON1
	,	C_MON2
	,	C_MON3
	,	C_AVER

	,	U_MOJI1
	,	U_YUJI1
	,	U_RAT1
	,	U_MOJI2
	,	U_YUJI2
	,	U_RAT2
	,	U_MOJI3
	,	U_YUJI3
	,	U_RAT3
	,	U_MOJITOT
	,	U_YUJITOT
	,	U_RATA

	,	N_CNT1
	,	N_CNT2
	,	N_CNT3
	,	N_CNTTOT

	,	B_CNT1
	,	B_CNT2
	,	B_CNT3
	,	B_CNTTOT
	,	BN_RATE
	
	,	CUR_GRADE
	,	EVAL_U
	,	EVAL_M
	,	EVAL_S
	,	EVAL_R	
	,	EVAL_SCORE
	,	YN_ACHIEVE
	,	EVAL_GRADE

	,	SALES_MON
	,	EVAL_MON
	,	SAL_GRADE
	,	MON_GRADE
	,	APY_GRADE

	,	NO_REGIST
	,	DT_REGIST
	,	NO_MODIFY
	,	DT_MODIFY
	)
	SELECT	@EVAL_YYYY
	,		@QUARTER
	,		AA.CD_DEPT
	,		AA.NM_DEPT
	
	,		AA.B_MON1	--재적
	,		AA.B_MON2
	,		AA.B_MON3
	,		ROUND(AA.B_AVER, 0)

	,		AA.U_MON1	--유실적
	,		AA.U_MON2
	,		AA.U_MON3
	,		ROUND(AA.U_AVER, 0)

	,		AA.M_MON1	--월P
	,		AA.M_MON2
	,		AA.M_MON3
	,		ROUND(AA.M_AVER, 0)
	
	,		AA.S_MON1	--수수료
	,		AA.S_MON2
	,		AA.S_MON3
	,		ROUND(AA.S_AVER, 0)

	,		0			--자동차
	,		0
	,		0
	,		0

	,		AA.U_MOJI1
	,		AA.U_YUJI1
	,		AA.U_RAT1	--13회유지율
	,		AA.U_MOJI2
	,		AA.U_YUJI2
	,		AA.U_RAT2
	,		AA.U_MOJI3
	,		AA.U_YUJI3
	,		AA.U_RAT3
	,		AA.U_MOJITOT
	,		AA.U_YUJITOT
	,		AA.U_RATA

	,		AA.M_CNT1	--신계약 건수
	,		AA.M_CNT2
	,		AA.M_CNT3
	,		AA.M_CNTTOT

	,		AA.BS_CNT1	--불완전판매
	,		AA.BS_CNT2
	,		AA.BS_CNT3
	,		AA.BS_CNTTOT
	,		AA.BN_RATE

	,		AA.GR_COMPANY
	,		AA.U_CNT
	,		AA.M_AMT
	,		AA.S_AMT
	,		AA.U_RAT
	,		AA.U_GRAD + AA.M_GRAD + AA.S_GRAD + AA.R_GRAD
	,		CASE WHEN (AA.U_GRAD + AA.M_GRAD + AA.S_GRAD + AA.R_GRAD) > 2 THEN 'T' ELSE 'F' END	AS RESULT
	,		''

	,		AA.SALES_MON
	,		AA.EVAL_MON
	,		CASE WHEN AA.EVAL_MON BETWEEN 0 AND 2 THEN ''	--AA.GR_COMPANY	2015.02.06 김인오 실장 및 서기열 차장 의견
			ELSE
					CASE
					WHEN DBO.FN_GET_BRANCHCLASS_VER1('K8', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K8'
					WHEN DBO.FN_GET_BRANCHCLASS_VER1('K7', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K7'
					WHEN DBO.FN_GET_BRANCHCLASS_VER1('K6', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K6'
					WHEN DBO.FN_GET_BRANCHCLASS_VER1('K5', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K5'
					WHEN DBO.FN_GET_BRANCHCLASS_VER1('K4', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K4'
					WHEN DBO.FN_GET_BRANCHCLASS_VER1('K3', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K3'
					ELSE 'K2'
					END
			END
	,		CASE
			WHEN AA.EVAL_MON BETWEEN 61 AND 9999 THEN 'K8'
			WHEN AA.EVAL_MON BETWEEN 49 AND 60 THEN 'K7'
			WHEN AA.EVAL_MON BETWEEN 25 AND 48 THEN 'K6'
			WHEN AA.EVAL_MON BETWEEN 1 AND 24 THEN ''
			ELSE ''
			END
	,		CASE
			WHEN	CASE WHEN AA.EVAL_MON BETWEEN 0 AND 2 THEN AA.GR_COMPANY
					ELSE
							CASE
							WHEN DBO.FN_GET_BRANCHCLASS_VER1('K8', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K8'
							WHEN DBO.FN_GET_BRANCHCLASS_VER1('K7', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K7'
							WHEN DBO.FN_GET_BRANCHCLASS_VER1('K6', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K6'
							WHEN DBO.FN_GET_BRANCHCLASS_VER1('K5', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K5'
							WHEN DBO.FN_GET_BRANCHCLASS_VER1('K4', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K4'
							WHEN DBO.FN_GET_BRANCHCLASS_VER1('K3', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K3'
							ELSE 'K2'
							END
					END
					>
					CASE
					WHEN AA.EVAL_MON BETWEEN 61 AND 9999 THEN 'K8'
					WHEN AA.EVAL_MON BETWEEN 49 AND 60 THEN 'K7'
					WHEN AA.EVAL_MON BETWEEN 25 AND 48 THEN 'K6'
					WHEN AA.EVAL_MON BETWEEN 1 AND 24 THEN ''
					ELSE ''
					END
			THEN	CASE WHEN AA.EVAL_MON BETWEEN 0 AND 2 THEN AA.GR_COMPANY
					ELSE
							CASE
							WHEN DBO.FN_GET_BRANCHCLASS_VER1('K8', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K8'
							WHEN DBO.FN_GET_BRANCHCLASS_VER1('K7', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K7'
							WHEN DBO.FN_GET_BRANCHCLASS_VER1('K6', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K6'
							WHEN DBO.FN_GET_BRANCHCLASS_VER1('K5', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K5'
							WHEN DBO.FN_GET_BRANCHCLASS_VER1('K4', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K4'
							WHEN DBO.FN_GET_BRANCHCLASS_VER1('K3', ROUND(AA.U_AVER, 0), ROUND(AA.M_AVER, 0), ROUND(AA.S_AVER, 0), CASE WHEN ROUND(AA.U_RATA, 0) = 0 THEN 100 ELSE ROUND(AA.U_RATA, 0) END, AA.BN_RATE) >= 3 THEN 'K3'
							ELSE 'K2'
							END
					END
			ELSE	CASE
					WHEN AA.EVAL_MON BETWEEN 61 AND 9999 THEN 'K8'
					WHEN AA.EVAL_MON BETWEEN 49 AND 60 THEN 'K7'
					WHEN AA.EVAL_MON BETWEEN 25 AND 48 THEN 'K6'
					WHEN AA.EVAL_MON BETWEEN 1 AND 24 THEN ''
					ELSE ''
					END
			END

	,		@NO_REGIST
	,		GETDATE()
	,		@NO_REGIST
	,		GETDATE()
	FROM	(
			SELECT	B1.CD_DEPT
			,		B1.NM_DEPT
			,		B1.GR_COMPANY
			
			,		B1.U_CNT
			,		B1.M_AMT
			,		B1.S_AMT
			,		B1.U_RAT

			,		ISNULL(B2.MON1, 0)									AS B_MON1	--재적
			,		ISNULL(B2.MON2, 0)									AS B_MON2
			,		ISNULL(B2.MON3, 0)									AS B_MON3
			,		ISNULL(B2.AVER, 0)									AS B_AVER

			,		ISNULL(B3.MON1, 0)									AS U_MON1	--유실적
			,		ISNULL(B3.MON2, 0)									AS U_MON2
			,		ISNULL(B3.MON3, 0)									AS U_MON3
			,		ISNULL(B3.AVER, 0)									AS U_AVER
			,		CASE WHEN B3.AVER >= B1.U_CNT THEN 1 ELSE 0 END		AS U_GRAD

			,		ISNULL(B4.MON1, 0)									AS M_MON1	--월P
			,		ISNULL(B4.MON2, 0)									AS M_MON2
			,		ISNULL(B4.MON3, 0)									AS M_MON3
			,		ISNULL(B4.AVER, 0)									AS M_AVER
			,		CASE WHEN B4.AVER >= B1.M_AMT THEN 1 ELSE 0 END		AS M_GRAD

			,		ISNULL(B5.MON1, 0)									AS S_MON1	--수수료
			,		ISNULL(B5.MON2, 0)									AS S_MON2
			,		ISNULL(B5.MON3, 0)									AS S_MON3
			,		ISNULL(B5.AVER, 0)									AS S_AVER
			,		CASE WHEN B5.AVER >= B1.S_AMT THEN 1 ELSE 0 END		AS S_GRAD
			--유지율
			,		ISNULL(B6.MOJI_AMOUNT, 0)							AS U_MOJI1
			,		ISNULL(B6.YUJI_AMOUNT, 0)							AS U_YUJI1
			,		ISNULL(B6.YUJI000_RAT, 0)							AS U_RAT1
			,		ISNULL(B7.MOJI_AMOUNT, 0)							AS U_MOJI2
			,		ISNULL(B7.YUJI_AMOUNT, 0)							AS U_YUJI2
			,		ISNULL(B7.YUJI000_RAT, 0)							AS U_RAT2
			,		ISNULL(B8.MOJI_AMOUNT, 0)							AS U_MOJI3
			,		ISNULL(B8.YUJI_AMOUNT, 0)							AS U_YUJI3
			,		ISNULL(B8.YUJI000_RAT, 0)							AS U_RAT3
			--,		CASE WHEN ISNULL(B6.YUJI000_RAT, 0) + ISNULL(B7.YUJI000_RAT, 0) + ISNULL(B8.YUJI000_RAT, 0) = 0 THEN 0
			--		ELSE
			--				(
			--				ISNULL(B6.YUJI000_RAT, 0)
			--			+	ISNULL(B7.YUJI000_RAT, 0)
			--			+	ISNULL(B8.YUJI000_RAT, 0)
			--				)
			--				/ 
			--				(
			--				CASE WHEN ISNULL(B6.YUJI000_RAT, 0) = 0 THEN 0 ELSE 1 END
			--			+	CASE WHEN ISNULL(B7.YUJI000_RAT, 0) = 0 THEN 0 ELSE 1 END
			--			+	CASE WHEN ISNULL(B8.YUJI000_RAT, 0) = 0 THEN 0 ELSE 1 END
			--				)
			--		END													AS U_RATA
			,		ISNULL(B9.MOJI_AMOUNT, 0)							AS U_MOJITOT
			,		ISNULL(B9.YUJI_AMOUNT, 0)							AS U_YUJITOT
			,		ISNULL(B9.YUJI000_RAT, 0)							AS U_RATA

			,		ISNULL(B4.CNT1, 0)									AS M_CNT1	--건수
			,		ISNULL(B4.CNT2, 0)									AS M_CNT2
			,		ISNULL(B4.CNT3, 0)									AS M_CNT3
			,		ISNULL(B4.CNTTOT, 0)								AS M_CNTTOT

			,		ISNULL(C1.B_CNT1, 0)								AS BS_CNT1	--건수
			,		ISNULL(C1.B_CNT2, 0)								AS BS_CNT2
			,		ISNULL(C1.B_CNT3, 0)								AS BS_CNT3
			,		ISNULL(C1.B_CNTTOT, 0)								AS BS_CNTTOT

			,		CASE WHEN ISNULL(B4.CNTTOT, 0) = 0
					THEN	0
					ELSE CASE WHEN ISNULL(C1.B_CNTTOT, 0) = 0
					THEN	0
					ELSE	FLOOR(((ISNULL(C1.B_CNTTOT, 0) * 1.0) / (ISNULL(B4.CNTTOT, 0) * 1.0) * 100) * 100) / 100
					END		END												AS BN_RATE
			
			,		1													AS R_GRAD

			,		B1.SALES_MON
			,		B1.EVAL_MON
			FROM	
					(
					--점포평가 대상
					SELECT	AC.CD_DEPT
					,		AC.NM_DEPT
					,		MAX(AC.SALES_MON)		AS SALES_MON
					,		MAX(AC.EVAL_MON)		AS EVAL_MON
					,		MAX(AC.GR_COMPANY)		AS GR_COMPANY
					,		MAX(AC.U_CNT)			AS U_CNT
					,		MAX(AC.M_AMT)			AS M_AMT
					,		MAX(AC.S_AMT)			AS S_AMT
					,		MAX(AC.U_RAT)			AS U_RAT
					FROM	(
							SELECT	AC.직상점포코드
							,		AC.점포코드			AS CD_DEPT
							,		AC.점포명			AS NM_DEPT
							,		AC.점포레벨
							,		GR_COMPANY	=	CASE WHEN ISNULL(AC.지사등급, '') = ''
													THEN 'K5'
													ELSE AC.지사등급
													END
							,		SALES_MON	=	CASE WHEN AC.직할여부 = 'T'
													THEN
															CASE WHEN ISDATE(AC.개설일자) = 1 
															THEN DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(AC.개설일자, 1, 4) + '-' + SUBSTRING(AC.개설일자, 5, 2) + '-' + SUBSTRING(AC.개설일자, 7, 2), 120)
																				, CASE @QUARTER
																					WHEN '1' THEN CONVERT(DATETIME, @EVAL_YYYY + '-03-01', 120)
																					WHEN '2' THEN CONVERT(DATETIME, @EVAL_YYYY + '-06-01', 120)
																					WHEN '3' THEN CONVERT(DATETIME, @EVAL_YYYY + '-09-01', 120)
																					WHEN '4' THEN CONVERT(DATETIME, @EVAL_YYYY + '-12-01', 120)
																					END
																				) + 1
															ELSE 0
															END

													ELSE	0
													END
							,		EVAL_MON	=	CASE WHEN AC.직할여부 = 'T'
													THEN
															CASE WHEN ISDATE(AC.개설일자) = 1 
															THEN DATEDIFF(MONTH	, CONVERT(DATETIME, SUBSTRING(AC.개설일자, 1, 4) + '-' + SUBSTRING(AC.개설일자, 5, 2) + '-' + SUBSTRING(AC.개설일자, 7, 2), 120)
																				, CASE @QUARTER
																					WHEN '1' THEN CONVERT(DATETIME, @EVAL_YYYY + '-03-01', 120)
																					WHEN '2' THEN CONVERT(DATETIME, @EVAL_YYYY + '-06-01', 120)
																					WHEN '3' THEN CONVERT(DATETIME, @EVAL_YYYY + '-09-01', 120)
																					WHEN '4' THEN CONVERT(DATETIME, @EVAL_YYYY + '-12-01', 120)
																					END
																				) + 1
															ELSE 0
															END

													ELSE	0
													END
													-
													CASE WHEN AC.직할여부 = 'T'
													THEN
															CASE WHEN ISDATE(AC.개설일자) = 1 AND AC.개설일자 < '20091201'
															THEN 29
															ELSE 0
															END
													ELSE	0
													END
											
							,		CAST(SY.STR_RELATION1 AS NUMERIC(18, 0))	AS U_CNT
							,		CAST(SY.STR_RELATION2 AS NUMERIC(18, 0))	AS M_AMT
							,		CAST(SY.STR_RELATION3 AS NUMERIC(18, 0))	AS S_AMT
							,		CAST(SY.STR_RELATION4 AS NUMERIC(10, 4))	AS U_RAT
							FROM	점포마스터					AC		--IS_ACCCOMPANY
									LEFT OUTER JOIN SY_HRCODE	SY	ON	SY.CL_CODE = 'IS163'
																	AND CASE WHEN ISNULL(AC.지사등급, '') = ''
																		THEN 'K2'
																		ELSE AC.지사등급
																		END = SY.CD_CODE
									--LEFT OUTER JOIN OG_DEPT		BR	ON	AC.CD_DEPT = BR.CD_DEPT
							WHERE	1=1
							AND		AC.점포영업유무 = 'T'
							)	AC
					GROUP BY AC.CD_DEPT, AC.NM_DEPT
					)	B1
					LEFT OUTER JOIN	(
									--재적
									SELECT	JJ.CD_DEPT
									,		ISNULL(SUM(JJ.MON1), 0)		AS MON1
									,		ISNULL(SUM(JJ.MON2), 0)		AS MON2
									,		ISNULL(SUM(JJ.MON3), 0)		AS MON3

									,		ROUND((ISNULL(SUM(JJ.MON1), 0)
												 + ISNULL(SUM(JJ.MON2), 0)
												 + ISNULL(SUM(JJ.MON3), 0)) / 3.0, 2)	AS AVER
									FROM	(
											SELECT	CASE WHEN M1.CD_DEPT IS NULL
													THEN	CASE WHEN M2.CD_DEPT IS NULL
															THEN	M3.CD_DEPT
															ELSE	M2.CD_DEPT
															END
													ELSE	M1.CD_DEPT
													END							AS CD_DEPT
											,		ISNULL(M1.CNT, 0)			AS MON1
											,		ISNULL(M2.CNT, 0)			AS MON2
											,		ISNULL(M3.CNT, 0)			AS MON3
											FROM	--원수사 등록 FP코드로 재적인 검색
													(
													SELECT	BR.점포코드					AS CD_DEPT
													,		COUNT(DISTINCT(J1.NO_EMP))	AS CNT
													FROM	DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL](@PM1_ENTRUSTDT)	J1
															LEFT OUTER JOIN 사원마스터									HU	ON	J1.NO_EMP = HU.사원코드
															LEFT OUTER JOIN 점포마스터										BR	ON	HU.점포코드 = BR.점포코드
													GROUP BY BR.점포코드
													)	M1
													FULL JOIN	(
																--재적인(최소 한개의 미해촉된 FP코드 등록된 사원)
																SELECT	BR.점포코드					AS CD_DEPT
																,		COUNT(DISTINCT(J1.NO_EMP))	AS CNT
																FROM	DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL](@PM2_ENTRUSTDT)	J1
																		LEFT OUTER JOIN 사원마스터									HU	ON	J1.NO_EMP = HU.사원코드
																		LEFT OUTER JOIN 점포마스터										BR	ON	HU.점포코드 = BR.점포코드
																GROUP BY BR.점포코드
																)	M2	ON	M1.CD_DEPT = M2.CD_DEPT
													FULL JOIN	(
																--재적인(최소 한개의 미해촉된 FP코드 등록된 사원)
																SELECT	BR.점포코드					AS CD_DEPT
																,		COUNT(DISTINCT(J1.NO_EMP))	AS CNT
																FROM	DBO.[UFN_GET_ENROLLMENT_WITH_사용인코드_ALL](@PM3_ENTRUSTDT)	J1
																		LEFT OUTER JOIN 사원마스터									HU	ON	J1.NO_EMP = HU.사원코드
																		LEFT OUTER JOIN 점포마스터										BR	ON	HU.점포코드 = BR.점포코드
																GROUP BY BR.점포코드
																)	M3	ON M1.CD_DEPT = M3.CD_DEPT
											)	JJ
									GROUP BY JJ.CD_DEPT
									)	B2	ON	B1.CD_DEPT = B2.CD_DEPT
					LEFT OUTER JOIN	(
									SELECT	UU.CD_DEPT
									,		ISNULL(SUM(UU.CNT1), 0)		AS MON1
									,		ISNULL(SUM(UU.CNT2), 0)		AS MON2
									,		ISNULL(SUM(UU.CNT3), 0)		AS MON3

									,		ROUND((ISNULL(SUM(UU.CNT1), 0)
												 + ISNULL(SUM(UU.CNT2), 0)
												 + ISNULL(SUM(UU.CNT3), 0)) / 3.0, 2)	AS AVER
									FROM	(								
											--유실적(장기+일반화재+자동차)
											SELECT	NR.CD_DEPT
											,		COUNT(DISTINCT(NR.NO_EMP))	AS CNT1
											,		0							AS CNT2
											,		0							AS CNT3
											FROM	(
													SELECT	BR.점포코드				AS CD_DEPT
													,		NR.모집인사원코드		AS NO_EMP
													FROM	계약_장기신계약업로드				NR	WITH (NOLOCK INDEX=계약_장기계약업로드_계약일자_보험사코드_증권번호)
															LEFT OUTER JOIN 계약마스터		OC	ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
															LEFT OUTER JOIN 사원마스터		XX  ON  NR.모집인사원코드 = XX.사원코드
															LEFT OUTER JOIN 점포마스터		BR	ON	XX.점포코드 = BR.점포코드
															--LEFT OUTER JOIN OG_DEPT				BR	ON	NR.CD_BRANCH_M = BR.CD_DEPT
													WHERE	1=1
													--AND		NR.CON_COMPANY = 'AAKG'
													--2015.02.09		접수/정산 사용자 선택
													AND		CASE WHEN @RECEIVE_STS1 = 'S' THEN NR.접수상태 ELSE '1' END
														=	CASE WHEN @RECEIVE_STS1 = 'S' THEN '접수' ELSE '1' END

													AND		LEFT(NR.계약일자, 6) = @P1_MON
													AND		CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
														=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END
													--2015.05.06
													UNION ALL
													--장기(유실적)
													SELECT	BR.점포코드				AS CD_DEPT
													,		NR.모집인사원코드		AS NO_EMP
													FROM	계약_일반계약업로드		NR	
															LEFT OUTER JOIN 사원마스터		XX  ON  NR.모집인사원코드 = XX.사원코드
															LEFT OUTER JOIN 점포마스터		BR	ON	XX.점포코드 = BR.점포코드
															--LEFT OUTER JOIN OG_DEPT		BR	ON	NR.CD_BRANCH_M = BR.CD_DEPT
													WHERE	1=1
													AND		NR.보종코드 = '일반'
													AND		LEFT(NR.영수일자, 6) = @P1_MON
													--2015.05.07
													UNION ALL
													--자동차(유실적)정산
													SELECT	BR.점포코드	AS CD_DEPT
													,		KP.계약관리자	AS NO_EMP 
													FROM	PAY_자동차			KP
															LEFT OUTER JOIN 점포마스터		BR	ON	KP.점포코드 = BR.점포코드
													WHERE	KP.업적년월 = @P1_MON
													AND		KP.계약상세정보 = '신규'
													)	NR
											GROUP BY NR.CD_DEPT

											UNION ALL
											--
											SELECT	NR.CD_DEPT
											,		0							AS CNT1
											,		COUNT(DISTINCT(NR.NO_EMP))	AS CNT2
											,		0							AS CNT3
											FROM	(
													SELECT	BR.점포코드				AS CD_DEPT
													,		NR.모집인사원코드		AS NO_EMP
													FROM	계약_장기신계약업로드				NR	WITH (NOLOCK INDEX=계약_장기계약업로드_계약일자_보험사코드_증권번호)
															LEFT OUTER JOIN 계약마스터	OC	ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
															LEFT OUTER JOIN 사원마스터		XX  ON  NR.모집인사원코드 = XX.사원코드
															LEFT OUTER JOIN 점포마스터		BR	ON	XX.점포코드 = BR.점포코드		--NR.CD_BRANCH_M = BR.점포코드
															--LEFT OUTER JOIN OG_DEPT				BR	ON	NR.CD_BRANCH_M = BR.CD_DEPT
													WHERE	1=1
													--AND		NR.CON_COMPANY = 'AAKG'
													--2015.02.09		접수/정산 사용자 선택
													AND		CASE WHEN @RECEIVE_STS1 = 'S' THEN NR.접수상태 ELSE '1' END
														=	CASE WHEN @RECEIVE_STS1 = 'S' THEN '접수' ELSE '1' END

													AND		LEFT(NR.계약일자, 6) = @P2_MON
													AND		CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
														=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END
													--2015.05.06
													UNION ALL
													--장기(유실적)
													SELECT	BR.점포코드		AS CD_DEPT
													,		NR.모집인사원코드		AS NO_EMP
													FROM	계약_일반계약업로드		NR	
															LEFT OUTER JOIN 사원마스터		XX  ON  NR.모집인사원코드 = XX.사원코드
															LEFT OUTER JOIN 점포마스터		BR	ON	XX.점포코드 = BR.점포코드		--NR.CD_BRANCH_M = BR.점포코드
															--LEFT OUTER JOIN OG_DEPT		BR	ON	NR.CD_BRANCH_M = BR.CD_DEPT
													WHERE	1=1
													AND		NR.보종코드 = '일반'
													AND		LEFT(NR.영수일자, 6) = @P2_MON
													--2015.05.07
													UNION ALL
													--자동차(유실적)정산
													SELECT	BR.점포코드	AS CD_DEPT
													,		KP.계약관리자	AS NO_EMP 
													FROM	PAY_자동차			KP
															LEFT OUTER JOIN 점포마스터		BR	ON	KP.점포코드 = BR.점포코드
															LEFT OUTER JOIN 점포마스터		DV	ON	BR.직상점포코드 = DV.점포코드
															--LEFT OUTER JOIN OG_DEPT		BR	ON	KP.CD_BRANCH_O = BR.CD_DEPT
													WHERE	KP.업적년월 = @P2_MON
													AND		KP.계약상세정보 = '신규'
													)	NR
											GROUP BY NR.CD_DEPT

											UNION ALL
											--
											SELECT	NR.점포코드					AS CD_DEPT
											,		0							AS CNT1
											,		0							AS CNT2
											,		COUNT(DISTINCT(NR.사원코드))	AS CNT3
											FROM	(
													SELECT	BR.점포코드
													,		NR.모집인사원코드		AS 사원코드
													FROM	계약_장기신계약업로드				NR	WITH (NOLOCK INDEX=계약_장기계약업로드_계약일자_보험사코드_증권번호)
															LEFT OUTER JOIN 계약마스터	OC	ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
															LEFT OUTER JOIN 사원마스터		XX  ON  NR.모집인사원코드 = XX.사원코드
															LEFT OUTER JOIN 점포마스터		BR	ON	XX.점포코드 = BR.점포코드		--NR.CD_BRANCH_M = BR.점포코드
															--LEFT OUTER JOIN OG_DEPT		BR	ON	NR.CD_BRANCH_M = BR.CD_DEPT
													WHERE	1=1
													--AND		NR.CON_COMPANY = 'AAKG'
													--2015.02.09		접수/정산 사용자 선택
													AND		CASE WHEN @RECEIVE_STS1 = 'S' THEN NR.접수상태 ELSE '1' END
														=	CASE WHEN @RECEIVE_STS1 = 'S' THEN '접수' ELSE '1' END

													AND		LEFT(NR.계약일자, 6) = @P3_MON
													AND		CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
														=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END
													--2015.05.06
													UNION ALL
													--장기(유실적)
													SELECT	BR.점포코드				AS CD_DEPT
													,		NR.모집인사원코드		AS NO_EMP
													FROM	계약_일반계약업로드		NR	
															LEFT OUTER JOIN 사원마스터		XX  ON  NR.모집인사원코드 = XX.사원코드
															LEFT OUTER JOIN 점포마스터		BR	ON	XX.점포코드 = BR.점포코드		--NR.CD_BRANCH_M = BR.점포코드
															--LEFT OUTER JOIN OG_DEPT		BR	ON	NR.CD_BRANCH_M = BR.CD_DEPT
													WHERE	1=1
													AND		NR.보종코드 = '일반'
													AND		LEFT(NR.영수일자, 6) = @P3_MON
													--2015.05.07
													UNION ALL
													--자동차(유실적)정산
													SELECT	BR.점포코드	AS CD_DEPT
													,		KP.계약관리자	AS NO_EMP 
													FROM	PAY_자동차			KP
															LEFT OUTER JOIN 점포마스터		BR	ON	KP.점포코드 = BR.점포코드
															LEFT OUTER JOIN 점포마스터		DV	ON	BR.직상점포코드 = DV.점포코드
															--LEFT OUTER JOIN OG_DEPT		BR	ON	KP.CD_BRANCH_O = BR.CD_DEPT
													WHERE	KP.업적년월 = @P3_MON
													AND		KP.계약상세정보 = '신규'
													)	NR
											GROUP BY NR.점포코드
											)	UU
									GROUP BY UU.CD_DEPT
									)	B3	ON	B1.CD_DEPT = B3.CD_DEPT
					LEFT OUTER JOIN	(
									--신계약건수 및 월납P
									SELECT	NR.CD_DEPT

									,		ISNULL(SUM(NR.CNT1), 0)		AS CNT1
									,		ISNULL(SUM(NR.CNT2), 0)		AS CNT2
									,		ISNULL(SUM(NR.CNT3), 0)		AS CNT3
									,		ISNULL(SUM(NR.CNT1), 0)
										+	ISNULL(SUM(NR.CNT2), 0)
										+	ISNULL(SUM(NR.CNT3), 0)		AS CNTTOT

									,		ISNULL(SUM(NR.MON1), 0)		AS MON1
									,		ISNULL(SUM(NR.MON2), 0)		AS MON2
									,		ISNULL(SUM(NR.MON3), 0)		AS MON3

									,		ROUND(
													(ISNULL(SUM(NR.MON1), 0) + ISNULL(SUM(NR.MON2), 0) + ISNULL(SUM(NR.MON3), 0))
												/	(ISNULL(SUM(NR.SAL1), 0) + ISNULL(SUM(NR.SAL2), 0) + ISNULL(SUM(NR.SAL3), 0))
												 , 2)					AS AVER
									FROM	(
											--장기
											SELECT	BR.점포코드		AS CD_DEPT

											,		SUM(CASE WHEN	CASE WHEN @RECEIVE_STS1 = 'S' THEN NR.접수상태 ELSE '1' END
																=	CASE WHEN @RECEIVE_STS1 = 'S' THEN '접수' ELSE '1' END
																	AND LEFT(NR.계약일자, 6) = @P1_MON AND OC.납입주기 = '월납' THEN 1 ELSE 0 END)	AS CNT1
											,		SUM(CASE WHEN	CASE WHEN @RECEIVE_STS2 = 'S' THEN NR.접수상태 ELSE '1' END
																=	CASE WHEN @RECEIVE_STS2 = 'S' THEN '접수' ELSE '1' END
																	AND LEFT(NR.계약일자, 6) = @P2_MON AND OC.납입주기 = '월납' THEN 1 ELSE 0 END)	AS CNT2
											,		SUM(CASE WHEN	CASE WHEN @RECEIVE_STS3 = 'S' THEN NR.접수상태 ELSE '1' END
																=	CASE WHEN @RECEIVE_STS3 = 'S' THEN '접수' ELSE '1' END
																	AND LEFT(NR.계약일자, 6) = @P3_MON AND OC.납입주기 = '월납' THEN 1 ELSE 0 END)	AS CNT3

											,		SUM(CASE WHEN	CASE WHEN @RECEIVE_STS1 = 'S' THEN NR.접수상태 ELSE '1' END
																=	CASE WHEN @RECEIVE_STS1 = 'S' THEN '접수' ELSE '1' END
																	AND LEFT(NR.계약일자, 6) = @P1_MON AND OC.납입주기 = '월납' THEN ISNULL(NR.월납P, 0) ELSE 0 END)	AS MON1
											,		SUM(CASE WHEN	CASE WHEN @RECEIVE_STS2 = 'S' THEN NR.접수상태 ELSE '1' END
																=	CASE WHEN @RECEIVE_STS2 = 'S' THEN '접수' ELSE '1' END
																	AND LEFT(NR.계약일자, 6) = @P2_MON AND OC.납입주기 = '월납' THEN ISNULL(NR.월납P, 0) ELSE 0 END)	AS MON2
											,		SUM(CASE WHEN	CASE WHEN @RECEIVE_STS3 = 'S' THEN NR.접수상태 ELSE '1' END
																=	CASE WHEN @RECEIVE_STS3 = 'S' THEN '접수' ELSE '1' END
																	AND LEFT(NR.계약일자, 6) = @P3_MON AND OC.납입주기 = '월납' THEN ISNULL(NR.월납P, 0) ELSE 0 END)	AS MON3

											,		MAX(CASE WHEN	CASE WHEN @RECEIVE_STS1 = 'S' THEN NR.접수상태 ELSE '1' END
																=	CASE WHEN @RECEIVE_STS1 = 'S' THEN '접수' ELSE '1' END
																	AND LEFT(NR.계약일자, 6) = @P1_MON AND OC.납입주기 = '월납' THEN 1 ELSE 0 END)								AS SAL1
											,		MAX(CASE WHEN	CASE WHEN @RECEIVE_STS2 = 'S' THEN NR.접수상태 ELSE '1' END
																=	CASE WHEN @RECEIVE_STS2 = 'S' THEN '접수' ELSE '1' END
																	AND LEFT(NR.계약일자, 6) = @P2_MON AND OC.납입주기 = '월납' THEN 1 ELSE 0 END)								AS SAL2
											,		MAX(CASE WHEN	CASE WHEN @RECEIVE_STS3 = 'S' THEN NR.접수상태 ELSE '1' END
																=	CASE WHEN @RECEIVE_STS3 = 'S' THEN '접수' ELSE '1' END
																	AND LEFT(NR.계약일자, 6) = @P3_MON AND OC.납입주기 = '월납' THEN 1 ELSE 0 END)								AS SAL3

											FROM	계약_장기신계약업로드				NR	WITH (NOLOCK INDEX=계약_장기계약업로드_계약일자_보험사코드_증권번호)
													LEFT OUTER JOIN 계약마스터	OC	WITH(NOLOCK)	ON	NR.보험사코드 = OC.보험사코드 AND NR.증권번호 = OC.증권번호
													LEFT OUTER JOIN 사원마스터		XX	WITH(NOLOCK)	ON	NR.모집인사원코드 = XX.사원코드
													LEFT OUTER JOIN 점포마스터		BR	WITH(NOLOCK)	ON	XX.점포코드 = BR.점포코드		--NR.CD_BRANCH_M = BR.점포코드
													--LEFT OUTER JOIN OG_DEPT				BR	WITH(NOLOCK)	ON	NR.CD_BRANCH_M = BR.CD_DEPT

											WHERE	1=1
											AND		NR.계약일자 BETWEEN @P1_MON + '01' AND @PM3_ENTRUSTDT
											--AND		NR.CON_COMPANY = 'AAKG'
											--2015.02.09
											AND		OC.납입주기 = '월납'

											AND		CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '0' ELSE '1' END
												=	CASE WHEN LEFT(NR.보험사코드, 4) = 'ISR2' AND OC.보종코드 = '일반' THEN '1' ELSE '1' END
											
											GROUP BY BR.점포코드
											--자동차
											UNION ALL
											SELECT	BR.점포코드			AS CD_DEPT

											,		COUNT(DISTINCT CASE WHEN LEFT(CC.업적년월, 6) = @P1_MON THEN 증권번호 ELSE NULL END)	AS CNT1
											,		COUNT(DISTINCT CASE WHEN LEFT(CC.업적년월, 6) = @P2_MON THEN 증권번호 ELSE NULL END)	AS CNT2
											,		COUNT(DISTINCT CASE WHEN LEFT(CC.업적년월, 6) = @P3_MON THEN 증권번호 ELSE NULL END)	AS CNT3

											--,		SUM(CASE WHEN LEFT(CC.ACCYYMM, 6) = @P1_MON THEN T01_F10 ELSE 0 END)				AS MON1
											--,		SUM(CASE WHEN LEFT(CC.ACCYYMM, 6) = @P2_MON THEN T01_F10 ELSE 0 END)				AS MON2
											--,		SUM(CASE WHEN LEFT(CC.ACCYYMM, 6) = @P3_MON THEN T01_F10 ELSE 0 END)				AS MON3
											,		0																					AS MON1
											,		0																					AS MON2
											,		0																					AS MON3

											,		0																					AS SAL1
											,		0																					AS SAL2
											,		0																					AS SAL3

											FROM	PAY_자동차					CC	WITH(NOLOCK)	
													LEFT OUTER JOIN 점포마스터				BR	WITH(NOLOCK)	ON	CC.점포코드 = BR.점포코드

											WHERE	CC.업적년월 BETWEEN @P1_MON AND @P3_MON
											--AND		T01_F09 BETWEEN @CUR_MON_S AND @CUR_MON_E
											AND		CC.계약상세정보 = '신규'
											GROUP BY BR.점포코드
											)	NR
									GROUP BY NR.CD_DEPT
									)	B4	ON	B1.CD_DEPT = B4.CD_DEPT
					LEFT OUTER JOIN	(
									--불완전판매
									SELECT	BS.CD_DEPT

									,		ISNULL(SUM(BS.B_CNT1), 0)		AS B_CNT1
									,		ISNULL(SUM(BS.B_CNT2), 0)		AS B_CNT2
									,		ISNULL(SUM(BS.B_CNT3), 0)		AS B_CNT3
									,		ISNULL(SUM(BS.B_CNT1), 0)
										+	ISNULL(SUM(BS.B_CNT2), 0)
										+	ISNULL(SUM(BS.B_CNT3), 0)		AS B_CNTTOT
									
									FROM	(
											SELECT	BR.점포코드			AS CD_DEPT

											,		SUM(CASE WHEN LEFT(BS.소멸해지일자, 6) = @P1_MON THEN 1 ELSE 0 END)	AS B_CNT1
											,		SUM(CASE WHEN LEFT(BS.소멸해지일자, 6) = @P2_MON THEN 1 ELSE 0 END)	AS B_CNT2
											,		SUM(CASE WHEN LEFT(BS.소멸해지일자, 6) = @P3_MON THEN 1 ELSE 0 END)	AS B_CNT3

											FROM	불완전판매_ROWDATA				BS	
													LEFT OUTER JOIN 계약마스터		OC	ON	BS.보험사코드 = OC.보험사코드 AND BS.증권번호 = OC.증권번호
													LEFT OUTER JOIN 점포마스터		BR	ON	BS.소속지점코드_수금인 = BR.점포코드

											WHERE	BS.소멸해지일자 BETWEEN @P1_MON + '01' AND @PM3_ENTRUSTDT
											AND		BS.해지사유_IS152 <> '청약철회'
											GROUP BY BR.점포코드
											)	BS
									GROUP BY BS.CD_DEPT
									)	C1	ON	B1.CD_DEPT = C1.CD_DEPT
					LEFT OUTER JOIN	(
									--총수수료
									SELECT	C.점포코드		AS CD_DEPT

									,		SUM(CASE WHEN LEFT(A.ACCYYMM, 6) = @P1_MON THEN ISNULL(A.PAYTOTAL, 0) ELSE 0 END)	AS MON1
									,		SUM(CASE WHEN LEFT(A.ACCYYMM, 6) = @P2_MON THEN ISNULL(A.PAYTOTAL, 0) ELSE 0 END)	AS MON2
									,		SUM(CASE WHEN LEFT(A.ACCYYMM, 6) = @P3_MON THEN ISNULL(A.PAYTOTAL, 0) ELSE 0 END)	AS MON3
									
									,		ROUND(SUM(CASE WHEN LEFT(A.ACCYYMM, 6) IN (@P1_MON, @P2_MON, @P3_MON) THEN ISNULL(A.PAYTOTAL, 0) ELSE 0 END) / 3.0, 0)	AS AVER

									FROM	IS_INCOMETOTAL					A
											LEFT OUTER JOIN 점포마스터		B	ON	A.CD_COMPANY = B.점포코드
											LEFT OUTER JOIN 점포마스터		C	ON	B.직상점포코드 = C.점포코드

									WHERE	A.ACCYYMM BETWEEN @P1_MON AND @P3_MON
									--AND		A.CD_COMPANY NOT IN ('AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
									GROUP BY C.점포코드
									)	B5	ON	B1.CD_DEPT = B5.CD_DEPT
					LEFT OUTER JOIN	(
									--13회차 유지율
									SELECT	BR.점포코드						AS CD_BRANCH
									,		SUM(CT.성립료전체)				AS MOJI_AMOUNT
									,		SUM(CT.유지료전체)				AS YUJI_AMOUNT
									,		CASE WHEN SUM(CT.유지료전체) > SUM(CT.성립료전체)
											THEN	100
											ELSE	CASE WHEN ISNULL(SUM(CT.성립료전체), 0) = 0 
													THEN 0 
													--ELSE ROUND((SUM(CT.YUJI_AMOUNT) / SUM(CT.MOJI_AMOUNT)) * 100, 4)
													--2015.11.12 절사처리(김인오 실장)
													ELSE FLOOR((SUM(CT.유지료전체) / SUM(CT.성립료전체)) * 100)
													END
											END								AS YUJI000_RAT
		
									FROM	계약마스터_일자별유지내역	CT
											LEFT OUTER JOIN 사원마스터		HU	ON	CT.사원코드 = HU.사원코드
											LEFT OUTER JOIN 점포마스터		BR	ON	HU.점포코드 = BR.점포코드

									WHERE	CT.기준년월 = @P1_MON
									AND		CT.당월연체구분 = 'B'		--연체기준
									AND		CT.보험료금액구분 = 'A'		--월납P
									--AND		CT.PAIDTIMES = 13
									--2015.04.29 서기열차장
									AND		CT.유지회차 BETWEEN 2 AND 13
									GROUP BY BR.점포코드
									)	B6	ON	B1.CD_DEPT = B6.CD_BRANCH
					LEFT OUTER JOIN	(
									--13회차 유지율
									SELECT	BR.점포코드						AS CD_BRANCH
									,		SUM(CT.성립료전체)				AS MOJI_AMOUNT
									,		SUM(CT.유지료전체)				AS YUJI_AMOUNT
									,		CASE WHEN SUM(CT.유지료전체) > SUM(CT.성립료전체)
											THEN	100
											ELSE	CASE WHEN ISNULL(SUM(CT.성립료전체), 0) = 0 
													THEN 0 
													--ELSE ROUND((SUM(CT.YUJI_AMOUNT) / SUM(CT.MOJI_AMOUNT)) * 100, 4)
													--2015.11.12 절사처리
													ELSE FLOOR((SUM(CT.유지료전체) / SUM(CT.성립료전체)) * 100)
													END
											END								AS YUJI000_RAT
		
									FROM	계약마스터_일자별유지내역					CT
											LEFT OUTER JOIN 사원마스터		HU	ON	CT.사원코드 = HU.사원코드
											LEFT OUTER JOIN 점포마스터		BR	ON	HU.점포코드 = BR.점포코드

									WHERE	CT.기준년월 = @P2_MON
									AND		CT.당월연체구분 = 'B'		--연체기준
									AND		CT.보험료금액구분 = 'A'	--월납P
									--AND		CT.PAIDTIMES = 13
									--2015.04.29 서기열차장
									AND		CT.유지회차 BETWEEN 2 AND 13
									GROUP BY BR.점포코드
									)	B7	ON	B1.CD_DEPT = B7.CD_BRANCH
					LEFT OUTER JOIN	(
									--13회차 유지율
									SELECT	BR.점포코드						AS CD_BRANCH
									,		SUM(CT.성립료전체)				AS MOJI_AMOUNT
									,		SUM(CT.유지료전체)				AS YUJI_AMOUNT
									,		CASE WHEN SUM(CT.유지료전체) > SUM(CT.성립료전체)
											THEN	100
											ELSE	CASE WHEN ISNULL(SUM(CT.성립료전체), 0) = 0 
													THEN 0 
													--ELSE ROUND((SUM(CT.YUJI_AMOUNT) / SUM(CT.MOJI_AMOUNT)) * 100, 4)
													--2015.11.12 절사처리
													ELSE FLOOR((SUM(CT.유지료전체) / SUM(CT.성립료전체)) * 100)
													END
											END								AS YUJI000_RAT
		
									FROM	계약마스터_일자별유지내역	CT
											LEFT OUTER JOIN 사원마스터		HU	ON	CT.사원코드 = HU.사원코드
											LEFT OUTER JOIN 점포마스터		BR	ON	HU.점포코드 = BR.점포코드

									WHERE	CT.기준년월 = @P3_MON
									AND		CT.당월연체구분 = 'B'		--연체기준
									AND		CT.보험료금액구분 = 'A'	--월납P
									--AND		CT.PAIDTIMES = 13
									--2015.04.29 서기열차장
									AND		CT.유지회차 BETWEEN 2 AND 13
									GROUP BY BR.점포코드
									)	B8	ON	B1.CD_DEPT = B8.CD_BRANCH
					LEFT OUTER JOIN	(
									--3개월간 13회차 유지율
									SELECT	BR.점포코드						AS CD_BRANCH
									,		SUM(CT.성립료전체)				AS MOJI_AMOUNT
									,		SUM(CT.유지료전체)				AS YUJI_AMOUNT
									,		CASE WHEN SUM(CT.유지료전체) > SUM(CT.성립료전체)
											THEN	100
											ELSE	CASE WHEN ISNULL(SUM(CT.성립료전체), 0) = 0 
													THEN 0 
													--ELSE ROUND((SUM(CT.YUJI_AMOUNT) / SUM(CT.MOJI_AMOUNT)) * 100, 4)
													--2015.11.12 절사처리
													ELSE FLOOR((SUM(CT.유지료전체) / SUM(CT.성립료전체)) * 100)
													END
											END								AS YUJI000_RAT
		
									FROM	계약마스터_일자별유지내역					CT
											LEFT OUTER JOIN 사원마스터		HU	ON	CT.사원코드 = HU.사원코드
											LEFT OUTER JOIN 점포마스터		BR	ON	HU.점포코드 = BR.점포코드

									WHERE	CT.기준년월 BETWEEN @P1_MON AND @P3_MON
									AND		CT.당월연체구분 = 'B'		--연체기준
									AND		CT.보험료금액구분 = 'A'	--월납P
									--AND		CT.PAIDTIMES = 13
									--2015.04.29 서기열차장
									AND		CT.유지회차 BETWEEN 2 AND 13
									GROUP BY BR.점포코드
									)	B9	ON	B1.CD_DEPT = B9.CD_BRANCH

			)	AA
	WHERE	1=1
	--AND		BB.CD_COMPANY NOT IN (SELECT CD_COMPANY FROM dbo.UFN_GET_DEPT_TO_COMPANY('A000101'))
	--AND		BB.YN_USE = 'T'
	--AND		BB.YN_LEASEDISPLAY = 'T'
	--AND		BB.CD_COMPANY NOT IN ('AAKH','ECTA','ECTB','ECTC','ECTD','ECTE')
	--AND		BB.YN_BS = 'T'
	AND		LEFT(AA.CD_DEPT, 3) NOT IN ('0000000001', '0000000002', '0000000003', '0000000004', '0000000005', '0000000006', '0000000007', '0000000008', '0000000009', '0000000010', '0000000215', '0000000216', '0000000217', '0000000218', '0000000262', '0000000263', '0000000264', '0000000265', '0000000266', '0000000267', '0000000268', '0000000269', '0000000270', '0000000271', '0000000272', '0000000273', '0000000274', '0000000275', '0000000276', '0000000277', '0000000278', '0000000279', '0000000280', '0000000281')			--NOT IN ('A00')	'AAAA(A000001회사전체),	AAKG(A000101KGA에셋(본사)), AAKH(A001221자동차센타)
	--2015.06.29 임시(특정 지사만 재산출하는 경우)
	--AND		AA.CD_DEPT = 'A418000'
	
	ORDER BY AA.CD_DEPT
	;
	
END

