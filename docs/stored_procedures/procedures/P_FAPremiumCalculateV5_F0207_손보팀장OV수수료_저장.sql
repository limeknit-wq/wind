

CREATE PROC [dbo].[P_FAPremiumCalculateV5_F0207_손보팀장OV수수료_저장]
/*========================================================*/
-- 작성일	:	2016.09.05
-- 작성자	:	S.H.BAEK
-- 설명		:	FP수수료 정산 - (생보 실적으로만)팀장 OVERRIDE 계산
-- 변경이력	:	
--				2016.10.21 생손보/생보/손보 구분하여 계산		이승열차장
--
-- 구 SP : EXEC USP_FAPremiumCalculateV4_Save01_F0206          '201001', '201163', 'ADMIN'  --(생보)팀장OverRide
-- 구 SP : EXEC USP_FAPremiumCalculateV4_Save01_F0207          '201001', '201163', 'ADMIN'  --(손보)팀장OverRide

-- 신 SP : EXEC P_FAPremiumCalculateV5_F0209_팀장OV수수료_저장 '201605', '0000000001', 'ADMIN'
/*========================================================*/
 @업적년월			AS	NVARCHAR(6) 
,@점포코드			AS	NVARCHAR(10)
--,@사원코드		AS	NVARCHAR(10)  --※팀장OV는 사원별로 집계하지 않는다.(이유:팀전체 정산성적을 구해야 함으로)
,@등록사원코드	    AS	NVARCHAR(10)
AS
/**********************************************************************************************************************/
-- 계산식 설명
/**********************************************************************************************************************/
-- 0. 관련 테이블
--		FAV5_PREMIUM_PAYDATA_LONGSHORT	    지급자료
--		FAV5_PREMIUM_RETURNDATA_LONGSHORT	환수자료
--		FAV5_PREMIUM_REPAYDATA_LONGSHORT	부활자료

--		FAV5_OV_PAYHIS			            팀장OV 수수료 대상건 이력
--		FAV5_PREMIUM_ACCITEM_RESULT		    인별 정산결과
--		FAV5_ACCOUNT_ITEM_DEFINE		    수수료종류
--		FAV5_OV_PAYRATE			            팀장OV 수수료 등급별 지급율
/**********************************************************************************************************************/

--기본정보 변수
DECLARE	@FA_DEPTCD			AS	NVARCHAR(10)
,		@수수료항목코드		AS	NVARCHAR(10)		--수수료항목코드
,		@수수료항목명		AS	NVARCHAR(30)		--수수료항목명
;

BEGIN
--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
SET QUOTED_IDENTIFIER ON;
SET NOCOUNT ON;

DECLARE	@KAPPLY_YYMM	AS	NVARCHAR(6)
;


/**********************************************************************************************************************/
-- 1. 팀장OV수수료
/**********************************************************************************************************************/
	SET		@수수료항목코드 = 'F0207';

	SELECT	@수수료항목명 = NM_CODE
	FROM	SY_HRCODE
	WHERE	CL_CODE = 'IS71'
	AND		CD_CODE = @수수료항목코드
	;


	--지사별 K율, 연체율 규정
	--지사별 모집유지 지급 규정
	/*-------------------------------------------------------------------------*/
	--소속지점규정
	SET @FA_DEPTCD = '0000000001';
	/*-------------------------------------------------------------------------*/

	--개편년월
	--SELECT	@KAPPLY_YYMM = MAX(KAPPLY_YYMM)
	--FROM	FAV5_STANDARD_APPLY
	--WHERE	YN_USE = 'T'
	--;
	
