-- =============================================
-- Author:		오종민
-- Create date: 2016.05.31
-- Description:	신계약 접수정산(총괄), 보험사별 - 장기 보험

-- exec P_NewReceiptionCalc_신계약접수정산총괄_조회 '0000000001', '20190601', '20190628', '접수', 'L'
-- exec P_NewReceiptionCalc_신계약접수정산총괄_조회 '0000000008', '20171201', '20171211', '접수'
-- exec P_NewReceiptionCalc_신계약접수정산총괄_조회 '0000000000', '20191101', '20191110', '접수', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionCalc_신계약접수정산총괄_조회](
	@점포코드		VARCHAR(10) = ''
	,@계약시작일자	VARCHAR(8)	= ''
	,@계약종료일자	VARCHAR(8)	= ''
	,@접수상태		VARCHAR(10)	= ''
	,@보험사구분	VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@계약종료전일자		VARCHAR(8)		= ''
		, @CREATESQL01		VARCHAR(MAX)	= ''
		, @CREATESQL02		VARCHAR(MAX)	= ''
		, @SUBCREATESQL01	VARCHAR(MAX)	= ''
		, @SUBCREATESQL02	VARCHAR(MAX)	= ''

		, @INSERTSQL01		VARCHAR(MAX)	= ''
		, @INSERTSQL02		VARCHAR(MAX)	= ''
		, @SUBINSERTSQL01	VARCHAR(MAX)	= ''
		, @SUBINSERTSQL02	VARCHAR(MAX)	= ''

		, @SELECTSQL01		VARCHAR(MAX)	= ''
		, @SELECTSQL02		VARCHAR(MAX)	= ''
		, @SUBSELECTSQL01	VARCHAR(MAX)	= ''
		, @SUBSELECTSQL02	VARCHAR(MAX)	= ''
		, @SUBSELECTSQL03	VARCHAR(MAX)	= ''

		, @UPDATESQL		VARCHAR(MAX)	= ''
		, @UPDATESQL01		VARCHAR(MAX)	= ''
		, @UPDATESQL01_1	VARCHAR(MAX)	= ''
		, @UPDATESQL02		VARCHAR(MAX)	= ''
		, @UPDATESQL02_1	VARCHAR(MAX)	= ''
		, @UPDATESQL02_2	VARCHAR(MAX)	= ''
		, @UPDATESQL03		VARCHAR(MAX)	= ''
		, @UPDATESQL03_1	VARCHAR(MAX)	= ''
		, @UPDATESQL03_2	VARCHAR(MAX)	= ''
		, @UPDATESQL04		VARCHAR(MAX)	= ''
		, @UPDATESQL04_1	VARCHAR(MAX)	= ''
		, @UPDATESQL04_2	VARCHAR(MAX)	= ''
		, @UPDATESQL05		VARCHAR(MAX)	= ''
		, @UPDATESQL05_1	VARCHAR(MAX)	= ''
		, @UPDATESQL05_2	VARCHAR(MAX)	= ''

		, @ALLSELSQL01		VARCHAR(MAX)	= ''
		, @ALLSELSQL02		VARCHAR(MAX)	= ''
		, @SUBSELSQL01		VARCHAR(MAX)	= ''
		, @SUBSELSQL02		VARCHAR(MAX)	= ''
		, @SUBSELSQL03		VARCHAR(MAX)	= ''
		, @BONBUSELSQL01	VARCHAR(MAX)	= ''
		, @BONBUSELSQL02	VARCHAR(MAX)	= ''
		, @JISASELSQL01		VARCHAR(MAX)	= ''
		, @JISASELSQL02		VARCHAR(MAX)	= ''
		, @JIJUMSELSQL01	VARCHAR(MAX)	= ''
		, @JIJUMSELSQL02	VARCHAR(MAX)	= ''
		, @TEAMSELSQL01		VARCHAR(MAX)	= ''
		, @TEAMSELSQL02		VARCHAR(MAX)	= ''

		, @보험사코드		VARCHAR(10)		= ''
		, @보험사명			VARCHAR(50)		= ''
		, @보험사순서		INT				= 0

		, @n사업단코드      varchar(10)     = ''
		, @n본부코드		VARCHAR(10)		= ''
		, @n지사코드		VARCHAR(10)		= ''
		, @n지점코드		VARCHAR(10)		= ''
		, @n센터코드        varchar(10)     = ''
		, @n팀코드			VARCHAR(10)		= ''

	SET	@계약시작일자	= ISNULL(@계약시작일자, '00000000')
	SET	@계약종료일자	= ISNULL(@계약종료일자, '99991231')
	SET	@계약종료전일자	= CONVERT(VARCHAR(8), DATEADD(DD, -1, @계약종료일자), 112)
	SET	@접수상태		= ISNULL(@접수상태, '')

	-- 해당 검색한 점포의 본부, 지사, 지점, 팀 각 코드 구하기
	SELECT	  @n사업단코드	= ISNULL(사업단, '') 
	        , @n본부코드		= ISNULL(본부, '')			
			, @n지점코드	= ISNULL(지점, '')
			, @n센터코드	= ISNULL(센터, '')
			, @n팀코드		= ISNULL(팀, '')
	FROM	점포마스터_시점별V(nolock)
	WHERE	점포코드 = @점포코드
	AND		LEFT(@계약종료일자, 6) BETWEEN 시작년월 AND 종료년월


	CREATE TABLE #계약_장기신계약업로드(
	    사업단코드		VARCHAR(10)
		,본부코드		VARCHAR(10) 
		,지점코드		VARCHAR(10)
		,센터코드       varchar(10)
		,팀코드			VARCHAR(10)

		,사업단명		VARCHAR(50)
		,본부명			VARCHAR(50)
		,센터명			VARCHAR(50)
		,지점명			VARCHAR(50)
		,팀명			VARCHAR(50)

		,보험사코드		VARCHAR(10)
		,보험사명		VARCHAR(50)
		,보험료			NUMERIC(18, 0)
		,월납P			NUMERIC(18, 0)
		,월납환산P		NUMERIC(18, 0)
		,환산성적		NUMERIC(18, 0)
		,모집사원코드	VARCHAR(10)
		,건수			NUMERIC(18, 1)

		,순서3			NUMERIC(18, 0)
		,순서4			INT
	)

	CREATE TABLE #계약_장기신계약업로드_전일(
		사업단코드		VARCHAR(10)
		,본부코드		VARCHAR(10) 
		,지점코드		VARCHAR(10)
		,센터코드       varchar(10)
		,팀코드			VARCHAR(10)

		,보험사코드		VARCHAR(10)
		,월납P			NUMERIC(18, 0)
		,모집사원코드	VARCHAR(10)
	)

	CREATE TABLE #계약_장기신계약업로드_전일_자료(
		사업단코드		VARCHAR(10)
		,본부코드		VARCHAR(10) 
		,지점코드		VARCHAR(10)
		,센터코드       varchar(10)
		,팀코드			VARCHAR(10)
		,사원코드				VARCHAR(10)
		,전일_전체_월납P		NUMERIC(18, 0)
		,전일_생보전체_월납P	NUMERIC(18, 0)
		,전일_손보전체_월납P	NUMERIC(18, 0)
	)

	CREATE TABLE #점포(
		점포코드		VARCHAR(10)
		,점포영업유무	VARCHAR(10)
		,순서3			NUMERIC(18, 0) 
	)


	-- 점포 부분 집계 -> #점포
	INSERT INTO #점포
	SELECT	점포코드, 점포영업유무, 순서3 
	FROM	F_ORG_TOPDOWN(@점포코드)
	WHERE	화면표시여부 = 'T'
	-- F_ORG_TOPDOWN_과거시점조직연동('0000000001', LEFT(@계약종료일자,6))

	-- 사원마스터V 집계 -> #사원마스터
	-- 2019.06.05 재적기준으로 변경
	SELECT	A.사업단, A.본부, A.지점,A.센터, A.팀, A.사업단명, A.본부명, ISNULL(A.지점명,'') 지점명,ISNULL(A.센터명,'') 센터명, ISNULL(A.팀명,'') 팀명, A.사원코드, A.사원명, A.퇴직여부, A.직상점포코드
			,CONVERT(NUMERIC(18, 0), 0) AS 순서3
	INTO	#사원마스터
	FROM	사원마스터V AS A(nolock)
	INNER JOIN
			dbo.F_재적기준(@점포코드, LEFT(@계약종료일자,6)) AS J
	ON		A.사원코드 = J.사원코드
	AND		업적대상여부 = 'Y' 
	
	CREATE NONCLUSTERED INDEX IDX_#사원마스터 ON #사원마스터(사원코드);

	-- 순서3 UPDATE
	UPDATE	A
	SET		순서3 = B.순서3
	FROM	#사원마스터 AS A
	INNER JOIN
			#점포 AS B
	ON		A.직상점포코드 = B.점포코드   

	--재적기준 사용인코드 -> #사원마스터
	/*
	SELECT	A.본부, A.지사, A.지점, A.팀, ISNULL(A.본부명,'') 본부명, ISNULL(A.지사명,'') 지사명, ISNULL(A.지점명,'') 지점명, ISNULL(A.팀명,'') 팀명, A.사원코드, A.사원명, J.재적수,  A.순서3
	INTO	#사원마스터V	
	FROM	F_재적기준_사용인코드_전체기준(@계약종료일자) AS J
	INNER JOIN
			#사원마스터 AS A
	ON		J.사원코드 = A.사원코드   
    CREATE NONCLUSTERED INDEX IDX_#사원마스터V ON #사원마스터V(사원코드);
	*/

	-- 조직별 재적 집계
	-- DROP TABLE #조직별재적
	SELECT	사업단, 본부, 지점, 센터,  팀, 사업단명, 본부명, 지점명, 센터명, 팀명, COUNT(*) AS 재적수 
	INTO	#조직별재적
	FROM	#사원마스터 AS A
	GROUP BY 사업단, 본부, 지점, 센터,  팀, 사업단명, 본부명, 지점명, 센터명, 팀명
	CREATE NONCLUSTERED INDEX IDX_#조직별재적 ON #조직별재적(사업단, 본부, 지점, 센터,  팀);


	-- 계약업로드 기본 자료 집계
	INSERT INTO #계약_장기신계약업로드(사업단코드, 본부코드, 지점코드,센터코드, 팀코드
			,사업단명,본부명, 지점명,센터명, 팀명
			,보험사코드, 보험사명, 보험료, 월납P, 월납환산P, 모집사원코드, 건수
			,순서3, 순서4)
	SELECT	SW.사업단 
	        ,SW.본부 AS 본부코드 
			,ISNULL(SW.지점,'')  AS 지점코드
			,ISNULL(SW.센터,'')  AS 센터코드
			,ISNULL(SW.팀,'')    AS 팀코드
			,'' AS 사업단명
			,'' AS 본부명
			,'' AS 지점명
			,'' as 센터명 
			,'' AS 팀명
			,A.보험사코드
			,DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
			/*,CONVERT(NUMERIC(18, 0), FLOOR((A.실납입보험료  * (SH.공유율 / 100.0)))) AS 보험료
			,(CASE WHEN A.납입방법 = '월납' THEN FLOOR((A.월납P * (SH.공유율 / 100.0))) ELSE 0 END) AS 월납P
			,(CASE WHEN A.납입방법 = '월납' THEN FLOOR(ISNULL(월납P, 0) * (SH.공유율 / 100.0)) ELSE FLOOR(ISNULL(월납환산P, 0) * (SH.공유율 / 100.0)) END) AS 월납환산P
			*/
			, A.실납입보험료  AS 보험료
			,(CASE WHEN A.납입방법 = '월납' THEN  A.월납P  ELSE 0 END) AS 월납P
			,(CASE WHEN A.납입방법 = '월납' THEN  월납P  ELSE  월납환산P  END) AS 월납환산P

			,A.모집인사원코드
			--,(1 * (SH.공유율 / 100.0)) AS 건수
			,1 AS 건수
			,0 AS 순서3, 10 AS 순서4
	FROM	신계약마스터 AS A(nolock)
	--INNER JOIN
	--		수수료공유자 AS SH
	--ON		A.보험사코드 = SH.보험사코드
	--AND		A.증권번호 = SH.증권번호
	INNER JOIN
			사원마스터v AS SW(nolock)
	ON		A.모집인사원코드 = SW.사원코드
	INNER JOIN #사원마스터 AS TS ON A.모집인사원코드 = TS.사원코드  --선택한 조직에 있는 대상자만 조회(※2019.06.27 백성흠 추가)

	WHERE	계약일자 BETWEEN  @계약시작일자 AND @계약종료일자	
	AND		(CASE WHEN @접수상태 = '' THEN '1' ELSE 접수상태 END)
	=		(CASE WHEN @접수상태 = '' THEN '1' ELSE @접수상태 END)
	AND		LEFT(A.보험사코드, 4)
	=		(CASE WHEN @보험사구분 = 'L' THEN 'ISR1' ELSE 'ISR2' END)
	
   --조직명 설정
   ------------------------------------------------------------------------------------//시작
  
   UPDATE A
      SET A.사업단명 = ISNULL(B.점포명,'')
	 FROM #계약_장기신계약업로드 A
	      INNER JOIN 점포마스터 B (NOLOCK) ON A.사업단코드 = B.점포코드
     WHERE A.사업단코드 <> ''

   UPDATE A
      SET A.본부명 = ISNULL(B.점포명,'')
	 FROM #계약_장기신계약업로드 A
	      INNER JOIN 점포마스터 B (NOLOCK) ON A.본부코드 = B.점포코드
     WHERE A.본부코드 <> ''

   UPDATE A
      SET A.지점명 = ISNULL(B.점포명,'')
	 FROM #계약_장기신계약업로드 A
	      INNER JOIN 점포마스터 B (NOLOCK) ON A.지점코드 = B.점포코드
     WHERE A.지점코드 <> '' 
 
   UPDATE A
      SET A.센터명 = ISNULL(B.점포명,'')
	 FROM #계약_장기신계약업로드 A
	      INNER JOIN 점포마스터 B (NOLOCK) ON A.센터코드 = B.점포코드
     WHERE A.센터코드 <> ''


   UPDATE A
      SET A.팀명 = ISNULL(B.점포명,'')
	 FROM #계약_장기신계약업로드 A
	      INNER JOIN 점포마스터 B (NOLOCK) ON A.팀코드 = B.점포코드
     WHERE A.팀코드 <> ''
   ------------------------------------------------------------------------------------//끝

	-- 계약업로드 전일 자료 집계
	/*
	INSERT INTO #계약_장기신계약업로드_전일(사업단코드, 본부코드, 지점코드, 센터코드, 팀코드
			,보험사코드, 월납P, 모집사원코드)
	SELECT  SW.사업단,	SW.본부 AS 본부코드
			,ISNULL(SW.지점,'')  AS 지점코드			
			,ISNULL(SW.센터, '') AS 센터코드
			,ISNULL(SW.팀,'')    AS 팀코드
			,A.보험사코드
			--,(CASE WHEN A.납입방법 = '월납' THEN FLOOR((A.월납P * (SH.공유율 / 100.0))) ELSE 0 END) AS 월납P
			,(CASE WHEN A.납입방법 = '월납' THEN  A.월납P ELSE 0 END) AS 월납P
			,모집인사원코드
	FROM	신계약마스터 AS A(nolock)
	--INNER JOIN
	--		수수료공유자 AS SH
	--ON		A.보험사코드 = SH.보험사코드
	--AND		A.증권번호 = SH.증권번호
	INNER JOIN
			사원마스터v AS SW(nolock)
	ON		A.모집인사원코드 = SW.사원코드

	INNER JOIN #사원마스터 AS TS ON A.모집인사원코드 = TS.사원코드  --선택한 조직에 있는 대상자만 조회(※2019.06.27 백성흠 추가)

	WHERE	계약일자 BETWEEN @계약시작일자 AND @계약종료전일자	
	AND		(CASE WHEN @접수상태 = '' THEN '1' ELSE 접수상태 END)
	=		(CASE WHEN @접수상태 = '' THEN '1' ELSE @접수상태 END)
	AND		LEFT(A.보험사코드, 4)
	=		(CASE WHEN @보험사구분 = 'L' THEN 'ISR1' ELSE 'ISR2' END)
	 
	-- 계약업로드 전일 자료 집계
	INSERT INTO #계약_장기신계약업로드_전일_자료(사업단코드, 본부코드, 지점코드, 센터코드, 팀코드, 사원코드
			,전일_전체_월납P, 전일_생보전체_월납P, 전일_손보전체_월납P)
	SELECT	'' 사업단코드, '' AS 본부코드, '' AS 지점코드, '' AS 센터코드, '' AS 팀코드, 모집사원코드 AS 사원코드
			,ISNULL(SUM(월납P), 0) AS 전일_전체_월납P
			,SUM(CASE WHEN LEFT(보험사코드, 4) = 'ISR1' THEN 월납P ELSE 0 END) AS 전일_생보전체_월납P
			,SUM(CASE WHEN LEFT(보험사코드, 4) = 'ISR2' THEN 월납P ELSE 0 END) AS 전일_손보전체_월납P
	FROM	#계약_장기신계약업로드_전일
	GROUP BY 모집사원코드

	-- 계약업로드 전일 자료에 조직코드 UPDATE
	UPDATE	A
	SET		 사업단코드 = B.사업단 
	        ,본부코드	= B.본부 
			,지점코드	= B.지점
			,센터코드   = b.센터
			,팀코드		= B.팀
	FROM	#계약_장기신계약업로드_전일_자료 AS A
	INNER JOIN
			사원마스터V AS B(nolock)  -- 재직여부 상관없이 처리..2017.12.12 IC,KIM
	ON		A.사원코드 = B.사원코드
	 
	-- 퇴사자 업데이트
	UPDATE A
	SET		사업단코드 = B.사업단 
	        ,본부코드	= B.본부 
			,지점코드	= B.지점
			,센터코드   = b.센터
			,팀코드		= B.팀
	FROM	#계약_장기신계약업로드_전일_자료 AS A
	INNER JOIN
			사원마스터V AS B(nolock)
	ON		A.사원코드 = B.사원코드
	AND		B.퇴직일자 BETWEEN @계약시작일자 AND @계약종료전일자
	WHERE	A.본부코드 = ''
	*/

	-- /// 유실적 처리 /////////////////////////////////////////////////////////////

	-- 계약업로드 기본 중간 집계용 TABLE 생성
	-- DROP TABLE #계약_신계약업로드_결과
	CREATE TABLE #계약_신계약업로드_결과(
		사원코드       		VARCHAR(10)
		,유실적건수         NUMERIC(18, 0) DEFAULT 0
	)

	CREATE NONCLUSTERED INDEX IDX_계약_신계약업로드_결과 ON #계약_신계약업로드_결과(사원코드);
	 
	-- 신계약
	INSERT INTO #계약_신계약업로드_결과(사원코드, 유실적건수)
	SELECT	J.사원코드, J.전체건수 FROM DBO.F_계약_유실적(@계약시작일자, @계약종료일자, @접수상태, @보험사구분) AS J


	-- 계약업로드 자료 집계용 TABLE 생성
	-- DROP TABLE #계약_신계약_유실적자료
	CREATE TABLE #계약_신계약_유실적자료(
		 사업단코드		VARCHAR(10)
		,본부코드		VARCHAR(10)
		,지점코드		VARCHAR(10)
		,센터코드		VARCHAR(10)
		,팀코드			VARCHAR(10)
		,사원코드		VARCHAR(10)
		,전체_유실적	INT DEFAULT 0
	)

	-- 계약업로드 자료 집계용 TABLE INDEX 생성
	CREATE NONCLUSTERED INDEX IDX_계약_신계약업로드_자료_1 ON #계약_신계약_유실적자료(사업단코드, 본부코드, 지점코드,센터코드, 팀코드, 사원코드);

	INSERT INTO #계약_신계약_유실적자료(사원코드, 전체_유실적)
    SELECT	A.사원코드 	       
			,(CASE WHEN A.유실적건수 > 0 THEN 1 ELSE 0 END) AS 전체_유실적
	FROM	#계약_신계약업로드_결과 A
	INNER JOIN #사원마스터 AS TS ON A.사원코드 = TS.사원코드  --선택한 조직에 있는 대상자만 조회(※2019.06.27 백성흠 추가)

	UPDATE	A
	SET		 사업단코드 = B.사업단 
	        ,본부코드	= B.본부
			,지점코드	= B.지점
			,센터코드   = B.센터 
			,팀코드		= B.팀 
	FROM	#계약_신계약_유실적자료 AS A
	INNER JOIN
			#사원마스터 AS B
	ON		A.사원코드 = B.사원코드 
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////


	-- 현재 사용되는 보험사코드 CURSOR 생성
	DECLARE 보험사코드 CURSOR FOR

		SELECT	CD_CODE AS 보험사코드, NM_CODE AS 보험사명
		FROM	SY_HRCODE
		WHERE	CL_CODE = 'IS01'
		AND		CD_CODE <> '*'
		AND		YN_USE = 'T'
		AND		CD_CODE NOT IN ('CAR')

		UNION ALL

		SELECT	CD_CODE AS 보험사코드, NM_CODE AS 보험사명
		FROM	SY_HRCODE
		WHERE	CL_CODE = 'IS01'
		AND		CD_CODE IN ('ISR100', 'ISR200')

	OPEN 보험사코드;

	FETCH 보험사코드 INTO @보험사코드, @보험사명

	-- CURSOR로 집계된 보험사 만큼 LOOP 하여 보험사별 집계용 쿼리를 변수에 할당
	WHILE @@FETCH_STATUS <> -1
	BEGIN
		-- 계약업로드 자료 집계용 TABLE 생성에 사용될 쿼리 문장
		SELECT @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_건수		NUMERIC(18, 1)	DEFAULT 0.0'
		SELECT @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_보험료		NUMERIC(18, 0)	DEFAULT 0.0'
		SELECT @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_월납P		NUMERIC(18, 0)	DEFAULT 0.0'
		SELECT @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_월납환산P	NUMERIC(18, 0)	DEFAULT 0.0'
		SELECT @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_점유율		NUMERIC(18, 1)	DEFAULT 0.0'

		-- 계약 업로드 자료 집계 INSERT에 사용될 쿼리 문장
		SELECT @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @보험사명 + '_건수, ' + @보험사명 + '_보험료, ' + @보험사명 + '_월납P, ' + @보험사명 + '_월납환산P'

		-- 계약 업로드 자료 집계 INSERT -> SELECT에 사용될 쿼리 문장
		IF @보험사코드 IN ('ISR100', 'ISR200') -- 생보전체, 손보전체
		BEGIN
			SELECT @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', SUM(CASE WHEN LEFT(보험사코드, 4) = ''' + LEFT(@보험사코드, 4) + ''' THEN 건수 ELSE 0 END) AS ' + @보험사명 + '_건수'
			SELECT @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', SUM(CASE WHEN LEFT(보험사코드, 4) = ''' + LEFT(@보험사코드, 4) + ''' THEN 보험료 ELSE 0 END) AS ' + @보험사명 + '_보험료'
			SELECT @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', SUM(CASE WHEN LEFT(보험사코드, 4) = ''' + LEFT(@보험사코드, 4) + ''' THEN 월납P ELSE 0 END) AS ' + @보험사명 + '_월납P'
			SELECT @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', SUM(CASE WHEN LEFT(보험사코드, 4) = ''' + LEFT(@보험사코드, 4) + ''' THEN 월납환산P ELSE 0 END) AS ' + @보험사명 + '_월납환산P'
		END -- END OF IF @보험사코드 IN ('ISR100', 'ISR200')
		ELSE -- 생보 및 손보
		BEGIN
			IF LEFT(@보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			BEGIN
				SELECT @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 건수 ELSE 0 END) AS ' + @보험사명 + '_건수'
				SELECT @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 보험료 ELSE 0 END) AS ' + @보험사명 + '_보험료'
				SELECT @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 월납P ELSE 0 END) AS ' + @보험사명 + '_월납P'
				SELECT @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 월납환산P ELSE 0 END) AS ' + @보험사명 + '_월납환산P'
			END -- END OF IF LEFT(@보험사코드, 4) = 'ISR1'
			ELSE -- 보험사가 손보인 경우
			BEGIN
				SELECT @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 건수 ELSE 0 END) AS ' + @보험사명 + '_건수'
				SELECT @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 보험료 ELSE 0 END) AS ' + @보험사명 + '_보험료'
				SELECT @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 월납P ELSE 0 END) AS ' + @보험사명 + '_월납P'
				SELECT @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 월납환산P ELSE 0 END) AS ' + @보험사명 + '_월납환산P'
			END -- END OF ELSE
		END -- END OF ELSE

		-- 회사계, 본부별, 지사별, 지점별, 팀별 집계 SELECT INTO 문장에 사용되어질 쿼리
		IF @보험사코드 IN ('ISR100', 'ISR200') -- 생보전체, 손보전체
		BEGIN
			SELECT @SUBSELSQL03 = @SUBSELSQL03 + ', ISNULL(SUM(' + @보험사명 + '_건수), 0) AS ' + @보험사명 + '_건수'
			SELECT @SUBSELSQL03 = @SUBSELSQL03 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_보험료), 0)) AS ' + @보험사명 + '_보험료'
			SELECT @SUBSELSQL03 = @SUBSELSQL03 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_월납P), 0)) AS ' + @보험사명 + '_월납P'
			SELECT @SUBSELSQL03 = @SUBSELSQL03 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_월납환산P), 0)) AS ' + @보험사명 + '_월납환산P'
			SELECT @SUBSELSQL03 = @SUBSELSQL03 + ', ROUND(CASE WHEN ISNULL(SUM(전체_월납P), 0) = 0 OR ISNULL(SUM(' + @보험사명 + '_월납P), 0) = 0 THEN 0 ELSE ISNULL(SUM(' + @보험사명 + '_월납P), 0) / ISNULL(SUM(전체_월납P), 0) * 100 END, 1) AS ' + @보험사명 + '_점유율'
		END -- END OF IF @보험사코드 IN ('ISR100', 'ISR200')
		ELSE -- 생보 및 손보
		BEGIN
			IF LEFT(@보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			BEGIN
				SELECT @SUBSELSQL01 = @SUBSELSQL01 + ', ISNULL(SUM(' + @보험사명 + '_건수), 0) AS ' + @보험사명 + '_건수'
				SELECT @SUBSELSQL01 = @SUBSELSQL01 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_보험료), 0)) AS ' + @보험사명 + '_보험료'
				SELECT @SUBSELSQL01 = @SUBSELSQL01 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_월납P), 0)) AS ' + @보험사명 + '_월납P'
				SELECT @SUBSELSQL01 = @SUBSELSQL01 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_월납환산P), 0)) AS ' + @보험사명 + '_월납환산P'
				SELECT @SUBSELSQL01 = @SUBSELSQL01 + ', ROUND(CASE WHEN ISNULL(SUM(생보전체_월납P), 0) = 0 OR ISNULL(SUM(' + @보험사명 + '_월납P), 0) = 0 THEN 0 ELSE ISNULL(SUM(' + @보험사명 + '_월납P), 0) / ISNULL(SUM(생보전체_월납P), 0) * 100 END, 1) AS ' + @보험사명 + '_점유율'
			END -- END OF IF LEFT(@보험사코드, 4) = 'ISR1'
			ELSE -- 보험사가 손보인 경우
			BEGIN
				SELECT @SUBSELSQL02 = @SUBSELSQL02 + ', ISNULL(SUM(' + @보험사명 + '_건수), 0) AS ' + @보험사명 + '_건수'
				SELECT @SUBSELSQL02 = @SUBSELSQL02 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_보험료), 0)) AS ' + @보험사명 + '_보험료'
				SELECT @SUBSELSQL02 = @SUBSELSQL02 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_월납P), 0)) AS ' + @보험사명 + '_월납P'
				SELECT @SUBSELSQL02 = @SUBSELSQL02 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_월납환산P), 0)) AS ' + @보험사명 + '_월납환산P'
				SELECT @SUBSELSQL02 = @SUBSELSQL02 + ', ROUND(CASE WHEN ISNULL(SUM(손보전체_월납P), 0) = 0 OR ISNULL(SUM(' + @보험사명 + '_월납P), 0) = 0 THEN 0 ELSE ISNULL(SUM(' + @보험사명 + '_월납P), 0) / ISNULL(SUM(손보전체_월납P), 0) * 100 END, 1) AS ' + @보험사명 + '_점유율'
			END -- END OF ELSE
		END -- END OF ELSE

		FETCH 보험사코드 INTO @보험사코드, @보험사명
	END -- END OF WHILE @@FETCH_STATUS <> -1

	CLOSE 보험사코드;
	DEALLOCATE 보험사코드;


	-- 계약업로드 자료 집계용 TABLE 생성 쿼리 문장(PART 1)
	SELECT @CREATESQL01 = @CREATESQL01 + 'CREATE TABLE #계약_장기신계약업로드_자료('
	SELECT @CREATESQL01 = @CREATESQL01 + '	사업단코드		VARCHAR(10)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,본부코드		VARCHAR(10)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,지점코드		VARCHAR(10)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,센터코드		VARCHAR(10)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,팀코드			VARCHAR(10)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,사업단명		VARCHAR(50)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,본부명			VARCHAR(50)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,지점명			VARCHAR(50)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,센터명			VARCHAR(50)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,팀명			VARCHAR(50)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,사원코드		VARCHAR(10)'

	SELECT @CREATESQL01 = @CREATESQL01 + '	,재적			INT'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,실적전체인원	INT'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,실적전체율		NUMERIC(18, 2)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,실적장기인원	INT'
	SELECT @CREATESQL01 = @CREATESQL01 + '	,실적장기율		NUMERIC(18, 2)'

	-- 계약업로드 자료 집계용 TABLE 생성 쿼리 문장(PART 2)
	SELECT @CREATESQL02 = @CREATESQL02 + '	,전체_건수		NUMERIC(18, 1)'
	SELECT @CREATESQL02 = @CREATESQL02 + '	,전체_보험료	NUMERIC(18, 0)'
	SELECT @CREATESQL02 = @CREATESQL02 + '	,전체_월납P		NUMERIC(18, 0)'
	SELECT @CREATESQL02 = @CREATESQL02 + '	,전체_월납환산P	NUMERIC(18, 0)'
	SELECT @CREATESQL02 = @CREATESQL02 + '	,순서3			NUMERIC(18, 0)'
	SELECT @CREATESQL02 = @CREATESQL02 + '	,순서4			INT'
	SELECT @CREATESQL02 = @CREATESQL02 + ')'

	
	-- 계약 업로드 자료 집계 INSERT -> SELECT 쿼리 문장(PART 1)
	SELECT @INSERTSQL01 = @INSERTSQL01 + 'INSERT INTO #계약_장기신계약업로드_자료(사업단코드, 본부코드, 지점코드, 센터코드, 팀코드, 사업단명, 본부명, 지점명, 센터명, 팀명, 사원코드'
	SELECT @INSERTSQL02 = @INSERTSQL02 + ', 전체_건수, 전체_보험료, 전체_월납P, 전체_월납환산P'

	-- 계약 업로드 자료 집계 INSERT -> SELECT 쿼리 문장(PART 2)
	SELECT @INSERTSQL02 = @INSERTSQL02 + ', 순서3, 순서4'
	SELECT @INSERTSQL02 = @INSERTSQL02 + ')'

	-- 계약 업로드 자료 집계 INSERT -> SELECT 쿼리 문장(PART 3)
	SELECT @SELECTSQL01 = @SELECTSQL01 + ' SELECT	'''' AS 사업단코드,'''' AS 본부코드, '''' AS 지점코드, '''' AS 센터코드, '''' AS 팀코드 '
	SELECT @SELECTSQL01 = @SELECTSQL01 + '			,'''' AS 사업단명,'''' AS 본부명, '''' AS 지점명, '''' AS 센터명, '''' AS 팀명, 모집사원코드 AS 사원코드 '

	-- 계약 업로드 자료 집계 INSERT -> SELECT 쿼리 문장(PART 4)
	SELECT @SELECTSQL02 = @SELECTSQL02 + '			,ISNULL(SUM(건수), 0) AS 전체_건수 '
	SELECT @SELECTSQL02 = @SELECTSQL02 + '			,ISNULL(SUM(보험료), 0) AS 전체_보험료 '
	SELECT @SELECTSQL02 = @SELECTSQL02 + '			,ISNULL(SUM(월납P), 0) AS 전체_월납P '
	SELECT @SELECTSQL02 = @SELECTSQL02 + '			,ISNULL(SUM(월납환산P), 0) AS 전체_월납환산P '
	SELECT @SELECTSQL02 = @SELECTSQL02 + '			,순서3, 순서4 '
	SELECT @SELECTSQL02 = @SELECTSQL02 + ' FROM		#계약_장기신계약업로드   '
	SELECT @SELECTSQL02 = @SELECTSQL02 + ' GROUP BY 모집사원코드, 순서3, 순서4 '

	-- 계약 업로드 자료에 조직코드 및 조직명 UPDATE 쿼리 문장
	SELECT @UPDATESQL = @UPDATESQL + ' UPDATE	A '
	SELECT @UPDATESQL = @UPDATESQL + ' SET		사업단코드	= B.사업단 '
	SELECT @UPDATESQL = @UPDATESQL + '			,본부코드	= B.본부 '
	SELECT @UPDATESQL = @UPDATESQL + '			,지점코드	= B.지점 '
	SELECT @UPDATESQL = @UPDATESQL + '			,센터코드	= B.센터 '
	SELECT @UPDATESQL = @UPDATESQL + '			,팀코드		= B.팀 '
	SELECT @UPDATESQL = @UPDATESQL + '			,사업단명	= B.사업단명 '
	SELECT @UPDATESQL = @UPDATESQL + '			,본부명		= B.본부명 '
	SELECT @UPDATESQL = @UPDATESQL + '			,지점명		= ISNULL(B.지점명,'''') '
	SELECT @UPDATESQL = @UPDATESQL + '			,센터명		= ISNULL(B.센터명,'''') '
	SELECT @UPDATESQL = @UPDATESQL + '			,팀명		= ISNULL(B.팀명,'''') '
	SELECT @UPDATESQL = @UPDATESQL + '			,순서3		= B.순서3 '
	SELECT @UPDATESQL = @UPDATESQL + ' FROM		#계약_장기신계약업로드_자료 AS A '
	SELECT @UPDATESQL = @UPDATESQL + ' INNER JOIN '
	SELECT @UPDATESQL = @UPDATESQL + '			#사원마스터 AS B '
	SELECT @UPDATESQL = @UPDATESQL + ' ON		A.사원코드 = B.사원코드'
	
	
	-- 회사계 집계 SELECT INTO 쿼리 문장(PART 1)----------------------------------------------------------------------------------------------------------
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + ' SELECT	'''' AS 사업단코드,'''' AS 본부코드, '''' AS 지점코드, '''' AS 센터코드, '''' AS 팀코드 '
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '			,''회사계'' AS 사업단명,'''' AS 본부명, '''' AS 지점명, '''' AS 센터명, '''' AS 팀명, '''' AS 사원코드 '

	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '			,(SELECT SUM(재적수) FROM #조직별재적) AS 재적 '
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '          ,(SELECT SUM(전체_유실적) FROM #계약_신계약_유실적자료) AS 실적전체인원 '
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '			,CONVERT(NUMERIC(18, 1), 0.0) AS 실적전체율 '
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '			,COUNT(사원코드) AS 실적장기인원 '
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '			,CONVERT(NUMERIC(18, 1), 0.0) AS 실적장기율 '
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '			,CONVERT(NUMERIC(18, 0), 0) AS 인당생산성 '
	
	-- 회사계 집계 SELECT INTO 쿼리 문장(PART 2)
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0)      ) AS 당일_전체_월납P '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(생보전체_월납P), 0)  ) AS 당일_생보전체_월납P '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(손보전체_월납P), 0)  ) AS 당일_손보전체_월납P '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			,ISNULL(SUM(전체_건수), 0) AS 전체_건수 '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_보험료), 0)) AS 전체_보험료 '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0)) AS 전체_월납P '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납환산P), 0)) AS 전체_월납환산P '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 0 AS 순서4 '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + ' INTO		#회사 '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + ' FROM		#계약_장기신계약업로드_자료 '

	-- 회사계 집계 UPDATE 쿼리 문장
	SELECT @UPDATESQL01 = @UPDATESQL01 + ' UPDATE	A'
	SELECT @UPDATESQL01 = @UPDATESQL01 + ' SET		실적전체율 = CONVERT(NUMERIC(18, 2), ROUND((실적전체인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL01 = @UPDATESQL01 + '			,실적장기율 = CONVERT(NUMERIC(18, 2), ROUND((실적장기인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL01 = @UPDATESQL01 + '			,인당생산성 = CASE WHEN ISNULL(실적장기인원, 0) = 0 THEN 0 ELSE FLOOR(ISNULL(전체_월납P, 0) / ISNULL(실적장기인원, 0)) END '
	SELECT @UPDATESQL01 = @UPDATESQL01 + ' FROM		#회사 A '
    -- 회사계 end ---------------------------------------------------------------------------------------------------------------------------------------------


	-- 사업단별 집계 SELECT INTO 쿼리 문장(PART 1) ---------------------------------------------------------------------------------------------------------------
	
	declare @SAUPSELSQL01  varchar(max) = '',
	        @SAUPSELSQL02  varchar(max) = '',
			@UPDATESQL01_SA varchar(max)= '',
			@UPDATESQL01_SA_1 varchar(max)='',
			@UPDATESQL01_SA_2 varchar(max)=''

	SELECT @SAUPSELSQL01 = @SAUPSELSQL01 + ' SELECT	A.사업단 AS 사업단코드, '''' AS 본부코드, '''' AS 지점코드, '''' AS 센터코드, '''' AS 팀코드 '
	SELECT @SAUPSELSQL01 = @SAUPSELSQL01 + '			,A.사업단명 ,'''' 본부명, '''' AS 지점명, '''' AS 센터명, '''' AS 팀명, '''' AS 사원코드 '
	SELECT @SAUPSELSQL01 = @SAUPSELSQL01 + '			,0 AS 재적 '
	SELECT @SAUPSELSQL01 = @SAUPSELSQL01 + '			,0 AS 실적전체인원 '
	SELECT @SAUPSELSQL01 = @SAUPSELSQL01 + '			,CONVERT(NUMERIC(18, 1), 0.0) AS 실적전체율 '
	SELECT @SAUPSELSQL01 = @SAUPSELSQL01 + '			,0 AS 실적장기인원 '
	SELECT @SAUPSELSQL01 = @SAUPSELSQL01 + '			,CONVERT(NUMERIC(18, 1), 0.0) AS 실적장기율 '
	SELECT @SAUPSELSQL01 = @SAUPSELSQL01 + '			,CONVERT(NUMERIC(18, 0), 0) AS 인당생산성 '

	-- 사업단별 집계 SELECT INTO 쿼리 문장(PART 2)
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0)      ) AS 당일_전체_월납P '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(생보전체_월납P), 0)  ) AS 당일_생보전체_월납P '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(손보전체_월납P), 0)  ) AS 당일_손보전체_월납P '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			,ISNULL(SUM(전체_건수), 0) AS 전체_건수 '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_보험료), 0)) AS 전체_보험료 '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0)) AS 전체_월납P '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납환산P), 0)) AS 전체_월납환산P '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 1 AS 순서4 '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + ' INTO		#사업단 '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + ' FROM		(SELECT	사업단, 사업단명 '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			 FROM	#조직별재적 '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			 WHERE	사업단 LIKE ''' + @n사업단코드 + '%'' '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			 GROUP BY 사업단, 사업단명) AS A '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + ' LEFT OUTER JOIN '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			#계약_장기신계약업로드_자료 AS B '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + ' ON		A.사업단 = B.사업단코드 '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			AND B.사업단코드 LIKE ''' + @n사업단코드 + '%'' '
	/*SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + ' LEFT OUTER JOIN '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			(SELECT	사업단코드 '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '					,SUM(전일_전체_월납P) AS 전일_전체_월납P '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '					,SUM(전일_생보전체_월납P) AS 전일_생보전체_월납P '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '					,SUM(전일_손보전체_월납P) AS 전일_손보전체_월납P '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			 FROM	#계약_장기신계약업로드_전일_자료 '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			 WHERE	사업단코드 LIKE ''' + @n사업단코드 + '%'' '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + '			 GROUP BY 사업단코드) AS C '
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + ' ON		B.사업단코드 = C.사업단코드 ' */
	SELECT @SAUPSELSQL02 = @SAUPSELSQL02 + ' GROUP BY A.사업단, A.사업단명 ' --, 전일_전체_월납P, 전일_생보전체_월납P, 전일_손보전체_월납P '

	-- 사업단별 집계 UPDATE 쿼리 문장
	SELECT @UPDATESQL01_SA = @UPDATESQL01_SA + ' UPDATE	A '
	SELECT @UPDATESQL01_SA = @UPDATESQL01_SA + ' SET		재적 = (SELECT SUM(재적수) FROM #조직별재적 WHERE 사업단 = A.사업단코드) '
	SELECT @UPDATESQL01_SA = @UPDATESQL01_SA + '			,실적전체인원 = ISNULL((SELECT SUM(전체_유실적) FROM #계약_신계약_유실적자료 WHERE 사업단코드 = A.사업단코드),0) ' 
	SELECT @UPDATESQL01_SA = @UPDATESQL01_SA + '			,실적장기인원 = (SELECT COUNT(사원코드) FROM #계약_장기신계약업로드_자료 WHERE 사업단코드 = A.사업단코드) '
	SELECT @UPDATESQL01_SA = @UPDATESQL01_SA + ' FROM		#사업단 A '

	SELECT @UPDATESQL01_SA_1 = @UPDATESQL01_SA_1 + ' UPDATE	A '
	SELECT @UPDATESQL01_SA_1 = @UPDATESQL01_SA_1 + ' SET		실적전체율 = CONVERT(NUMERIC(18, 2), ROUND((실적전체인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL01_SA_1 = @UPDATESQL01_SA_1 + '			,실적장기율 = CONVERT(NUMERIC(18, 2), ROUND((실적장기인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL01_SA_1 = @UPDATESQL01_SA_1 + '			,인당생산성 = CASE WHEN ISNULL(실적장기인원, 0) = 0 THEN 0 ELSE FLOOR(ISNULL(전체_월납P, 0) / ISNULL(실적장기인원, 0)) END '
	SELECT @UPDATESQL01_SA_1 = @UPDATESQL01_SA_1 + ' FROM		#사업단 A '

	SELECT @UPDATESQL01_SA_2 = @UPDATESQL01_SA_2 + ' UPDATE	A '
	SELECT @UPDATESQL01_SA_2 = @UPDATESQL01_SA_2 + ' SET		순서3 = B.순서3 '
	SELECT @UPDATESQL01_SA_2 = @UPDATESQL01_SA_2 + ' FROM		#사업단 A '
	SELECT @UPDATESQL01_SA_2 = @UPDATESQL01_SA_2 + '			INNER JOIN #점포 AS B '
	SELECT @UPDATESQL01_SA_2 = @UPDATESQL01_SA_2 + '			ON A.사업단코드 = B.점포코드 '
	-- 사업단별 종료 ----------------------------------------------------------------------------------------------------------------------------------------------------------------------


	-- 본부별 집계 SELECT INTO 쿼리 문장(PART 1) ---------------------------------------------------------------------------------------------------------------
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + ' SELECT	A.사업단 as 사업단코드, A.본부 AS 본부코드, '''' AS 지점코드, '''' AS 센터코드, '''' AS 팀코드 '
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,A.사업단명 ,A.본부명, '''' AS 지점명, '''' AS 센터명, '''' AS 팀명, '''' AS 사원코드 '
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,0 AS 재적 '
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,0 AS 실적전체인원 '
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,CONVERT(NUMERIC(18, 1), 0.0) AS 실적전체율 '
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,0 AS 실적장기인원 '
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,CONVERT(NUMERIC(18, 1), 0.0) AS 실적장기율 '
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,CONVERT(NUMERIC(18, 0), 0) AS 인당생산성 '

	-- 본부별 집계 SELECT INTO 쿼리 문장(PART 2)
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0)      ) AS 당일_전체_월납P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(생보전체_월납P), 0)  ) AS 당일_생보전체_월납P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(손보전체_월납P), 0)  ) AS 당일_손보전체_월납P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			,ISNULL(SUM(전체_건수), 0) AS 전체_건수 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_보험료), 0)) AS 전체_보험료 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0)) AS 전체_월납P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납환산P), 0)) AS 전체_월납환산P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 2 AS 순서4 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + ' INTO		#본부 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + ' FROM		(SELECT	사업단, 사업단명, 본부, 본부명 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			 FROM	#조직별재적 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			 WHERE	본부 LIKE ''' + @n본부코드 + '%'' '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			 GROUP BY 사업단 ,사업단명, 본부, 본부명) AS A '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + ' LEFT OUTER JOIN '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			#계약_장기신계약업로드_자료 AS B '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + ' ON		A.본부 = B.본부코드 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			AND B.본부코드 LIKE ''' + @n본부코드 + '%'' '
	/*SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + ' LEFT OUTER JOIN '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			(SELECT	본부코드 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '					,SUM(전일_전체_월납P) AS 전일_전체_월납P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '					,SUM(전일_생보전체_월납P) AS 전일_생보전체_월납P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '					,SUM(전일_손보전체_월납P) AS 전일_손보전체_월납P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			 FROM	#계약_장기신계약업로드_전일_자료 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			 WHERE	본부코드 LIKE ''' + @n본부코드 + '%'' '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			 GROUP BY 본부코드) AS C '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + ' ON		B.본부코드 = C.본부코드 ' */
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + ' GROUP BY A.사업단, A.사업단명, A.본부, A.본부명 ' --, 전일_전체_월납P, 전일_생보전체_월납P, 전일_손보전체_월납P '

	-- 본부별 집계 UPDATE 쿼리 문장
	SELECT @UPDATESQL02 = @UPDATESQL02 + ' UPDATE	A '
	SELECT @UPDATESQL02 = @UPDATESQL02 + ' SET		재적 = (SELECT SUM(재적수) FROM #조직별재적 WHERE 본부 = A.본부코드) '
	SELECT @UPDATESQL02 = @UPDATESQL02 + '			,실적전체인원 = ISNULL((SELECT SUM(전체_유실적) FROM #계약_신계약_유실적자료 WHERE 본부코드 = A.본부코드),0) ' 
	SELECT @UPDATESQL02 = @UPDATESQL02 + '			,실적장기인원 = (SELECT COUNT(사원코드) FROM #계약_장기신계약업로드_자료 WHERE 본부코드 = A.본부코드) '
	SELECT @UPDATESQL02 = @UPDATESQL02 + ' FROM		#본부 A '

	SELECT @UPDATESQL02_1 = @UPDATESQL02_1 + ' UPDATE	A '
	SELECT @UPDATESQL02_1 = @UPDATESQL02_1 + ' SET		실적전체율 = CONVERT(NUMERIC(18, 2), ROUND((실적전체인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL02_1 = @UPDATESQL02_1 + '			,실적장기율 = CONVERT(NUMERIC(18, 2), ROUND((실적장기인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL02_1 = @UPDATESQL02_1 + '			,인당생산성 = CASE WHEN ISNULL(실적장기인원, 0) = 0 THEN 0 ELSE FLOOR(ISNULL(전체_월납P, 0) / ISNULL(실적장기인원, 0)) END '
	SELECT @UPDATESQL02_1 = @UPDATESQL02_1 + ' FROM		#본부 A '

	SELECT @UPDATESQL02_2 = @UPDATESQL02_2 + ' UPDATE	A '
	SELECT @UPDATESQL02_2 = @UPDATESQL02_2 + ' SET		순서3 = B.순서3 '
	SELECT @UPDATESQL02_2 = @UPDATESQL02_2 + ' FROM		#본부 A '
	SELECT @UPDATESQL02_2 = @UPDATESQL02_2 + '			INNER JOIN #점포 AS B '
	SELECT @UPDATESQL02_2 = @UPDATESQL02_2 + '			ON A.본부코드 = B.점포코드 '
	-- 본부 ----------------------------------------------------------------------------------------------------------------------------------------------------------------------




	-- 지점별 집계 SELECT INTO 쿼리 문장(PART 1)
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + ' SELECT	A.사업단 as 사업단코드, A.본부 AS 본부코드, A.지점 AS 지점코드, '''' AS 센터코드, '''' AS 팀코드 '
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			,A.사업단명 ,A.본부명, A.지점명, '''' 센터명, '''' AS 팀명, '''' AS 사원코드 '
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			,0 AS 재적 '
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			,0 AS 실적전체인원 '
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			,CONVERT(NUMERIC(18, 1), 0.0) AS 실적전체율 '
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			,0 AS 실적장기인원 '
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			,CONVERT(NUMERIC(18, 1), 0.0) AS 실적장기율 '
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			,CONVERT(NUMERIC(18, 0), 0) AS 인당생산성 '

	-- 지점별 집계 SELECT INTO 쿼리 문장(PART 2)
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0) ) AS 당일_전체_월납P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(생보전체_월납P), 0)  ) AS 당일_생보전체_월납P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(손보전체_월납P), 0)  ) AS 당일_손보전체_월납P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			,ISNULL(SUM(전체_건수), 0) AS 전체_건수 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_보험료), 0)) AS 전체_보험료 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0)) AS 전체_월납P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납환산P), 0)) AS 전체_월납환산P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 3 AS 순서4 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' INTO		#지점 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' FROM		(SELECT	사업단, 사업단명, 본부, 본부명,   지점, 지점명 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 FROM	#조직별재적 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 WHERE	사업단 LIKE ''' + @n사업단코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 AND	본부 LIKE ''' + @n본부코드 + '%'' ' 
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 AND	지점 LIKE ''' + @n지점코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 GROUP BY 사업단, 사업단명, 본부, 본부명,  지점, 지점명) AS A '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' LEFT OUTER JOIN '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			#계약_장기신계약업로드_자료 AS B '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' ON		A.사업단 = B.사업단코드 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' AND		A.본부 = B.본부코드 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' AND		A.지점 = B.지점코드 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' AND		B.사업단코드 LIKE ''' + @n사업단코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' AND		B.본부코드 LIKE ''' + @n본부코드 + '%'' ' 
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' AND		B.지점코드 LIKE ''' + @n지점코드 + '%'' '
	/*SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' LEFT OUTER JOIN '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			(SELECT	사업단코드, 본부코드, 지점코드 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '					,SUM(전일_전체_월납P) AS 전일_전체_월납P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '					,SUM(전일_생보전체_월납P) AS 전일_생보전체_월납P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '					,SUM(전일_손보전체_월납P) AS 전일_손보전체_월납P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 FROM	#계약_장기신계약업로드_전일_자료 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 WHERE	사업단코드 LIKE ''' + @n사업단코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 AND	본부코드   LIKE ''' + @n본부코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 AND	지점코드   LIKE ''' + @n지점코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 GROUP BY 사업단코드, 본부코드, 지점코드) AS C '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' ON		B.사업단코드 = C.사업단코드 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' AND		B.본부코드 = C.본부코드 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' AND		B.지점코드 = C.지점코드 '*/
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' GROUP BY A.사업단, A.사업단명, A.본부, A.본부명, A.지점, A.지점명 ' --, 전일_전체_월납P, 전일_생보전체_월납P, 전일_손보전체_월납P '

	-- 지점별 집계 UPDATE 쿼리 문장
	SELECT @UPDATESQL04 = @UPDATESQL04 + ' UPDATE	A '
	SELECT @UPDATESQL04 = @UPDATESQL04 + ' SET		재적 = (SELECT SUM(재적수) FROM #조직별재적 WHERE 사업단 = A.사업단코드 AND 본부 = A.본부코드 AND 지점 = A.지점코드) '
	SELECT @UPDATESQL04 = @UPDATESQL04 + '			,실적전체인원 = ISNULL((SELECT SUM(전체_유실적) FROM #계약_신계약_유실적자료 WHERE 사업단코드 = A.사업단코드 AND 본부코드 = A.본부코드 AND 지점코드 = A.지점코드),0)' 
	SELECT @UPDATESQL04 = @UPDATESQL04 + '			,실적장기인원 = (SELECT COUNT(사원코드) FROM #계약_장기신계약업로드_자료 WHERE 사업단코드 = A.사업단코드 AND 본부코드 = A.본부코드 AND 지점코드 = A.지점코드) '
	SELECT @UPDATESQL04 = @UPDATESQL04 + ' FROM		#지점 A '

	SELECT @UPDATESQL04_1 = @UPDATESQL04_1 + ' UPDATE	A '
	SELECT @UPDATESQL04_1 = @UPDATESQL04_1 + ' SET		실적전체율 = CONVERT(NUMERIC(18, 2), ROUND((실적전체인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL04_1 = @UPDATESQL04_1 + '			,실적장기율 = CONVERT(NUMERIC(18, 2), ROUND((실적장기인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL04_1 = @UPDATESQL04_1 + '			,인당생산성 = CASE WHEN ISNULL(실적장기인원, 0) = 0 THEN 0 ELSE FLOOR(ISNULL(전체_월납P, 0) / ISNULL(실적장기인원, 0)) END '
	SELECT @UPDATESQL04_1 = @UPDATESQL04_1 + ' FROM		#지점 A '

	SELECT @UPDATESQL04_2 = @UPDATESQL04_2 + ' UPDATE	A '
	SELECT @UPDATESQL04_2 = @UPDATESQL04_2 + ' SET		순서3 = B.순서3 '
	SELECT @UPDATESQL04_2 = @UPDATESQL04_2 + ' FROM		#지점 A '
	SELECT @UPDATESQL04_2 = @UPDATESQL04_2 + ' INNER JOIN '
	SELECT @UPDATESQL04_2 = @UPDATESQL04_2 + '			#점포 AS B '
	SELECT @UPDATESQL04_2 = @UPDATESQL04_2 + ' ON		A.지점코드 = B.점포코드 '

	/*
	-- 팀별 집계 SELECT INTO 쿼리 문장(PART 1) ---------------------------------------------------------------------------------------------------------------------------------
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + ' SELECT		A.본부 AS 본부코드, A.지사 AS 지사코드, A.지점 AS 지점코드, A.팀 AS 팀코드 '
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			,A.본부명, A.지사명, A.지점명, A.팀명, '''' AS 사원코드 '
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			,0 AS 재적 '
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			,0 AS 실적전체인원 '
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			,CONVERT(NUMERIC(18, 2), 0.0) AS 실적전체율 '
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			,0 AS 실적장기인원 '
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			,CONVERT(NUMERIC(18, 2), 0.0) AS 실적장기율 '
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			,CONVERT(NUMERIC(18, 0), 0) AS 인당생산성 '

	
	-- 팀별 집계 SELECT INTO 쿼리 문장(PART 2)
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0) - ISNULL(전일_전체_월납P, 0)) AS 당일_전체_월납P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(생보전체_월납P), 0) - ISNULL(전일_생보전체_월납P, 0)) AS 당일_생보전체_월납P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(손보전체_월납P), 0) - ISNULL(전일_손보전체_월납P, 0)) AS 당일_손보전체_월납P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			,ISNULL(SUM(전체_건수), 0) AS 전체_건수 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_보험료), 0)) AS 전체_보험료 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0)) AS 전체_월납P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납환산P), 0)) AS 전체_월납환산P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 4 AS 순서4 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' INTO		#팀 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' FROM		(SELECT	본부, 본부명, 지사, 지사명, 지점, 지점명, 팀, 팀명 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 FROM	#조직별재적 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 WHERE	본부 LIKE ''' + @n본부코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 AND	지사 LIKE ''' + @n지사코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 AND	지점 LIKE ''' + @n지점코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 AND	팀 LIKE ''' + @n팀코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 GROUP BY 본부, 본부명, 지사, 지사명, 지점, 지점명, 팀, 팀명) AS A '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' LEFT OUTER JOIN '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			#계약_장기신계약업로드_자료 AS B '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' ON			A.본부 = B.본부코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' AND		A.지사 = B.지사코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' AND		A.지점 = B.지점코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' AND		A.팀 = B.팀코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' AND		B.본부코드 LIKE ''' + @n본부코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' AND		B.지사코드 LIKE ''' + @n지사코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' AND		B.지점코드 LIKE ''' + @n지점코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' AND		B.팀코드 LIKE ''' + @n팀코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' LEFT OUTER JOIN '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			(SELECT	본부코드, 지사코드, 지점코드, 팀코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '					,SUM(전일_전체_월납P) AS 전일_전체_월납P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '					,SUM(전일_생보전체_월납P) AS 전일_생보전체_월납P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '					,SUM(전일_손보전체_월납P) AS 전일_손보전체_월납P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 FROM	#계약_장기신계약업로드_전일_자료 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 WHERE	본부코드 LIKE ''' + @n본부코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 AND	지사코드 LIKE ''' + @n지사코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 AND	지점코드 LIKE ''' + @n지점코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 AND	팀코드 LIKE ''' + @n팀코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 GROUP BY 본부코드, 지사코드, 지점코드, 팀코드) AS C '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' ON			B.본부코드 = C.본부코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' AND		B.지사코드 = C.지사코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' AND		B.지점코드 = C.지점코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' AND		B.팀코드 = C.팀코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' GROUP BY A.본부, A.본부명, A.지사, A.지사명, A.지점, A.지점명, A.팀, A.팀명, 전일_전체_월납P, 전일_생보전체_월납P, 전일_손보전체_월납P '

	-- 팀별 집계 Update 쿼리 문장
	SELECT @UPDATESQL05 = @UPDATESQL05 + ' UPDATE	A '
	SELECT @UPDATESQL05 = @UPDATESQL05 + ' SET		재적 = (SELECT SUM(재적수) FROM #조직별재적 WHERE 본부 = A.본부코드 AND 지사 = A.지사코드 AND 지점 = A.지점코드 AND 팀 = A.팀코드) '
	SELECT @UPDATESQL05 = @UPDATESQL05 + '			,실적전체인원 = ISNULL((SELECT SUM(전체_유실적) FROM #계약_신계약_유실적자료 WHERE 본부코드 = A.본부코드 AND 지사코드 = A.지사코드 AND 지점코드 = A.지점코드 AND 팀코드 = A.팀코드),0) ' 
	SELECT @UPDATESQL05 = @UPDATESQL05 + '			,실적장기인원 = (SELECT COUNT(사원코드) FROM #계약_장기신계약업로드_자료 WHERE 본부코드 = A.본부코드 AND 지사코드 = A.지사코드 AND 지점코드 = A.지점코드 AND 팀코드 = A.팀코드) '
	SELECT @UPDATESQL05 = @UPDATESQL05 + ' FROM		#팀 A '

	SELECT @UPDATESQL05_1 = @UPDATESQL05_1 + ' UPDATE	A '
	SELECT @UPDATESQL05_1 = @UPDATESQL05_1 + ' SET		실적전체율 = CONVERT(NUMERIC(18, 2), ROUND((실적전체인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL05_1 = @UPDATESQL05_1 + '			,실적장기율 = CONVERT(NUMERIC(18, 2), ROUND((실적장기인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL05_1 = @UPDATESQL05_1 + '			,인당생산성 = CASE WHEN ISNULL(실적장기인원, 0) = 0 THEN 0 ELSE FLOOR(ISNULL(전체_월납P, 0) / ISNULL(실적장기인원, 0)) END '
	SELECT @UPDATESQL05_1 = @UPDATESQL05_1 + ' FROM		#팀 A '

	SELECT @UPDATESQL05_2 = @UPDATESQL05_2 + ' UPDATE	A '
	SELECT @UPDATESQL05_2 = @UPDATESQL05_2 + ' SET		순서3 = B.순서3 '
	SELECT @UPDATESQL05_2 = @UPDATESQL05_2 + ' FROM		#팀 A '
	SELECT @UPDATESQL05_2 = @UPDATESQL05_2 + '			INNER JOIN #점포 AS B '
	SELECT @UPDATESQL05_2 = @UPDATESQL05_2 + '			ON A.팀코드 = B.점포코드 '
	*/
	/*
	PRINT '계약업로드 자료 집계용 Table 생성 쿼리 문장'
	PRINT @CREATESQL01 
	PRINT @SUBCREATESQL01 
	PRINT @CREATESQL02											-- 계약업로드 자료 집계용 Table 생성 쿼리 문장
	
	PRINT '계약 업로드 자료 집계 Insert -> Select 쿼리'
	PRINT @INSERTSQL01 
	PRINT @SUBINSERTSQL01 
	PRINT @INSERTSQL02
	PRINT @SELECTSQL01 
	PRINT @SUBSELECTSQL01 
	PRINT @SUBSELECTSQL02 
	PRINT @SUBSELECTSQL03 
	PRINT @SELECTSQL02	-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장
	PRINT @UPDATESQL																		-- 계약 업로드 자료에 조직코드 및 조직명 Update 쿼리 문장
	
	PRINT '회사계 집계 Select into 쿼리 문장'
	PRINT @ALLSELSQL01 
	PRINT @SUBSELSQL01 
	PRINT @SUBSELSQL02 
	PRINT @SUBSELSQL03 
	PRINT @ALLSELSQL02		-- 회사계 집계 Select into 쿼리 문장
	PRINT @UPDATESQL01																	-- 회사계 집계 Update 쿼리 문장
	
	PRINT '본부별 집계 Select into 쿼리 문장'
	PRINT @BONBUSELSQL01 
	PRINT @SUBSELSQL01 
	PRINT @SUBSELSQL02 
	PRINT @SUBSELSQL03 
	PRINT @BONBUSELSQL02	-- 본부별 집계 Select into 쿼리 문장
	
	PRINT @UPDATESQL02
	PRINT @UPDATESQL02_1
	PRINT @UPDATESQL02_2						-- 본부별 집계 Update 쿼리 문장
		
	PRINT '지사별 집계 Select into 쿼리 문장'
	PRINT @JISASELSQL01 
	PRINT @SUBSELSQL01 
	PRINT @SUBSELSQL02 
	PRINT @SUBSELSQL03 
	PRINT @JISASELSQL02		-- 지사별 집계 Select into 쿼리 문장
	
	PRINT @UPDATESQL03
	PRINT @UPDATESQL03_1
	PRINT @UPDATESQL03_2						-- 지사별 집계 Update 쿼리 문장
		
	PRINT '지점별 집계 Select into 쿼리 문장' 
	PRINT @JIJUMSELSQL01 
	PRINT @SUBSELSQL01 
	PRINT @SUBSELSQL02 
	PRINT @SUBSELSQL03 
	PRINT @JIJUMSELSQL02	-- 지점별 집계 Select into 쿼리 문장
	PRINT @UPDATESQL04
	PRINT @UPDATESQL04_1
	PRINT @UPDATESQL04_2						-- 지점별 집계 Update 쿼리 문장
		
	PRINT '팀별 집계 Select into 쿼리 문장'
	PRINT @TEAMSELSQL01 
	PRINT @SUBSELSQL01 
	PRINT @SUBSELSQL02 
	PRINT @SUBSELSQL03 
	PRINT @TEAMSELSQL02		-- 팀별 집계 Select into 쿼리 문장
	PRINT @UPDATESQL05
	PRINT @UPDATESQL05_1
	PRINT @UPDATESQL05_2						-- 팀별 집계 Update 쿼리 문장
	 
	PRINT  ' ' + 'select * from ('
	PRINT  ' ' + '	select * from #본부 '
	PRINT  ' ' + '	union '
	PRINT  ' ' + '	select * from #지사 '
	PRINT  ' ' + '	union '
	PRINT  ' ' + '	select * from #지점 '
	PRINT  ' ' + '	union '
	PRINT  ' ' + '	select * from #팀 '
	PRINT  ' ' + '	union '
	PRINT  ' ' + '	select * from #회사 '
	PRINT  ' ' + ') AA '
	PRINT  ' ' + 'order by 순서3, 순서4'															-- 전체 결과 쿼리 문장
	*/
	 

	-- 변수에 담은 전체 쿼리 한 번에 실행
	EXEC
	(
		@CREATESQL01 + @SUBCREATESQL01 + @CREATESQL02											-- 계약업로드 자료 집계용 Table 생성 쿼리 문장

		+ ' ' + @INSERTSQL01 + @SUBINSERTSQL01 + @INSERTSQL02
		+ @SELECTSQL01 + @SUBSELECTSQL01 + @SUBSELECTSQL02 + @SUBSELECTSQL03 + @SELECTSQL02		-- 계약 업로드 자료 집계 Insert -> Select 쿼리 문장
		+ ' ' + @UPDATESQL																		-- 계약 업로드 자료에 조직코드 및 조직명 Update 쿼리 문장

		+ ' ' + @ALLSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @ALLSELSQL02		-- 회사계 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL01																	-- 회사계 집계 Update 쿼리 문장

        + ' ' + @SAUPSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @SAUPSELSQL02	    -- 사업단별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL01_SA + ' ' + @UPDATESQL01_SA_1 + ' ' + @UPDATESQL01_SA_2				-- 사업단별 집계 Update 쿼리 문장

		+ ' ' + @BONBUSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @BONBUSELSQL02	-- 본부별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL02 + ' ' + @UPDATESQL02_1 + ' ' + @UPDATESQL02_2						-- 본부별 집계 Update 쿼리 문장

		+ ' ' + @JIJUMSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JIJUMSELSQL02	-- 지점별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL04 + ' ' + @UPDATESQL04_1 + ' ' + @UPDATESQL04_2						-- 지점별 집계 Update 쿼리 문장

		--+ ' ' + @TEAMSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @TEAMSELSQL02		-- 팀별 집계 Select into 쿼리 문장
		--+ ' ' + @UPDATESQL05 + ' ' + @UPDATESQL05_1 + ' ' + @UPDATESQL05_2						-- 팀별 집계 Update 쿼리 문장
		
		+ ' ' + 'SELECT *, ''1'' sup_사업단,''1'' sup_본부,''1'' sup_지점,''1'' sup_센터,''1'' sup_팀 FROM ('
		+ ' ' + '	SELECT * FROM #사업단 WHERE 순서3 <> 0 '
		+ ' ' + '	UNION '
		+ ' ' + '	SELECT * FROM #본부 WHERE 순서3 <> 0'
		+ ' ' + '	UNION '
		+ ' ' + '	SELECT * FROM #지점 WHERE 순서3 <> 0'
		+ ' ' + '	UNION '
		+ ' ' + '	SELECT * FROM #회사 '
		+ ' ' + ') AA '
		+ ' ' + 'ORDER BY 순서3, 순서4'															-- 전체 결과 쿼리 문장

		+ ' ' + 'DROP TABLE #사원마스터;'
		+ ' ' + 'DROP TABLE #점포;'
		+ ' ' + 'DROP TABLE #조직별재적;'
		+ ' ' + 'DROP TABLE #계약_장기신계약업로드;'
		--+ ' ' + 'DROP TABLE #계약_장기신계약업로드_전일_자료;'
		+ ' ' + 'DROP TABLE #계약_장기신계약업로드_자료;'
		+ ' ' + 'DROP TABLE #계약_신계약_유실적자료;'
		+ ' ' + 'DROP TABLE #회사;'
		+ ' ' + 'DROP TABLE #사업단;'
		+ ' ' + 'DROP TABLE #지점;'
		+ ' ' + 'DROP TABLE #본부;'
	)

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
