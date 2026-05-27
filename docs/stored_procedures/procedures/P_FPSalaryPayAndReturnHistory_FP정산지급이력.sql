-- =============================================
-- Author:		S.H.J
-- Create date: 2016.08.05
-- Description:	FP정산 지급이력(전체)

-- EXEC P_FPSalaryPayAndReturnHistory_FP정산지급이력 '201014' 
-- =============================================
CREATE PROCEDURE [dbo].[P_FPSalaryPayAndReturnHistory_FP정산지급이력]
@사원코드			AS NVARCHAR(10)

AS
BEGIN

	SET NOCOUNT ON;


	-- 0. 집계성 테이블 =================================================================================================================
	CREATE TABLE #tmp_임시집계(
	업적년월		VARCHAR(6),
	지점			VARCHAR(10),

	사원코드		VARCHAR(10),
	사원명			VARCHAR(30),

	보험사코드		VARCHAR(10),
	보험사명		VARCHAR(50),

	증권번호		VARCHAR(20),
	계약일자		VARCHAR(8),
	최종월도		VARCHAR(6),
	납입회차		INT,
	
	계약자명		VARCHAR(50),
	
	보험료			numeric(18,0),
	수수료			numeric(18,0),
	성과수수료		numeric(18,0),
	환수수수료		numeric(18,0),
	총수수료		numeric(18,0),

	)
	-- 0. 끝 ============================================================================================================================

	
	-- 0. 기초자료 테이블 ===============================================================================================================
	SELECT * INTO #tmp_기초자료 FROM(

	--모집/성과수수료(건별)/선지급수수료(건별)
	SELECT	PD.ACCYYMM
	,		PD.CD_BRANCH
	,		PD.NO_EMP
	,		PD.NM_KORNAME
	,		PD.ACCITEMCODE
	,		S3.NM_CODE			AS ACCITEMNAME

	,		PD.ISRCORPCD		AS ISRCORPCD
	,		SY.NM_CODE			AS ISRCORPNM
	,		PD.CONTACTNO
	,		PD.PAIDTIMES
	,		PD.NEXT_TIMES
	,		OC.최종납입월도		
	,		S2.NM_CODE			AS CONTRACT_ST
	,		OC.계약자명
	,		OC.계약일자

	,		PD.MON_PREMIUM
	,		PD.PAY_CHARGE		AS PAY_CHARGE
	,		0					AS OR_PREMIUM	--성과수수료(건별) 표현
	
	,		1					AS REC_COUNT
	,		PD.ADT_PREMIUM		AS ADT_PREMIUM
	/*,		PD.K_RATE			AS K_RATE
	,		PD.A_RATE			AS A_RATE
	,		PD.K_PREMIUM		AS K_PREMIUM
	,		PD.INSUR_AND_CAR	AS BIGO*/
	
	,		1					AS NO_SORT2
	,		SY.NO_SORT			AS NO_SORT3
	
	FROM	FAV5_PREMIUM_EACHDATA_RESULT		PD	WITH(NOLOCK)	
			LEFT OUTER JOIN 계약마스터			OC	WITH(NOLOCK)	ON	PD.ISRCORPCD = OC.보험사코드 AND PD.CONTACTNO = OC.증권번호

			LEFT OUTER JOIN SY_HRCODE			SY	WITH(NOLOCK)	ON	SY.CL_CODE = 'IS01' AND PD.ISRCORPCD = SY.CD_CODE
			LEFT OUTER JOIN SY_HRCODE			S2	WITH(NOLOCK)	ON	S2.CL_CODE = 'IS75' AND PD.CONTRACT_ST = S2.CD_CODE
			LEFT OUTER JOIN SY_HRCODE			S3	WITH(NOLOCK)	ON	S3.CL_CODE = 'IS71' AND PD.ACCITEMCODE = S3.CD_CODE

	WHERE	PD.ACCITEMCODE IN ('F0101','F0104','F0105')
	AND		PD.NO_EMP = @사원코드
	AND		PD.YN_TARGET = 'T'
	
	UNION ALL
	--계약관리
				SELECT	PD.ACCYYMM
				,		PD.CD_BRANCH
				,		PD.NO_EMP
				,		PD.NM_KORNAME
				,		PD.ACCITEMCODE
				,		S3.NM_CODE			AS ACCITEMNAME

				,		PD.ISRCORPCD		AS ISRCORPCD
				,		SY.NM_CODE			AS ISRCORPNM
				,		PD.CONTACTNO
				,		PD.PAIDTIMES
				,		PD.NEXT_TIMES
				,		OC.최종납입월도	
				,		S2.NM_CODE			AS CONTRACT_ST
				,		OC.계약자명
				,		OC.계약일자

				,		PD.MON_PREMIUM
				,		PD.PAY_CHARGE		AS PAY_CHARGE
				,		0					AS OR_PREMIUM

				,		1					AS REC_COUNT
				,		PD.ADT_PREMIUM		AS ADT_PREMIUM
				/*,		PD.K_RATE			AS K_RATE
				,		PD.A_RATE			AS A_RATE
				,		PD.K_PREMIUM		AS K_PREMIUM
				,		PD.INSUR_AND_CAR	AS BIGO*/
				
				,		4					AS NO_SORT2
				,		SY.NO_SORT			AS NO_SORT3
				
				FROM	FAV5_PREMIUM_EACHDATA_RESULT		PD	WITH(NOLOCK)	--WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)	
						LEFT OUTER JOIN 계약마스터			OC	WITH(NOLOCK)	ON	PD.ISRCORPCD = OC.보험사코드 AND PD.CONTACTNO = OC.증권번호

						LEFT OUTER JOIN SY_HRCODE			SY	WITH(NOLOCK)	ON	SY.CL_CODE = 'IS01' AND PD.ISRCORPCD = SY.CD_CODE
						LEFT OUTER JOIN SY_HRCODE			S2	WITH(NOLOCK)	ON	S2.CL_CODE = 'IS75' AND PD.CONTRACT_ST = S2.CD_CODE
						LEFT OUTER JOIN SY_HRCODE			S3	WITH(NOLOCK)	ON	S3.CL_CODE = 'IS71' AND PD.ACCITEMCODE = S3.CD_CODE

				WHERE	PD.ACCITEMCODE IN ('F0102','F0103')
				AND		PD.NO_EMP = @사원코드
				AND		PD.YN_TARGET = 'T'
	UNION ALL
	--화재/일반
				SELECT	PD.ACCYYMM
				,		PD.CD_BRANCH
				,		PD.NO_EMP
				,		PD.NM_KORNAME
				,		PD.ACCITEMCODE
				,		S3.NM_CODE			AS ACCITEMNAME

				,		PD.ISRCORPCD		AS ISRCORPCD
				,		SY.NM_CODE			AS ISRCORPNM
				,		PD.CONTACTNO
				,		PD.PAIDTIMES
				,		PD.NEXT_TIMES
				,		OC.최종납입월도	
				,		S2.NM_CODE			AS CONTRACT_ST
				,		OC.계약자명
				,		OC.계약일자

				,		PD.MON_PREMIUM
				,		PD.PAY_CHARGE		AS PAY_CHARGE
				,		0					AS OR_PREMIUM

				,		1					AS REC_COUNT
				,		PD.ADT_PREMIUM		AS ADT_PREMIUM
				/*,		PD.K_RATE			AS K_RATE
				,		PD.A_RATE			AS A_RATE
				,		PD.K_PREMIUM		AS K_PREMIUM
				,		PD.INSUR_AND_CAR	AS BIGO*/
				
				,		5					AS NO_SORT2
				,		SY.NO_SORT			AS NO_SORT3

				FROM	FAV5_PREMIUM_EACHDATA_RESULT		PD	WITH(NOLOCK)	--WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)	
						LEFT OUTER JOIN 계약마스터			OC	WITH(NOLOCK)	ON	PD.ISRCORPCD = OC.보험사코드 AND PD.CONTACTNO = OC.증권번호

						LEFT OUTER JOIN SY_HRCODE			SY	WITH(NOLOCK)	ON	SY.CL_CODE = 'IS01' AND PD.ISRCORPCD = SY.CD_CODE
						LEFT OUTER JOIN SY_HRCODE			S2	WITH(NOLOCK)	ON	S2.CL_CODE = 'IS75' AND PD.CONTRACT_ST = S2.CD_CODE
						LEFT OUTER JOIN SY_HRCODE			S3	WITH(NOLOCK)	ON	S3.CL_CODE = 'IS71' AND PD.ACCITEMCODE = S3.CD_CODE

				WHERE	PD.ACCITEMCODE = 'F0301'
				AND		PD.NO_EMP = @사원코드
				AND		PD.YN_TARGET = 'T'
	UNION ALL
	 --자동차
				SELECT	PD.ACCYYMM
				,		PD.CD_BRANCH
				,		PD.NO_EMP
				,		PD.NM_KORNAME
				,		PD.ACCITEMCODE
				,		S3.NM_CODE			AS ACCITEMNAME

				,		PD.ISRCORPCD		AS ISRCORPCD
				,		SY.NM_CODE			AS ISRCORPNM
				,		PD.CONTACTNO
				,		PD.PAIDTIMES
				,		PD.NEXT_TIMES
				,		OC.최종납입월도	
				,		S2.NM_CODE			AS CONTRACT_ST
				,		OC.계약자명
				,		OC.계약일자

				,		PD.MON_PREMIUM
				,		PD.PAY_CHARGE		AS PAY_CHARGE
				,		0					AS OR_PREMIUM

				,		1					AS REC_COUNT
				,		PD.ADT_PREMIUM		AS ADT_PREMIUM
				/*,		PD.K_RATE			AS K_RATE
				,		PD.A_RATE			AS A_RATE
				,		PD.K_PREMIUM		AS K_PREMIUM
				,		PD.INSUR_AND_CAR	AS BIGO*/
				
				,		6					AS NO_SORT2
				,		SY.NO_SORT			AS NO_SORT3

				FROM	FAV5_PREMIUM_EACHDATA_RESULT		PD	WITH(NOLOCK)	--WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)	
						LEFT OUTER JOIN 계약마스터			OC	WITH(NOLOCK)	ON	PD.ISRCORPCD = OC.보험사코드 AND PD.CONTACTNO = OC.증권번호

						LEFT OUTER JOIN SY_HRCODE			SY	WITH(NOLOCK)	ON	SY.CL_CODE = 'IS01' AND PD.ISRCORPCD = SY.CD_CODE
						LEFT OUTER JOIN SY_HRCODE			S2	WITH(NOLOCK)	ON	S2.CL_CODE = 'IS75' AND PD.CONTRACT_ST = S2.CD_CODE
						LEFT OUTER JOIN SY_HRCODE			S3	WITH(NOLOCK)	ON	S3.CL_CODE = 'IS71' AND PD.ACCITEMCODE = S3.CD_CODE

				WHERE	PD.ACCITEMCODE IN ('F0401','F0402','F0403')
				AND		PD.NO_EMP = @사원코드
				AND		PD.YN_TARGET = 'T'
   UNION ALL
   --환수
				SELECT	PD.ACCYYMM
				,		PD.CD_BRANCH
				,		PD.NO_EMP
				,		PD.NM_KORNAME
				,		PD.ACCITEMCODE
				,		S3.NM_CODE			AS ACCITEMNAME

				,		PD.ISRCORPCD		AS ISRCORPCD
				,		SY.NM_CODE			AS ISRCORPNM
				,		PD.CONTACTNO
				,		PD.PAIDTIMES
				,		PD.NEXT_TIMES
				,		OC.최종납입월도	
				,		S2.NM_CODE			AS CONTRACT_ST
				,		OC.계약자명
				,		OC.계약일자

				,		PD.MON_PREMIUM
				,		-PD.PAY_CHARGE		AS PAY_CHARGE
				,		0					AS OR_PREMIUM

				,		1					AS REC_COUNT
				,		PD.ADT_PREMIUM		AS ADT_PREMIUM
				/*,		PD.K_RATE			AS K_RATE
				,		PD.A_RATE			AS A_RATE
				,		PD.K_PREMIUM		AS K_PREMIUM
				,		PD.INSUR_AND_CAR	AS BIGO*/
				
				,		7					AS NO_SORT2
				,		SY.NO_SORT			AS NO_SORT3
				
				FROM	FAV5_PREMIUM_EACHDATA_RESULT		PD	WITH(NOLOCK)	--WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)	
						LEFT OUTER JOIN 계약마스터			OC	WITH(NOLOCK)	ON	PD.ISRCORPCD = OC.보험사코드 AND PD.CONTACTNO = OC.증권번호

						LEFT OUTER JOIN SY_HRCODE			SY	WITH(NOLOCK)	ON	SY.CL_CODE = 'IS01' AND PD.ISRCORPCD = SY.CD_CODE
						LEFT OUTER JOIN SY_HRCODE			S2	WITH(NOLOCK)	ON	S2.CL_CODE = 'IS75' AND PD.CONTRACT_ST = S2.CD_CODE
						LEFT OUTER JOIN SY_HRCODE			S3	WITH(NOLOCK)	ON	S3.CL_CODE = 'IS71' AND PD.ACCITEMCODE = S3.CD_CODE

				WHERE	PD.ACCITEMCODE IN ('F3001','F3002')
				AND		PD.NO_EMP = @사원코드
				AND		PD.YN_TARGET = 'T' 
	UNION ALL
	-- 부활
	SELECT	PD.ACCYYMM
				,		PD.CD_BRANCH
				,		PD.NO_EMP
				,		PD.NM_KORNAME
				,		PD.ACCITEMCODE
				,		S3.NM_CODE			AS ACCITEMNAME

				,		PD.ISRCORPCD		AS ISRCORPCD
				,		SY.NM_CODE			AS ISRCORPNM
				,		PD.CONTACTNO
				,		PD.PAIDTIMES
				,		PD.NEXT_TIMES
				,		OC.최종납입월도	
				,		S2.NM_CODE			AS CONTRACT_ST
				,		OC.계약자명
				,		OC.계약일자

				,		PD.MON_PREMIUM
				,		PD.PAY_CHARGE		AS PAY_CHARGE
				,		0					AS OR_PREMIUM

				,		1					AS REC_COUNT
				,		PD.ADT_PREMIUM		AS ADT_PREMIUM
				/*,		PD.K_RATE			AS K_RATE
				,		PD.A_RATE			AS A_RATE
				,		PD.K_PREMIUM		AS K_PREMIUM
				,		PD.INSUR_AND_CAR	AS BIGO*/
				
				,		9					AS NO_SORT2
				,		SY.NO_SORT			AS NO_SORT3
				
				FROM	FAV5_PREMIUM_EACHDATA_RESULT		PD	WITH(NOLOCK)	--WITH(NOLOCK INDEX=IX_FAV5_PREMIUM_EACHDATA_RESULT)	
						LEFT OUTER JOIN 계약마스터			OC	WITH(NOLOCK)	ON	PD.ISRCORPCD = OC.보험사코드 AND PD.CONTACTNO = OC.증권번호

						LEFT OUTER JOIN SY_HRCODE			SY	WITH(NOLOCK)	ON	SY.CL_CODE = 'IS01' AND PD.ISRCORPCD = SY.CD_CODE
						LEFT OUTER JOIN SY_HRCODE			S2	WITH(NOLOCK)	ON	S2.CL_CODE = 'IS75' AND PD.CONTRACT_ST = S2.CD_CODE
						LEFT OUTER JOIN SY_HRCODE			S3	WITH(NOLOCK)	ON	S3.CL_CODE = 'IS71' AND PD.ACCITEMCODE = S3.CD_CODE

				WHERE	PD.ACCITEMCODE IN ('F2001','F2002')
				AND		PD.NO_EMP = @사원코드
				AND		PD.YN_TARGET = 'T'
	) DD
	

	-- 1. 끝 ============================================================================================================================


	-- 2. 임시집계 ======================================================================================================================
	INSERT INTO #tmp_임시집계
	SELECT	CT.ACCYYMM
			,	CT.CD_BRANCH
			,	CT.NO_EMP
			,	CT.NM_KORNAME

			,	CT.ISRCORPCD
			,	CT.ISRCORPNM
			,	CT.CONTACTNO
			,	CT.계약일자
			,	CT.최종납입월도
			,	CT.PAIDTIMES
			,	CT.계약자명
			,	CT.MON_PREMIUM
			,	CASE WHEN CT.ACCITEMCODE IN  ('F3001','F3002') THEN 0 ELSE CT.PAY_CHARGE END	AS PAY_CHARGE
			,	CT.OR_PREMIUM
			,	CASE WHEN CT.ACCITEMCODE IN  ('F3001','F3002') THEN CT.PAY_CHARGE ELSE 0 END	AS RTN_CHARGE
			
			,	CT.ADT_PREMIUM
			
	FROM	#tmp_기초자료						CT
	-- 2. 끝 ============================================================================================================================

	-- 3. 최종결과 ======================================================================================================================
	SELECT	  A.업적년월
			, B.점포명
			, A.사원코드
			, A.사원명
			, A.보험사명
			, A.증권번호

			, MAX(A.계약자명)					AS 계약자명
			, MAX(A.계약일자)					AS 계약일자
			, MAX(A.최종월도)					AS 최종월도
			, MAX(A.납입회차)					AS 납입회차

			, MAX(A.보험료)					AS 보험료
			, SUM(A.수수료)+SUM(A.성과수수료)	AS 지급수수료
			, SUM(A.환수수수료)				AS 환수수수료 
	
	FROM #tmp_임시집계			A
		 INNER JOIN 점포마스터	B ON A.지점 = B.점포코드
	
	GROUP BY  A.업적년월, B.점포명, A.사원코드, A.사원명, A.보험사명, A.증권번호
				
	-- 3. 끝 ============================================================================================================================
	


END

