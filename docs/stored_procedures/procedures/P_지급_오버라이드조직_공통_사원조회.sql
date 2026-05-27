
-- 신전산 MegaNet 반영 완료 
/*********************************************************************
			 지급_오버라이드조직_공통_조회
			 
-- EXEC P_지급_오버라이드조직_공통_사원조회   '전체' ,'0000008' ,'' ,'' ,'' ,'' ,'' ,'00001' 
-- EXEC P_지급_오버라이드조직_공통_사원조회   '현재' ,'0000008' ,'' ,'' ,'' ,'' ,'' ,'' 

select * from 지급_오버라이드조직_공통
*********************************************************************/
CREATE PROCEDURE [dbo].[P_지급_오버라이드조직_공통_사원조회](
	 @구분			VARCHAR(20) = ''	
	,@본부코드		VARCHAR(10) = '' 	
	,@지사코드		VARCHAR(10) = '' 	
	,@지점코드		VARCHAR(10) = '' 	
	,@센터코드		VARCHAR(10) = '' 	
	,@사원코드		VARCHAR(10) = '' 	
	,@보종			VARCHAR(10) = '' --장기/일반/자동차
	,@보험사코드	VARCHAR(20) = '' 
	,@보험사구분	VARCHAR(10) = '' -- 공백(전체)/L(생보)/N(손보)
)
AS
BEGIN
	SET NOCOUNT ON;

	SET @보험사구분 = CASE	WHEN @보험사구분 = 'L' THEN '생보'
							WHEN @보험사구분 = 'C' THEN '손보'
							ELSE ''
					  END;

	CREATE TABLE #기초데이터 (
		 SEQ			BIGINT  
		,본부코드		VARCHAR(15) NULL
		,지사코드		VARCHAR(15) NULL
		,지점코드		VARCHAR(15) NULL
		,센터코드		VARCHAR(15) NULL
		,팀코드			VARCHAR(15) NULL
		,사원코드		VARCHAR(15) NULL
		,시작일자		VARCHAR(10) NULL
		,종료일자		VARCHAR(10) NULL
		,본부명			VARCHAR(50) NULL
		,지사명			VARCHAR(50) NULL
		,지점명			VARCHAR(50) NULL
		,센터명			VARCHAR(50) NULL
		,팀명			VARCHAR(50) NULL  
		,사원명			VARCHAR(50)	NULL
		,보험사코드		VARCHAR(15)	NULL
		,보험사구분		VARCHAR(15)	NULL
		,보험사명		VARCHAR(50)	NULL
		,보종			VARCHAR(50)	NULL
		,관리자코드1	VARCHAR(15)	NULL
		,관리자명1		VARCHAR(50)	NULL
		,지급율1_1차년	NUMERIC(18,3) DEFAULT 0
		,관리자코드2	VARCHAR(15) NULL
		,관리자명2		VARCHAR(50) NULL
		,지급율2_1차년	NUMERIC(18,3) DEFAULT 0
		,관리자코드3	VARCHAR(15) NULL
		,관리자명3 		VARCHAR(50) NULL
		,지급율3_1차년	NUMERIC(18,3) DEFAULT 0
		,관리자코드4	VARCHAR(15) NULL
		,관리자명4 		VARCHAR(50) NULL
		,지급율4_1차년	NUMERIC(18,3) DEFAULT 0
		,관리자코드5	VARCHAR(15) NULL
		,관리자명5 		VARCHAR(50) NULL
		,지급율5_1차년	NUMERIC(18,3) DEFAULT 0
		,관리자코드6	VARCHAR(15) NULL
		,관리자명6 		VARCHAR(50) NULL
		,지급율6_1차년	NUMERIC(18,3) DEFAULT 0
	
	)
	
	
	--데이터생성
	INSERT INTO	#기초데이터 (
	     	 SEQ ,본부코드 ,지사코드 ,지점코드, 센터코드 ,팀코드 ,사원코드 ,시작일자 ,종료일자
			,본부명, 지사명 ,지점명, 센터명 ,팀명 ,사원명 ,보험사코드,보험사구분 ,보험사명 ,보종
			,관리자코드1	,지급율1_1차년 ,관리자코드2	,지급율2_1차년
			,관리자코드3	,지급율3_1차년 ,관리자코드4	,지급율4_1차년
			,관리자코드5	,지급율5_1차년 ,관리자코드6	,지급율6_1차년 
	) SELECT A.SEQ ,B.사업단 AS 본부코드,B.본부 AS 지사코드 ,B.지점 AS 지점코드 ,B.센터 AS 센터코드, B.팀 AS 팀코드 ,B.사원코드 ,A.시작일자 ,A.종료일자
			,B.사업단명 본부명, B.본부명 지사명 ,B.지점명 ,B.센터명, B.팀명, B.사원명 
			,ISNULL(A.보험사코드,'') AS 보험사코드
			,ISNULL(A.보험사구분,'') AS 보험사구분
			,C.NM_CODE 보험사명 
			,ISNULL(A.보종,'') AS 보종
			,A.관리자코드1	,A.지급율1_1차년 ,A.관리자코드2	,A.지급율2_1차년
			,A.관리자코드3	,A.지급율3_1차년 ,A.관리자코드4	,A.지급율4_1차년
			,A.관리자코드5	,A.지급율5_1차년 ,A.관리자코드6	,A.지급율6_1차년 
	FROM	지급_오버라이드조직_공통 AS A (NOLOCK)
	INNER JOIN 
			사원마스터V AS B (NOLOCK)
	ON		A.사원코드 = B.사원코드 
	LEFT OUTER JOIN 
			SY_HRCODE	AS C (NOLOCK) 
	ON		A.보험사코드 = C.CD_CODE
	AND		C.CL_CODE = 'IS01'
	WHERE	A.본부코드 = @본부코드    --※사원이 본부별로 이동할 수 있으므로 조회 본부코드 반영해야 함


	IF @지사코드 <> ''
		DELETE FROM #기초데이터 WHERE 지사코드 <> @지사코드

	IF @지점코드 <> ''
		DELETE FROM #기초데이터 WHERE 지점코드 <> @지점코드

	IF @센터코드 <> ''
		DELETE FROM #기초데이터 WHERE 센터코드 <> @센터코드

	IF @사원코드 <> ''
		DELETE FROM #기초데이터 WHERE 사원코드 <> @사원코드
	
	IF @보험사코드 <> ''
		DELETE FROM #기초데이터 WHERE 보험사코드 <> @보험사코드

	IF @보종 <> ''
		DELETE FROM #기초데이터 WHERE 보종 <> @보종

    --보험사구분 설정(※2018.11.07 백성흠 추가)
	IF @보험사구분 <> ''
		DELETE FROM #기초데이터 WHERE 보험사구분 <> @보험사구분


	UPDATE	 A
	SET		 A.관리자명1 = (SELECT 사원명 FROM 사원마스터 (NOLOCK) WHERE A.관리자코드1 = 사원코드)
			,A.관리자명2 = (SELECT 사원명 FROM 사원마스터 (NOLOCK) WHERE A.관리자코드2 = 사원코드)
			,A.관리자명3 = (SELECT 사원명 FROM 사원마스터 (NOLOCK) WHERE A.관리자코드3 = 사원코드)
			,A.관리자명4 = (SELECT 사원명 FROM 사원마스터 (NOLOCK) WHERE A.관리자코드4 = 사원코드)
			,A.관리자명5 = (SELECT 사원명 FROM 사원마스터 (NOLOCK) WHERE A.관리자코드5 = 사원코드)
			,A.관리자명6 = (SELECT 사원명 FROM 사원마스터 (NOLOCK) WHERE A.관리자코드6 = 사원코드)
	FROM	#기초데이터 AS A

	--해당 화면에서는 보험사 칼럼에 해당 코드값(전체,생보전체,손보전체,보험사코드)을 표현(※2018.11.07 백성흠 추가)
	--조정작업.
	-------------------------------------------------------------------//시작
	UPDATE A
	SET    A.보험사코드 = (CASE WHEN 보험사구분 = '' THEN '00000'  --전체:00000
	                            WHEN (보험사코드 = '' AND 보험사구분 = '생보') THEN '10000'  --생보전체:10000
								WHEN (보험사코드 = '' AND 보험사구분 = '손보') THEN '20000'  --손보전체:20000
								ELSE 보험사코드
								END)
	
	FROM   #기초데이터 AS A
	-------------------------------------------------------------------//끝

	IF @구분 = '현재'
	BEGIN
		SELECT * FROM #기초데이터 WHERE	CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN 시작일자 AND 종료일자
		ORDER BY 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 사원코드 ,시작일자 ,종료일자  
	END 

	IF @구분 = '전체'
	BEGIN
		SELECT * FROM #기초데이터 
		ORDER BY 본부코드, 지사코드, 지점코드, 센터코드, 팀코드, 사원코드 ,시작일자 ,종료일자  
	END


END