/**********************************************************************************************************************/
-- 2. 생손보성과수수료 인별 등록
/**********************************************************************************************************************/

	--임시테이블 생성
	IF Not EXISTS (SELECT name FROM  sysobjects WHERE  name = '#temp_table' AND type = 'U')
	CREATE TABLE #temp_table (
	 점포코드			NVARCHAR(10)   DEFAULT ''
	,사원번호			NVARCHAR(10)   DEFAULT ''  --기여자
	,보험사코드			NVARCHAR(10)   DEFAULT ''
	,증권번호			NVARCHAR(20)   DEFAULT '' 
	,회차   			SMALLINT       DEFAULT 0
	,업적년월			NVARCHAR(6)    DEFAULT ''	
	,환산수정P		    NUMERIC(18, 0) DEFAULT 0   --환산,환수,부활수정P
	,K율  				NUMERIC(10, 4) DEFAULT 0
	,K환산  			NUMERIC(18, 0) DEFAULT 0
	,OV지급율			NUMERIC(10, 4) DEFAULT 0   --OV 지급율
	,OV수수료			NUMERIC(18, 0) DEFAULT 0   --OV수수료 = (환산(환수)P * OV 지급율)
	,OV등급타입    	    NVARCHAR(10)   DEFAULT ''  --팀장 OV 등급(01,02,03)
	,계약상태   		NVARCHAR(10)   DEFAULT ''

	,팀장사번			NVARCHAR(10)   DEFAULT ''  --수혜자(팀장OV를 받는 사번)	
	,회사코드			NVARCHAR(10)   DEFAULT ''
	,채널			    NVARCHAR(10)   DEFAULT ''
	,본부			    NVARCHAR(10)   DEFAULT ''
	,사업단			    NVARCHAR(10)   DEFAULT ''
	,지사			    NVARCHAR(10)   DEFAULT ''
	,지점			    NVARCHAR(10)   DEFAULT ''
	,팀			        NVARCHAR(10)   DEFAULT ''
	,K환산성적   		NUMERIC(18, 0) DEFAULT 0   --SUM(K환산)
	)
    CREATE NONCLUSTERED INDEX temp_IDX ON #temp_table(사원번호);
 
	/****************************************************************************************************************************
	                                          1.대상건 저장 (시작)
     --1.기준테이블 : FAV5_PREMIUM_PAYDATA_LONGSHORT(유지), FAV5_PREMIUM_RETURNDATA_LONGSHORT(환수), FAV5_PREMIUM_REPAYDATA_LONGSHORT(부활)
	 --2.조건 : 
	       2-1.생보/손보 장기건만(일반, 자동차 제외)
	       2-2.일시납제외
		   2-3.정산대상건(YN_TARGET = 'T')
     --3.참고사항
	       3-1.보험사별 1회차만 참조할 때 0회차 처리 어떻게 할 것인지 담당자한테 문의??
		   3-2.환수P = 0 인 경우는 어떻게 해결하는지 문의?
	 ****************************************************************************************************************************/
	--1-1.FAV5_PREMIUM_PAYDATA_LONGSHORT(유지) 저장
	INSERT INTO #temp_table(점포코드, 사원번호, 보험사코드, 증권번호, 회차, 업적년월, 환산수정P, K율, K환산, 계약상태)
	SELECT	RD.CD_BRANCH
	,		RD.NO_EMP
	,		RD.ISRCORPCD
	,		RD.CONTACTNO
	,		MAX(RD.PAIDTIMES)
	,		MAX(RD.ACCYYMM)	
	,       MAX(ISNULL(RD.ADT_PREMIUM, 0)) AS 환산수정P

	,		K율		=	MAX(ISNULL(FT.K_RATE, 0))
	,		K환산	=	MAX(CASE WHEN FT.YN_OVERPREMIUM = 'T'
						         THEN FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0))
						         ELSE
						         		CASE WHEN FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0)) > ISNULL(RD.MON_PREMIUM, 0)
						         		THEN ISNULL(RD.MON_PREMIUM, 0)
						         		ELSE FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.ADT_PREMIUM, 0))
						         		END
						         END)
	,		'유지' AS 계약상태

	FROM	FAV5_PREMIUM_PAYDATA_LONGSHORT					RD	WITH(NOLOCK)
	        --※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드
			
			--K율
            LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01		FT	WITH(NOLOCK)	ON	FT.CD_DEPT = @FA_DEPTCD AND RD.CD_PAYTYPE = FT.CD_PAYTYPE

			--수수료정산 항목
			LEFT OUTER JOIN FAV5_ACCOUNT_ITEM_DEFINE	AD	WITH(NOLOCK)	ON	RD.CD_BRANCH = AD.CD_DEPT AND AD.ACCITEMCODE = @수수료항목코드 AND AD.APPLY_YN = 'T'

			--2015.02.10 정산대상 점포
			LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	WITH(NOLOCK)	ON	RD.CD_BRANCH = BC.CD_DEPT

	WHERE	RD.ACCYYMM = @업적년월
	AND		RD.PAIDTIMES = 1
	AND		RD.LONGSHORT_GB = 'S01'
	--2014.12.26
	AND		RD.BOJONG_CODE NOT IN ('일반','일시')  --보종 : 일반,일시(납),자동차 제외
	AND		RD.YN_TARGET = 'T'

	AND		AD.ACCITEMCODE IS NOT NULL
	--2015.02.10
	AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'

	--2016.10.21
	AND		RD.ISRCORPCD like 'ISR2%'

	GROUP BY RD.CD_BRANCH, RD.NO_EMP, RD.ISRCORPCD, RD.CONTACTNO
	;

	--1-2.FAV5_PREMIUM_RETURNDATA_LONGSHORT(환수) 저장
	INSERT INTO #temp_table(점포코드, 사원번호, 보험사코드, 증권번호, 회차, 업적년월, 환산수정P, K율, K환산, 계약상태)
	SELECT	RD.CD_BRANCH
	,		RD.NO_EMP
	,		RD.ISRCORPCD
	,		RD.CONTACTNO
	,		MAX(RD.PAIDTIMES)
	,		MAX(RD.ACCYYMM)
	,       ABS(MAX(ISNULL(RD.RETURN_CVTP, 0))) * -1  AS 환산수정P

	,		K율		=	MAX(ISNULL(FT.K_RATE, 0))
	,		K환산	=	MAX(CASE WHEN FT.YN_OVERPREMIUM = 'T'
						         THEN FLOOR(ISNULL(FT.K_RATE, 0) * ABS(ISNULL(RD.RETURN_CVTP, 0)))
						         ELSE
						         		CASE WHEN FLOOR(ISNULL(FT.K_RATE, 0) * ABS(ISNULL(RD.RETURN_CVTP, 0))) > ISNULL(RD.MON_PREMIUM, 0)
						         		THEN ISNULL(RD.MON_PREMIUM, 0)
						         		ELSE FLOOR(ISNULL(FT.K_RATE, 0) * ABS(ISNULL(RD.RETURN_CVTP, 0)))
						         		END
						         END) * -1   --K환수 이므로 (-)표시

	,		'환수' AS 계약상태

	FROM	FAV5_PREMIUM_RETURNDATA_LONGSHORT				RD	WITH(NOLOCK)
	        --※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드

			--K율
            LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01		FT	WITH(NOLOCK)	ON	FT.CD_DEPT = @FA_DEPTCD AND RD.CD_PAYTYPE = FT.CD_PAYTYPE

			--수수료정산 항목
			LEFT OUTER JOIN FAV5_ACCOUNT_ITEM_DEFINE	AD	WITH(NOLOCK)	ON	RD.CD_BRANCH = AD.CD_DEPT AND AD.ACCITEMCODE = @수수료항목코드 AND AD.APPLY_YN = 'T'

			--2015.02.10 정산대상 점포
			LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	WITH(NOLOCK)	ON	RD.CD_BRANCH = BC.CD_DEPT

	WHERE	RD.ACCYYMM = @업적년월
	AND		RD.PAIDTIMES = 1              --환수 회차를 어떻게 가져와야 하는지 체크할것(※2016.09.05 백성흠)
	AND		RD.LONGSHORT_GB = 'S01'
	--2014.12.26
	AND		RD.BOJONG_CODE NOT IN ('일반','일시')  --보종 : 일반,일시(납),자동차 제외
	AND		RD.CONTRACT_GB = 'C08'                 --C08(환수)건만
	AND		RD.YN_TARGET = 'T'
	
	AND		AD.ACCITEMCODE IS NOT NULL
	--2015.02.10
	AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'	

	--2016.10.21
	AND		RD.ISRCORPCD like 'ISR2%'

	GROUP BY RD.CD_BRANCH, RD.NO_EMP, RD.ISRCORPCD, RD.CONTACTNO
	;


	--1-3.FAV5_PREMIUM_REPAYDATA_LONGSHORT(부활) 저장
	INSERT INTO #temp_table(점포코드, 사원번호, 보험사코드, 증권번호, 회차, 업적년월, 환산수정P, K율, K환산, 계약상태)
	SELECT	RD.CD_BRANCH
	,		RD.NO_EMP
	,		RD.ISRCORPCD
	,		RD.CONTACTNO
	,		MAX(RD.PAIDTIMES)
	,		MAX(RD.ACCYYMM)	
	,		MAX(ISNULL(RD.REPAY_CVTP, 0)) AS 환산수정P

	,		K율		=	MAX(ISNULL(FT.K_RATE, 0))
	,		K환산	=	MAX(CASE WHEN FT.YN_OVERPREMIUM = 'T'
						         THEN FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.REPAY_CVTP, 0))
						         ELSE
						         		CASE WHEN FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.REPAY_CVTP, 0)) > ISNULL(RD.MON_PREMIUM, 0)
						         		THEN ISNULL(RD.MON_PREMIUM, 0)
						         		ELSE FLOOR(ISNULL(FT.K_RATE, 0) * ISNULL(RD.REPAY_CVTP, 0))
						         		END
						         END)

	,		'부활' AS 계약상태

	FROM	FAV5_PREMIUM_REPAYDATA_LONGSHORT				RD	WITH(NOLOCK)			
	        --※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드
			
			--정산타입(부활자료에는 정산타입이 없으므로)
			LEFT OUTER JOIN FAV5_CONTRACT_PAYTYPE       PY (NOLOCK) ON PY.ISRCORPCD  = RD.ISRCORPCD AND PY.CONTACTNO = RD.CONTACTNO

			--K율
            LEFT OUTER JOIN FAV5_PAYRATE_TABLE_F01		FT	WITH(NOLOCK)	ON	FT.CD_DEPT = @FA_DEPTCD AND PY.CD_PAYTYPE = FT.CD_PAYTYPE

			--수수료정산 항목
			LEFT OUTER JOIN FAV5_ACCOUNT_ITEM_DEFINE	AD	WITH(NOLOCK)	ON	RD.CD_BRANCH = AD.CD_DEPT AND AD.ACCITEMCODE = @수수료항목코드 AND AD.APPLY_YN = 'T'

			--2015.02.10 정산대상 점포
			LEFT OUTER JOIN FAV5_ACCOUNT_BRANCH_CONFIG	BC	WITH(NOLOCK)	ON	RD.CD_BRANCH = BC.CD_DEPT

	WHERE	RD.ACCYYMM = @업적년월
	AND		RD.PAIDTIMES = 1              --부활 회차를 어떻게 가져와야 하는지 체크할것(※2016.09.05 백성흠)
	AND		RD.LONGSHORT_GB = 'S01'
	--2014.12.26
	AND		RD.BOJONG_CODE NOT IN ('일반','일시')  --보종 : 일반,일시(납),자동차 제외	
	AND		RD.YN_TARGET = 'T'
	
	AND		AD.ACCITEMCODE IS NOT NULL
	--2015.02.10
	AND		ISNULL(BC.YN_ACCOUNT, 'T') = 'T'

	--2016.10.21
	AND		RD.ISRCORPCD like 'ISR2%'

	GROUP BY RD.CD_BRANCH, RD.NO_EMP, RD.ISRCORPCD, RD.CONTACTNO
	;


	/****************************************************************************************************************************
	                                          1.대상건 저장 (끝)
	 ****************************************************************************************************************************/

	/****************************************************************************************************************************
	                           2.대상건에 대한 조직설정 및 정산성적 저장 (끝)
	 ****************************************************************************************************************************/
	--1.대상자들의 조직 설정
	UPDATE A 
	   SET A.회사코드 = B.회사코드, 
	       A.채널     = B.채널, 
		   A.본부     = B.본부, 
		   A.사업단   = B.사업단, 
		   A.지사     = B.지사, 
		   A.지점     = B.지점, 
		   A.팀       = B.팀
	  FROM #temp_table A
	       INNER JOIN 사원마스터 B (NOLOCK) ON A.사원번호 = B.사원코드

    --2.팀별 정산성적 계산
	SELECT 회사코드, 채널, 본부, 사업단, 지사, 지점, 팀, SUM(K환산) AS K환산성적
	  INTO #임시성적
	  FROM #temp_table
     GROUP BY 회사코드, 채널, 본부, 사업단, 지사, 지점, 팀

    CREATE NONCLUSTERED INDEX 성적_IDX ON #임시성적(팀);
	/****************************************************************************************************************************
	                           2.대상건에 대한 조직설정 및 정산성적 저장 (끝)
	 ****************************************************************************************************************************/
	 	 	
	/****************************************************************************************************************************
	                                          3.조직별 팀장 설정 (시작)
	 ****************************************************************************************************************************/
    --1.팀장등급 있는 조직조회
	SELECT A.사원코드 AS 팀장사번, A.팀장등급, B.회사코드, B.채널, B.본부, B.사업단, B.지사, B.지점, B.팀
	  INTO #임시팀장
	  FROM 사원_팀장등급_변경이력 A (NOLOCK)
	       INNER JOIN 사원마스터V B (NOLOCK) ON A.사원코드 = B.사원코드
	  WHERE @업적년월 BETWEEN 시작일자 AND 종료일자

   CREATE NONCLUSTERED INDEX 팀장_idx ON #임시팀장(팀장사번, 팀)

    --2.팀장 및 팀장등급 설정
	UPDATE A 
	   SET A.팀장사번   = B.팀장사번, 
	       A.OV등급타입 = B.팀장등급,
		   A.K환산성적  = C.K환산성적
	  FROM #temp_table A
	       INNER JOIN #임시팀장  B (NOLOCK) ON A.팀 = B.팀
		   INNER JOIN #임시성적  C (NOLOCK) ON A.팀 = C.팀

    --3.팀장이 없는 자료는 계산하지 않으므로 삭제함
	DELETE FROM #temp_table WHERE ISNULL(팀장사번,'') = '';

	DROP TABLE #임시성적;
	DROP TABLE #임시팀장;
	/****************************************************************************************************************************
	                                          3.조직별 팀장 설정 (끝)
	 ****************************************************************************************************************************/


	/****************************************************************************************************************************
	                                   4.점포별 팀장 OV 지급율 설정 및 계산 (시작)
    --팀장등급에 맞는 지급율 찾을때 함수를 사용하지 않는다.
	 ****************************************************************************************************************************/
    --1.[지점]을 기준으로 지급율을 찾는다.(※가장 낮은 단위의 조직부터 찾는다.)
	UPDATE A 
	   SET A.OV지급율 = B.지급율,
	       A.OV수수료 = ROUND(A.K환산 * (B.지급율/100.), 0, 1)  --원절삭
	  FROM #temp_table A
	       INNER JOIN FAV5_OV_PAYRATE B (NOLOCK) ON A.지점 = B.점포코드 
		                                            AND (@업적년월 BETWEEN B.적용년월시작 AND B.적용년월종료) 
												    AND A.OV등급타입 = B.등급타입
													AND (A.K환산성적 BETWEEN B.업적구간시작 AND B.업적구간종료) 
	 WHERE A.OV지급율 = 0
	   AND A.지점 <> ''
	 ;

    --2.[지사]를 기준으로 지급율을 찾는다.(※가장 낮은 단위의 조직부터 찾는다.)
	UPDATE A 
	   SET A.OV지급율 = B.지급율,
	       A.OV수수료 = ROUND(A.K환산 * (B.지급율/100.), 0, 1)  --원절삭
	  FROM #temp_table A
	       INNER JOIN FAV5_OV_PAYRATE B (NOLOCK) ON A.지사 = B.점포코드 
		                                            AND (@업적년월 BETWEEN B.적용년월시작 AND B.적용년월종료) 
												    AND A.OV등급타입 = B.등급타입
													AND (A.K환산성적 BETWEEN B.업적구간시작 AND B.업적구간종료) 
	 WHERE A.OV지급율 = 0
	   AND A.지사 <> ''
     ;

    --3.[사업단]을 기준으로 지급율을 찾는다.(※가장 낮은 단위의 조직부터 찾는다.)
	UPDATE A 
	   SET A.OV지급율 = B.지급율,
	       A.OV수수료 = ROUND(A.K환산 * (B.지급율/100.), 0, 1)  --원절삭
	  FROM #temp_table A
	       INNER JOIN FAV5_OV_PAYRATE B (NOLOCK) ON A.사업단 = B.점포코드 
		                                            AND (@업적년월 BETWEEN B.적용년월시작 AND B.적용년월종료) 
												    AND A.OV등급타입 = B.등급타입
													AND (A.K환산성적 BETWEEN B.업적구간시작 AND B.업적구간종료) 
	 WHERE A.OV지급율 = 0
	   AND A.사업단 <> ''
     ;

    --4.[본부]를 기준으로 지급율을 찾는다.(※가장 낮은 단위의 조직부터 찾는다.)
	UPDATE A 
	   SET A.OV지급율 = B.지급율,
	       A.OV수수료 = ROUND(A.K환산 * (B.지급율/100.), 0, 1)  --원절삭
	  FROM #temp_table A
	       INNER JOIN FAV5_OV_PAYRATE B (NOLOCK) ON A.본부 = B.점포코드 
		                                            AND (@업적년월 BETWEEN B.적용년월시작 AND B.적용년월종료) 
												    AND A.OV등급타입 = B.등급타입
													AND (A.K환산성적 BETWEEN B.업적구간시작 AND B.업적구간종료) 
	 WHERE A.OV지급율 = 0
	   AND A.본부 <> ''
     ;

    --5.[채널]를 기준으로 지급율을 찾는다.(※가장 낮은 단위의 조직부터 찾는다.)
	UPDATE A 
	   SET A.OV지급율 = B.지급율,
	       A.OV수수료 = ROUND(A.K환산 * (B.지급율/100.), 0, 1)  --원절삭
	  FROM #temp_table A
	       INNER JOIN FAV5_OV_PAYRATE B (NOLOCK) ON A.채널 = B.점포코드 
		                                            AND (@업적년월 BETWEEN B.적용년월시작 AND B.적용년월종료) 
												    AND A.OV등급타입 = B.등급타입
													AND (A.K환산성적 BETWEEN B.업적구간시작 AND B.업적구간종료) 
	 WHERE A.OV지급율 = 0
	   AND A.채널 <> ''
     ;

    --6.[회사코드]를 기준으로 지급율을 찾는다.(※가장 낮은 단위의 조직부터 찾는다.)
	UPDATE A 
	   SET A.OV지급율 = B.지급율,
	       A.OV수수료 = ROUND(A.K환산 * (B.지급율/100.), 0, 1)  --원절삭
	  FROM #temp_table A
	       INNER JOIN FAV5_OV_PAYRATE B (NOLOCK) ON A.회사코드 = B.점포코드 
		                                            AND (@업적년월 BETWEEN B.적용년월시작 AND B.적용년월종료) 
												    AND A.OV등급타입 = B.등급타입
													AND (A.K환산성적 BETWEEN B.업적구간시작 AND B.업적구간종료) 
	 WHERE A.OV지급율 = 0
	   AND A.회사코드 <> ''
     ;
	/****************************************************************************************************************************
	                                   4.점포별 팀장 OV 지급율 설정 및 계산 (끝)
	 ****************************************************************************************************************************/



	/****************************************************************************************************************************
	                                   5.FAV5_OV_PAYHIS 저장 (시작)
	 ****************************************************************************************************************************/
	--1.[FAV5_OV_PAYHIS]기 등록된 정산결과 팀장OV 수수료 상세내역 삭제
	DELETE	RD
	FROM	FAV5_OV_PAYHIS			RD	WITH(NOLOCK)
            --※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.점포코드 = BB.점포코드
	WHERE	RD.업적년월 = @업적년월
	AND		RD.수수료항목코드 = @수수료항목코드
	;

	--2.[FAV5_OV_PAYHIS]기 등록된 정산결과 팀장OV 수수료 상세내역 등록
	INSERT INTO FAV5_OV_PAYHIS
			(	업적년월
			,	점포코드
			,	수수료항목코드
			,	사원번호
			,	기여자번호
			,	보험사코드
			,	증권번호
			,	회차

			,   환산수정P
			,	K율
			,	K환산
			,	등급타입
			,	지급율
			,	지급금액
			,	계약상태
			,   K환산조직합 --팀장OV : 팀 업적합(K환산정산성적)

			,	등록자
			,	등록일자
			,	수정자
			,	수정일자
			)
	SELECT	업적년월
	,		점포코드
	,		@수수료항목코드
	,		팀장사번
	,		사원번호
	,       보험사코드
	,		증권번호
	,       회차

	,		ISNULL(환산수정P, 0)
	,       K율
	,		ISNULL(K환산, 0)
	,       OV등급타입
	,		OV지급율       
	,		ISNULL(OV수수료, 0)
	,       계약상태
	,		ISNULL(K환산성적, 0)

	,		@등록사원코드
	,		GETDATE()
	,		@등록사원코드
	,		GETDATE()
	FROM	#temp_table
	;
	/****************************************************************************************************************************
	                                   5.FAV5_OV_PAYHIS 저장 (끝)
	 ****************************************************************************************************************************/


	/****************************************************************************************************************************
	                                   6.FAV5_PREMIUM_ACCITEM_RESULT 저장 (시작)
	 ****************************************************************************************************************************/
	--1.기 등록된 정산결과 팀장OV 수수료 삭제
	DELETE	RD
	FROM	FAV5_PREMIUM_ACCITEM_RESULT			RD	WITH(NOLOCK)
            --※선택한 조직으로 조회
	        INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@업적년월) BB ON RD.CD_BRANCH = BB.점포코드
	WHERE	RD.ACCYYMM = @업적년월
	AND		RD.ACCITEMCODE = @수수료항목코드
	;

	--2.수수료항목별 정산수수료 등록
	INSERT INTO FAV5_PREMIUM_ACCITEM_RESULT
			(	ACCYYMM
			,	CD_BRANCH
			,	NO_EMP
			,	ACCITEMCODE
			,	ACCITEMNAME
			,	NM_KORNAME

			,	REC_COUNT       --건수
			,	CVT_AMOUNT      --환산수정P합
			,	K_PREMIUM       --K성적합
			,	PAY_RATE        --지급율
			,	CAL_AMOUNT      --산출수수료합
			,	ADD_AMOUNT      --수수료가감
			,	PAY_AMOUNT      --정산수수료

			,	TAX_YN          --과세여부
			,	DDT_YN          --공제여부
			,	CONTRACT_LIST   --관련증권번호
			,	USE_YN          --제외여부

			,	NO_REGIST
			,	DT_REGIST
			,	NO_MODIFY
			,	DT_MODIFY
			)
	SELECT	RD.업적년월
	,		RD.점포코드
	,		RD.팀장사번
	,		@수수료항목코드
	,		@수수료항목명
	,		MAX(HU.사원명)

	,		COUNT(RD.증권번호)
	,		ISNULL(SUM(RD.환산수정P), 0)  --환산수정P
	,		ISNULL(SUM(RD.K환산), 0)      --K환산
	,		MAX(RD.OV지급율)              --지급율
	,		ISNULL(SUM(RD.OV수수료), 0)   --산출수수료합
	,		0                             --수수료가감
	,		ISNULL(SUM(RD.OV수수료), 0)   --정산수수료
	,		'T'
	,		'F'
	,		''
	,		'T'

	,		@등록사원코드
	,		GETDATE()
	,		@등록사원코드
	,		GETDATE()

	FROM	#temp_table					RD	
			LEFT OUTER JOIN 사원마스터	HU	WITH(NOLOCK) ON	RD.팀장사번 = HU.사원코드
	GROUP BY RD.업적년월, RD.점포코드, RD.팀장사번
	;

	DROP TABLE #temp_table;
	/****************************************************************************************************************************
	                                   6.FAV5_PREMIUM_ACCITEM_RESULT 저장 (끝)
	 ****************************************************************************************************************************/

END


