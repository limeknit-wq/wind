-- =============================================
-- Author:		오종민
-- Create date: 2016.05.31
-- Description:	신계약 접수정산(총괄), 보험사별 - 장기 보험

-- exec P_NewReceiptionCalc_장기신계약접수정산총괄_조회 '0000000001', '20190201', '20190211', '접수'
-- exec P_NewReceiptionCalc_장기신계약접수정산총괄_조회 '0000000008', '20171201', '20171211', '접수'
-- exec P_NewReceiptionCalc_장기신계약접수정산총괄_조회 '0000000001', '20170201', '20170213', '', '201702'
-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionCalc_장기신계약접수정산총괄_조회](
	@점포코드		VARCHAR(10) = ''
	,@계약시작일자	VARCHAR(8)	= ''
	,@계약종료일자	VARCHAR(8)	= ''
	,@접수상태		VARCHAR(10)	= ''
	,@업적년월		VARCHAR(6)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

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

		, @n본부코드		VARCHAR(10)		= ''
		, @n지사코드		VARCHAR(10)		= ''
		, @n지점코드		VARCHAR(10)		= ''
		, @n팀코드			VARCHAR(10)		= ''

	SELECT	@계약시작일자	= ISNULL(@계약시작일자, '00000000')
	SELECT	@계약종료일자	= ISNULL(@계약종료일자, '99991231')
	SELECT	@계약종료전일자	= CONVERT(VARCHAR(8), DATEADD(DD, -1, @계약종료일자), 112)

	-- 해당 검색한 점포의 본부, 지사, 지점, 팀 각 코드 구하기
	SELECT	@n본부코드		= ISNULL(본부, '')
			, @n지사코드	= ISNULL(지사, '')
			, @n지점코드	= ISNULL(지점, '')
			, @n팀코드		= ISNULL(팀, '')
	FROM	점포마스터_시점별V
	WHERE	점포코드 = @점포코드
	AND		LEFT(@계약종료일자, 6) BETWEEN 시작년월 AND 종료년월


	CREATE TABLE #계약_장기신계약업로드(
		본부코드		VARCHAR(10)
		,지사코드		VARCHAR(10)
		,지점코드		VARCHAR(10)
		,팀코드			VARCHAR(10)

		,본부명			VARCHAR(50)
		,지사명			VARCHAR(50)
		,지점명			VARCHAR(50)
		,팀명			VARCHAR(50)

		,보험사코드		VARCHAR(10)
		,보험사명		VARCHAR(50)
		,보험료			NUMERIC(18, 0)
		,월납P			NUMERIC(18, 0)
		,월납환산P		NUMERIC(18, 0)
		,환산성적		NUMERIC(18, 0)
		,모집사원코드	VARCHAR(10)

		,순서3			NUMERIC(18, 0)
		,순서4			INT
	)


	CREATE TABLE #계약_일반계약업로드_자료(
		본부코드	VARCHAR(10)
		,지사코드	VARCHAR(10)
		,지점코드	VARCHAR(10)
		,팀코드		VARCHAR(10)
		,사원코드	VARCHAR(10)
	)

	CREATE TABLE #계약_자동차신계약업로드_자료(
		본부코드	VARCHAR(10)
		,지사코드	VARCHAR(10)
		,지점코드	VARCHAR(10)
		,팀코드		VARCHAR(10)
		,사원코드	VARCHAR(10)
	)


	CREATE TABLE #계약_장기신계약업로드_전일(
		본부코드		VARCHAR(10)
		,지사코드		VARCHAR(10)
		,지점코드		VARCHAR(10)
		,팀코드			VARCHAR(10)

		,보험사코드		VARCHAR(10)
		,월납P			NUMERIC(18, 0)
		,모집사원코드	VARCHAR(10)
	)

	CREATE TABLE #계약_장기신계약업로드_전일_자료(
		본부코드				VARCHAR(10)
		,지사코드				VARCHAR(10)
		,지점코드				VARCHAR(10)
		,팀코드					VARCHAR(10)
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
	FROM	F_ORG_TOPDOWN('0000000001')
	WHERE	화면표시여부 = 'T'
	-- F_ORG_TOPDOWN_과거시점조직연동('0000000001', LEFT(@계약종료일자,6))

	-- 사원마스터V 집계 -> #사원마스터
	SELECT	A.본부, A.지사, A.지점, A.팀, A.단축본부명 AS 본부명, ISNULL(A.지사명,'') 지사명, ISNULL(A.지점명,'') 지점명, ISNULL(A.팀명,'') 팀명, A.사원코드, A.사원명, A.퇴직여부, B.순서3
	INTO	#사원마스터
	FROM	사원마스터V AS A (NOLOCK)
	INNER JOIN
			#점포 AS B
	ON		A.직상점포코드 = B.점포코드   
	CREATE NONCLUSTERED INDEX IDX_#사원마스터 ON #사원마스터(사원코드);

	--재적기준 사용인코드 -> #사원마스터
	SELECT	A.본부, A.지사, A.지점, A.팀, ISNULL(A.본부명,'') 본부명, ISNULL(A.지사명,'') 지사명, ISNULL(A.지점명,'') 지점명, ISNULL(A.팀명,'') 팀명, A.사원코드, A.사원명, J.재적수,  A.순서3
	INTO	#사원마스터V	
	FROM	F_재적기준_사용인코드_전체기준(@계약종료일자) AS J
	INNER JOIN
			#사원마스터 AS A
	ON		J.사원코드 = A.사원코드   
    CREATE NONCLUSTERED INDEX IDX_#사원마스터V ON #사원마스터V(사원코드);

	
	-- 조직별 재적 집계
	-- DROP TABLE #조직별재적
	SELECT	본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명, SUM(A.재적수) AS 재적수 
	INTO	#조직별재적
	FROM	#사원마스터V AS A
	GROUP BY 본부, 지사, 지점, 팀, 본부명, 지사명, 지점명, 팀명
	CREATE NONCLUSTERED INDEX IDX_#조직별재적 ON #조직별재적(본부,지사,지점,팀);
	 

	-- 계약업로드 기본 자료 집계
	INSERT INTO #계약_장기신계약업로드(본부코드, 지사코드, 지점코드, 팀코드
			,본부명, 지사명, 지점명, 팀명
			,보험사코드, 보험사명, 보험료, 월납P, 월납환산P, 환산성적
			,모집사원코드
			,순서3, 순서4)
	SELECT	본부 AS 본부코드, ISNULL(지사,'') AS 지사코드, ISNULL(지점,'') AS 지점코드, ISNULL(팀,'') AS 팀코드
			,ISNULL(본부명,'') 본부명, ISNULL(지사명,'') 지사명, ISNULL(지점명,'') 지점명, ISNULL(팀명,'') 팀명
			,보험사코드, 보험사명
			,ISNULL(원보험료, 0) AS 보험료, ISNULL(월납P, 0) AS 월납P
			,(CASE WHEN 납입방법 = '월납' THEN ISNULL(월납P, 0) ELSE ISNULL(월납환산P, 0) END) AS 월납환산P
			,ISNULL(환산보험료, 0) AS 환산성적
			,모집인사원코드
			,0 AS 순서3, 10 AS 순서4
	FROM	계약_장기신계약업로드_시점별조직V
	WHERE	계약일자 BETWEEN  @계약시작일자 AND @계약종료일자

	-- 일반 신계약 자료 집계
	INSERT INTO #계약_일반계약업로드_자료(본부코드, 지사코드, 지점코드, 팀코드, 사원코드)
	SELECT	'' AS 본부코드, '' AS 지사코드, '' AS 지점코드, '' AS 팀코드, 모집인사원코드 AS 사원코드
	FROM	계약_일반계약업로드_시점별조직V
	WHERE	영수일자 BETWEEN @계약시작일자 AND @계약종료일자
	GROUP BY 모집인사원코드

	-- 일반 신계약 자료에 조직코드 UPDATE
	UPDATE	A
	SET		본부코드	= B.본부
			,지사코드	= B.지사
			,지점코드	= B.지점
			,팀코드		= B.팀
	FROM	#계약_일반계약업로드_자료 AS A
	INNER JOIN
			#사원마스터V AS B
	ON		A.사원코드 = B.사원코드


	-- 자동차 신계약 자료 집계
	INSERT INTO #계약_자동차신계약업로드_자료(본부코드, 지사코드, 지점코드, 팀코드, 사원코드)
	SELECT	'' AS 본부코드, '' AS 지사코드, '' AS 지점코드, '' AS 팀코드, 모집사원코드 AS 사원코드
	FROM	계약_자동차신계약업로드_시점별조직V
	WHERE	업적년월 = @업적년월
	GROUP BY 모집사원코드

	-- 자동차 신계약 자료에 조직코드 UPDATE
	UPDATE	A
	SET		본부코드	= B.본부
			,지사코드	= B.지사
			,지점코드	= B.지점
			,팀코드	= B.팀
	FROM	#계약_자동차신계약업로드_자료 AS A
	INNER JOIN
			#사원마스터V AS B
	ON		A.사원코드 = B.사원코드


	-- 계약업로드 전일 자료 집계
	INSERT INTO #계약_장기신계약업로드_전일(본부코드, 지사코드, 지점코드, 팀코드
				, 보험사코드, 월납P, 모집사원코드)
	SELECT	본부 AS 본부코드, 지사 AS 지사코드, 지점 AS 지점코드, 팀 AS 팀코드
			,보험사코드
			,(CASE WHEN 납입방법 = '월납' THEN 월납P ELSE 0 END) AS 월납P
			,모집인사원코드
	FROM	계약_장기신계약업로드_시점별조직V
	WHERE	계약일자 BETWEEN @계약시작일자 AND @계약종료전일자

	-- 계약업로드 전일 자료 집계
	INSERT INTO #계약_장기신계약업로드_전일_자료(본부코드, 지사코드, 지점코드, 팀코드, 사원코드
			,전일_전체_월납P, 전일_생보전체_월납P, 전일_손보전체_월납P)
	SELECT	'' AS 본부코드, '' AS 지사코드, '' AS 지점코드, '' AS 팀코드, 모집사원코드 AS 사원코드
			,ISNULL(SUM(월납P), 0) AS 전일_전체_월납P
			,SUM(CASE WHEN LEFT(보험사코드, 4) = 'ISR1' THEN 월납P ELSE 0 END) AS 전일_생보전체_월납P
			,SUM(CASE WHEN LEFT(보험사코드, 4) = 'ISR2' THEN 월납P ELSE 0 END) AS 전일_손보전체_월납P
	FROM	#계약_장기신계약업로드_전일
	GROUP BY 모집사원코드

	-- 계약업로드 전일 자료에 조직코드 UPDATE
	UPDATE	A
	SET		본부코드	= B.본부
			,지사코드	= B.지사
			,지점코드	= B.지점
			,팀코드		= B.팀
	FROM	#계약_장기신계약업로드_전일_자료 AS A
	INNER JOIN
			사원마스터V AS B  -- 재직여부 상관없이 처리..2017.12.12 IC,KIM
	ON		A.사원코드 = B.사원코드

	-- 퇴사자 업데이트
	UPDATE A
	SET		본부코드	= B.본부
			,지사코드	= B.지사
			,지점코드	= B.지점
			,팀코드		= B.팀
	FROM	#계약_장기신계약업로드_전일_자료 AS A
	INNER JOIN
			사원마스터V AS B
	ON		A.사원코드 = B.사원코드
	AND		B.퇴직일자 BETWEEN @계약시작일자 AND @계약종료전일자
	WHERE	A.본부코드 = ''


	-- /// 유실적 처리 /////////////////////////////////////////////////////////////

	-- 계약업로드 기본 중간 집계용 TABLE 생성
	-- DROP TABLE #계약_신계약업로드_결과
	CREATE TABLE #계약_신계약업로드_결과(
		사원코드       		VARCHAR(10)
		,유실적건수         NUMERIC(18, 0) DEFAULT 0
		,장기_건수          NUMERIC(18, 0) DEFAULT 0
		,자동차_건수        NUMERIC(18, 0) DEFAULT 0
		,자동차유실적용건수 NUMERIC(18, 0) DEFAULT 0
		,일반_건수          NUMERIC(18, 0) DEFAULT 0
	)

	CREATE NONCLUSTERED INDEX IDX_계약_신계약업로드_결과 ON #계약_신계약업로드_결과(사원코드);
	 
	-- 장기신계약
	INSERT INTO #계약_신계약업로드_결과(사원코드, 장기_건수)
	SELECT	J.사원코드, J.전체건수 FROM DBO.F_계약_유실적_장기(@계약시작일자, @계약종료일자, @접수상태) AS J 

	-- 자동차
	INSERT INTO #계약_신계약업로드_결과(사원코드, 자동차_건수, 자동차유실적용건수) 
	SELECT	사원코드, 전체건수, 유실적용건수 FROM DBO.F_계약_유실적_자동차(@계약시작일자, @계약종료일자, LEFT(@계약종료일자, 6)) AS C

	-- 일반화재
	INSERT INTO #계약_신계약업로드_결과(사원코드, 일반_건수)
	SELECT	사원코드, 전체건수 FROM DBO.F_계약_유실적_일반(@계약시작일자, @계약종료일자, @접수상태) AS E 


	SELECT	사원코드
			,SUM(장기_건수)		AS 장기_건수
			,SUM(자동차_건수)	AS 자동차_건수
			,SUM(CASE WHEN 자동차유실적용건수 > 0 THEN 1 ELSE 0 END) AS 자동차유실적
			,SUM(일반_건수)		AS 일반_건수
	INTO	#TMP_중간집계
	FROM	#계약_신계약업로드_결과
	GROUP BY 사원코드 

	-- 계약업로드 자료 집계용 TABLE 생성
	-- DROP TABLE #계약_신계약_유실적자료
	CREATE TABLE #계약_신계약_유실적자료(
		본부코드		VARCHAR(10)
		,지사코드		VARCHAR(10)
		,지점코드		VARCHAR(10)
		,팀코드			VARCHAR(10) 

		,사원코드		VARCHAR(10) 

		,전체_유실적	INT DEFAULT 0
		,전체_실적		INT	DEFAULT 0
		,장기_실적		INT	DEFAULT 0
		,자동차_실적	INT	DEFAULT 0
		,일반_실적		INT	DEFAULT 0
	)

	-- 계약업로드 자료 집계용 TABLE INDEX 생성
	CREATE NONCLUSTERED INDEX IDX_계약_신계약업로드_자료_1 ON #계약_신계약_유실적자료(본부코드,지사코드,지점코드,팀코드,사원코드);


	INSERT INTO #계약_신계약_유실적자료(사원코드, 장기_실적, 자동차_실적, 일반_실적)
    SELECT	사원코드 	       
			,(CASE WHEN 장기_건수    > 0 THEN 1 ELSE 0 END) 장기유실적
			,(CASE WHEN 자동차유실적 > 0 THEN 1 ELSE 0 END) 자동차유실적
			,(CASE WHEN 일반_건수    > 0 THEN 1 ELSE 0 END) 일반유실적
	FROM	#TMP_중간집계

	UPDATE	A
	SET		본부코드	= B.본부
			,지사코드	= B.지사
			,지점코드	= B.지점
			,팀코드		= B.팀 
	FROM	#계약_신계약_유실적자료 AS A
	INNER JOIN
			#사원마스터 AS B
	ON		A.사원코드 = B.사원코드 
			 
	UPDATE	A
	SET		전체_실적		= (장기_실적 + 자동차_실적 + 일반_실적)
			,전체_유실적	= (CASE WHEN (장기_실적 + 자동차_실적 + 일반_실적) > 0 THEN 1 ELSE 0 END)
	FROM	#계약_신계약_유실적자료 AS A
	--//////////////////////////////////////////////////////////////////////////////////////////////////////////


	-- 현재 사용되는 보험사코드 CURSOR 생성
	DECLARE 보험사코드 CURSOR FOR

		SELECT	CD_CODE AS 보험사코드, NM_CODE AS 보험사명
		FROM	SY_HRCODE (NOLOCK)
		WHERE	CL_CODE = 'IS01'
		AND		CD_CODE <> '*'
		AND		YN_USE = 'T'
		AND		CD_CODE NOT IN ('CAR')

		UNION ALL

		SELECT	CD_CODE AS 보험사코드, NM_CODE AS 보험사명
		FROM	SY_HRCODE (NOLOCK)
		WHERE	CL_CODE = 'IS01'
		AND		CD_CODE IN ('ISR100', 'ISR200')

	OPEN 보험사코드;

	FETCH 보험사코드 INTO @보험사코드, @보험사명

	-- CURSOR로 집계된 보험사 만큼 LOOP 하여 보험사별 집계용 쿼리를 변수에 할당
	WHILE @@FETCH_STATUS <> -1
	BEGIN
		-- 계약업로드 자료 집계용 TABLE 생성에 사용될 쿼리 문장
		SELECT @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_건수		NUMERIC(18, 0)	DEFAULT 0.0'
		SELECT @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_보험료		NUMERIC(18, 0)	DEFAULT 0.0'
		SELECT @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_월납P		NUMERIC(18, 0)	DEFAULT 0.0'
		SELECT @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_월납환산P	NUMERIC(18, 0)	DEFAULT 0.0'
		SELECT @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_환산성적	NUMERIC(18, 0)	DEFAULT 0.0'
		SELECT @SUBCREATESQL01 = @SUBCREATESQL01 + ', ' + @보험사명 + '_점유율		NUMERIC(18, 1)	DEFAULT 0.0'

		-- 계약 업로드 자료 집계 INSERT에 사용될 쿼리 문장
		SELECT @SUBINSERTSQL01 = @SUBINSERTSQL01 + ', ' + @보험사명 + '_건수, ' + @보험사명 + '_보험료, ' + @보험사명 + '_월납P, ' + @보험사명 + '_월납환산P, ' + @보험사명 + '_환산성적'

		-- 계약 업로드 자료 집계 INSERT -> SELECT에 사용될 쿼리 문장
		IF @보험사코드 IN ('ISR100', 'ISR200') -- 생보전체, 손보전체
		BEGIN
			SELECT @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', SUM(CASE WHEN LEFT(보험사코드, 4) = ''' + LEFT(@보험사코드, 4) + ''' THEN 1 ELSE 0 END) AS ' + @보험사명 + '_건수'
			SELECT @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', SUM(CASE WHEN LEFT(보험사코드, 4) = ''' + LEFT(@보험사코드, 4) + ''' THEN 보험료 ELSE 0 END) AS ' + @보험사명 + '_보험료'
			SELECT @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', SUM(CASE WHEN LEFT(보험사코드, 4) = ''' + LEFT(@보험사코드, 4) + ''' THEN 월납P ELSE 0 END) AS ' + @보험사명 + '_월납P'
			SELECT @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', SUM(CASE WHEN LEFT(보험사코드, 4) = ''' + LEFT(@보험사코드, 4) + ''' THEN 월납환산P ELSE 0 END) AS ' + @보험사명 + '_월납환산P'
			SELECT @SUBSELECTSQL03 = @SUBSELECTSQL03 + ', SUM(CASE WHEN LEFT(보험사코드, 4) = ''' + LEFT(@보험사코드, 4) + ''' THEN 환산성적 ELSE 0 END) AS ' + @보험사명 + '_환산성적'
		END -- END OF IF @보험사코드 IN ('ISR100', 'ISR200')
		ELSE -- 생보 및 손보
		BEGIN
			IF LEFT(@보험사코드, 4) = 'ISR1' -- 보험사가 생보인 경우
			BEGIN
				SELECT @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 1 ELSE 0 END) AS ' + @보험사명 + '_건수'
				SELECT @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 보험료 ELSE 0 END) AS ' + @보험사명 + '_보험료'
				SELECT @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 월납P ELSE 0 END) AS ' + @보험사명 + '_월납P'
				SELECT @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 월납환산P ELSE 0 END) AS ' + @보험사명 + '_월납환산P'
				SELECT @SUBSELECTSQL01 = @SUBSELECTSQL01 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 환산성적 ELSE 0 END) AS ' + @보험사명 + '_환산성적'
			END -- END OF IF LEFT(@보험사코드, 4) = 'ISR1'
			ELSE -- 보험사가 손보인 경우
			BEGIN
				SELECT @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 1 ELSE 0 END) AS ' + @보험사명 + '_건수'
				SELECT @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 보험료 ELSE 0 END) AS ' + @보험사명 + '_보험료'
				SELECT @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 월납P ELSE 0 END) AS ' + @보험사명 + '_월납P'
				SELECT @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 월납환산P ELSE 0 END) AS ' + @보험사명 + '_월납환산P'
				SELECT @SUBSELECTSQL02 = @SUBSELECTSQL02 + ', SUM(CASE WHEN 보험사코드 = ''' + @보험사코드 + ''' THEN 환산성적 ELSE 0 END) AS ' + @보험사명 + '_환산성적'
			END -- END OF ELSE
		END -- END OF ELSE

		-- 회사계, 본부별, 지사별, 지점별, 팀별 집계 SELECT INTO 문장에 사용되어질 쿼리
		IF @보험사코드 IN ('ISR100', 'ISR200') -- 생보전체, 손보전체
		BEGIN
			SELECT @SUBSELSQL03 = @SUBSELSQL03 + ', ISNULL(SUM(' + @보험사명 + '_건수), 0) AS ' + @보험사명 + '_건수'
			SELECT @SUBSELSQL03 = @SUBSELSQL03 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_보험료), 0)) AS ' + @보험사명 + '_보험료'
			SELECT @SUBSELSQL03 = @SUBSELSQL03 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_월납P), 0)) AS ' + @보험사명 + '_월납P'
			SELECT @SUBSELSQL03 = @SUBSELSQL03 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_월납환산P), 0)) AS ' + @보험사명 + '_월납환산P'
			SELECT @SUBSELSQL03 = @SUBSELSQL03 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_환산성적), 0)) AS ' + @보험사명 + '_환산성적'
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
				SELECT @SUBSELSQL01 = @SUBSELSQL01 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_환산성적), 0)) AS ' + @보험사명 + '_환산성적'
				SELECT @SUBSELSQL01 = @SUBSELSQL01 + ', ROUND(CASE WHEN ISNULL(SUM(생보전체_월납P), 0) = 0 OR ISNULL(SUM(' + @보험사명 + '_월납P), 0) = 0 THEN 0 ELSE ISNULL(SUM(' + @보험사명 + '_월납P), 0) / ISNULL(SUM(생보전체_월납P), 0) * 100 END, 1) AS ' + @보험사명 + '_점유율'
			END -- END OF IF LEFT(@보험사코드, 4) = 'ISR1'
			ELSE -- 보험사가 손보인 경우
			BEGIN
				SELECT @SUBSELSQL02 = @SUBSELSQL02 + ', ISNULL(SUM(' + @보험사명 + '_건수), 0) AS ' + @보험사명 + '_건수'
				SELECT @SUBSELSQL02 = @SUBSELSQL02 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_보험료), 0)) AS ' + @보험사명 + '_보험료'
				SELECT @SUBSELSQL02 = @SUBSELSQL02 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_월납P), 0)) AS ' + @보험사명 + '_월납P'
				SELECT @SUBSELSQL02 = @SUBSELSQL02 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_월납환산P), 0)) AS ' + @보험사명 + '_월납환산P'
				SELECT @SUBSELSQL02 = @SUBSELSQL02 + ', CONVERT(NUMERIC(18, 0), ISNULL(SUM(' + @보험사명 + '_환산성적), 0)) AS ' + @보험사명 + '_환산성적'
				SELECT @SUBSELSQL02 = @SUBSELSQL02 + ', ROUND(CASE WHEN ISNULL(SUM(손보전체_월납P), 0) = 0 OR ISNULL(SUM(' + @보험사명 + '_월납P), 0) = 0 THEN 0 ELSE ISNULL(SUM(' + @보험사명 + '_월납P), 0) / ISNULL(SUM(손보전체_월납P), 0) * 100 END, 1) AS ' + @보험사명 + '_점유율'
			END -- END OF ELSE
		END -- END OF ELSE

		FETCH 보험사코드 INTO @보험사코드, @보험사명
	END -- END OF WHILE @@FETCH_STATUS <> -1

	CLOSE 보험사코드;
	DEALLOCATE 보험사코드;


	-- 계약업로드 자료 집계용 TABLE 생성 쿼리 문장(PART 1)
	SELECT @CREATESQL01 = @CREATESQL01 + 'CREATE TABLE #계약_장기신계약업로드_자료('
	SELECT @CREATESQL01 = @CREATESQL01 + '	본부코드			VARCHAR(10)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	, 지사코드			VARCHAR(10)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	, 지점코드			VARCHAR(10)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	, 팀코드			VARCHAR(10)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	, 본부명			VARCHAR(50)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	, 지사명			VARCHAR(50)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	, 지점명			VARCHAR(50)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	, 팀명				VARCHAR(50)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	, 사원코드			VARCHAR(10)'

	SELECT @CREATESQL01 = @CREATESQL01 + '	, 재적				INT'
	SELECT @CREATESQL01 = @CREATESQL01 + '	, 실적전체인원		INT'
	SELECT @CREATESQL01 = @CREATESQL01 + '	, 실적전체율		NUMERIC(18, 2)'
	SELECT @CREATESQL01 = @CREATESQL01 + '	, 실적장기인원		INT'
	SELECT @CREATESQL01 = @CREATESQL01 + '	, 실적장기율		NUMERIC(18, 2)'

	-- 계약업로드 자료 집계용 TABLE 생성 쿼리 문장(PART 2)
	SELECT @CREATESQL02 = @CREATESQL02 + '	, 전체_건수			INT'
	SELECT @CREATESQL02 = @CREATESQL02 + '	, 전체_보험료		NUMERIC(18, 0)'
	SELECT @CREATESQL02 = @CREATESQL02 + '	, 전체_월납P		NUMERIC(18, 0)'
	SELECT @CREATESQL02 = @CREATESQL02 + '	, 전체_월납환산P	NUMERIC(18, 0)'
	SELECT @CREATESQL02 = @CREATESQL02 + '	, 전체_환산성적		NUMERIC(18, 0)'
	SELECT @CREATESQL02 = @CREATESQL02 + '	, 순서3				NUMERIC(18, 0)'
	SELECT @CREATESQL02 = @CREATESQL02 + '	, 순서4				INT'
	SELECT @CREATESQL02 = @CREATESQL02 + ')'

	
	-- 계약 업로드 자료 집계 INSERT -> SELECT 쿼리 문장(PART 1)
	SELECT @INSERTSQL01 = @INSERTSQL01 + 'INSERT INTO #계약_장기신계약업로드_자료(본부코드, 지사코드, 지점코드, 팀코드, 본부명, 지사명, 지점명, 팀명, 사원코드'
	SELECT @INSERTSQL02 = @INSERTSQL02 + ', 전체_건수, 전체_보험료, 전체_월납P, 전체_월납환산P, 전체_환산성적'

	-- 계약 업로드 자료 집계 INSERT -> SELECT 쿼리 문장(PART 2)
	SELECT @INSERTSQL02 = @INSERTSQL02 + ', 순서3, 순서4'
	SELECT @INSERTSQL02 = @INSERTSQL02 + ')'

	-- 계약 업로드 자료 집계 INSERT -> SELECT 쿼리 문장(PART 3)
	SELECT @SELECTSQL01 = @SELECTSQL01 + ' SELECT	'''' AS 본부코드, '''' AS 지사코드, '''' AS 지점코드, '''' AS 팀코드 '
	SELECT @SELECTSQL01 = @SELECTSQL01 + '			, '''' AS 본부명, '''' AS 지사명, '''' AS 지점명, '''' AS 팀명, 모집사원코드 AS 사원코드 '

	-- 계약 업로드 자료 집계 INSERT -> SELECT 쿼리 문장(PART 4)
	SELECT @SELECTSQL02 = @SELECTSQL02 + '			, COUNT(보험사코드) AS 전체_건수 '
	SELECT @SELECTSQL02 = @SELECTSQL02 + '			, ISNULL(SUM(보험료), 0) AS 전체_보험료 '
	SELECT @SELECTSQL02 = @SELECTSQL02 + '			, ISNULL(SUM(월납P), 0) AS 전체_월납P '
	SELECT @SELECTSQL02 = @SELECTSQL02 + '			, ISNULL(SUM(월납환산P), 0) AS 전체_월납환산P '
	SELECT @SELECTSQL02 = @SELECTSQL02 + '			, ISNULL(SUM(환산성적), 0) AS 전체_환산성적 '
	SELECT @SELECTSQL02 = @SELECTSQL02 + '			, 순서3, 순서4 '
	SELECT @SELECTSQL02 = @SELECTSQL02 + ' FROM		#계약_장기신계약업로드   '
	SELECT @SELECTSQL02 = @SELECTSQL02 + ' GROUP BY 모집사원코드, 순서3, 순서4 '

	-- 계약 업로드 자료에 조직코드 및 조직명 UPDATE 쿼리 문장
	SELECT @UPDATESQL = @UPDATESQL + ' UPDATE	A '
	SELECT @UPDATESQL = @UPDATESQL + ' SET		본부코드	= B.본부 '
	SELECT @UPDATESQL = @UPDATESQL + '			, 지사코드	= B.지사 '
	SELECT @UPDATESQL = @UPDATESQL + '			, 지점코드	= B.지점 '
	SELECT @UPDATESQL = @UPDATESQL + '			, 팀코드	= B.팀 '
	SELECT @UPDATESQL = @UPDATESQL + '			, 본부명	= B.본부명 '
	SELECT @UPDATESQL = @UPDATESQL + '			, 지사명	= ISNULL(B.지사명,'''') '
	SELECT @UPDATESQL = @UPDATESQL + '			, 지점명	= ISNULL(B.지점명,'''') '
	SELECT @UPDATESQL = @UPDATESQL + '			, 팀명		= ISNULL(B.팀명,'''') '
	SELECT @UPDATESQL = @UPDATESQL + '			, 순서3		= B.순서3 '
	SELECT @UPDATESQL = @UPDATESQL + ' FROM		#계약_장기신계약업로드_자료 AS A '
	SELECT @UPDATESQL = @UPDATESQL + ' INNER JOIN '
	SELECT @UPDATESQL = @UPDATESQL + '			#사원마스터 AS B '
	SELECT @UPDATESQL = @UPDATESQL + ' ON		A.사원코드 = B.사원코드'
	
	
	-- 회사계 집계 SELECT INTO 쿼리 문장(PART 1)
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + ' SELECT	'''' AS 본부코드, '''' AS 지사코드, '''' AS 지점코드, '''' AS 팀코드 '
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '			, ''회사계'' AS 본부명, '''' AS 지사명, '''' AS 지점명, '''' AS 팀명, '''' AS 사원코드 '

	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '			, (SELECT SUM(재적수) FROM #조직별재적) AS 재적 '
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '          , (SELECT SUM(전체_유실적) FROM #계약_신계약_유실적자료) AS 실적전체인원 '
	--SELECT @ALLSELSQL01 = @ALLSELSQL01 + '			, COUNT(사원코드) + (SELECT COUNT(사원코드) FROM #계약_일반계약업로드_자료) + (SELECT COUNT(사원코드) FROM #계약_자동차신계약업로드_자료) AS 실적전체인원 '
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '			, CONVERT(NUMERIC(18, 1), 0.0) AS 실적전체율 '
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '			, COUNT(사원코드) AS 실적장기인원 '
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '			, CONVERT(NUMERIC(18, 1), 0.0) AS 실적장기율 '
	SELECT @ALLSELSQL01 = @ALLSELSQL01 + '			, CONVERT(NUMERIC(18, 0), 0) AS 인당생산성 '
	
	-- 회사계 집계 SELECT INTO 쿼리 문장(PART 2)
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0) - (SELECT SUM(전일_전체_월납P) FROM #계약_장기신계약업로드_전일_자료)) AS 당일_전체_월납P '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(생보전체_월납P), 0) - (SELECT SUM(전일_생보전체_월납P) FROM #계약_장기신계약업로드_전일_자료)) AS 당일_생보전체_월납P '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(손보전체_월납P), 0) - (SELECT SUM(전일_손보전체_월납P) FROM #계약_장기신계약업로드_전일_자료)) AS 당일_손보전체_월납P '

	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			, ISNULL(SUM(전체_건수), 0) AS 전체_건수 '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_보험료), 0)) AS 전체_보험료 '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0)) AS 전체_월납P '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납환산P), 0)) AS 전체_월납환산P '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_환산성적), 0)) AS 전체_환산성적 '

	SELECT @ALLSELSQL02 = @ALLSELSQL02 + '			, CONVERT(NUMERIC(18, 0), 0) AS 순서3, 0 AS 순서4 '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + ' INTO		#회사 '
	SELECT @ALLSELSQL02 = @ALLSELSQL02 + ' FROM		#계약_장기신계약업로드_자료 '

	-- 회사계 집계 UPDATE 쿼리 문장
	SELECT @UPDATESQL01 = @UPDATESQL01 + ' UPDATE	A'
	SELECT @UPDATESQL01 = @UPDATESQL01 + ' SET		실적전체율 = CONVERT(NUMERIC(18, 2), ROUND((실적전체인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL01 = @UPDATESQL01 + '			, 실적장기율 = CONVERT(NUMERIC(18, 2), ROUND((실적장기인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL01 = @UPDATESQL01 + '			, 인당생산성 = CASE WHEN ISNULL(실적장기인원, 0) = 0 THEN 0 ELSE FLOOR(ISNULL(전체_월납P, 0) / ISNULL(실적장기인원, 0)) END '
	SELECT @UPDATESQL01 = @UPDATESQL01 + ' FROM		#회사 A '

	-- 유실적 자료 업데이트...
	--SELECT @UPDATESQL = @UPDATESQL + '         UPDATE A  '
	--SELECT @UPDATESQL = @UPDATESQL + '		      SET 실적전체인원 = B.전체_실적, 실적장기인원=B.장기_실적 '
	--SELECT @UPDATESQL = @UPDATESQL + '		   FROM #계약_장기신계약업로드_자료 A '
	--ELECT @UPDATESQL = @UPDATESQL + '		   INNER JOIN #계약_신계약_유실적자료 B ON A.사원코드 = B.사원코드 '



	-- 본부별 집계 SELECT INTO 쿼리 문장(PART 1)
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + ' SELECT	A.본부 AS 본부코드, '''' AS 지사코드, '''' AS 지점코드, '''' AS 팀코드 '
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,A.본부명, '''' AS 지사명, '''' AS 지점명, '''' AS 팀명, '''' AS 사원코드 '

	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,0 AS 재적 '
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,0 AS 실적전체인원 '
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,CONVERT(NUMERIC(18, 1), 0.0) AS 실적전체율 '
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,0 AS 실적장기인원 '
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,CONVERT(NUMERIC(18, 1), 0.0) AS 실적장기율 '
	SELECT @BONBUSELSQL01 = @BONBUSELSQL01 + '			,CONVERT(NUMERIC(18, 0), 0) AS 인당생산성 '

	-- 본부별 집계 SELECT INTO 쿼리 문장(PART 2)
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0) - ISNULL(전일_전체_월납P, 0)) AS 당일_전체_월납P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(생보전체_월납P), 0) - ISNULL(전일_생보전체_월납P, 0)) AS 당일_생보전체_월납P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			,CONVERT(NUMERIC(18, 0), ISNULL(SUM(손보전체_월납P), 0) - ISNULL(전일_손보전체_월납P, 0)) AS 당일_손보전체_월납P '

	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			, ISNULL(SUM(전체_건수), 0) AS 전체_건수 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_보험료), 0)) AS 전체_보험료 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0)) AS 전체_월납P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납환산P), 0)) AS 전체_월납환산P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_환산성적), 0)) AS 전체_환산성적 '

	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			, CONVERT(NUMERIC(18, 0), 0) AS 순서3, 1 AS 순서4 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + ' INTO		#본부 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + ' FROM		(SELECT	본부, 본부명 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			 FROM	#조직별재적 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			 WHERE	본부 LIKE ''' + @n본부코드 + '%'' '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			 GROUP BY 본부, 본부명) AS A '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + ' LEFT OUTER JOIN '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			#계약_장기신계약업로드_자료 AS B '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + ' ON		A.본부 = B.본부코드 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			AND B.본부코드 LIKE ''' + @n본부코드 + '%'' '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			LEFT OUTER JOIN '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			(SELECT	본부코드 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '					,SUM(전일_전체_월납P) AS 전일_전체_월납P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '					,SUM(전일_생보전체_월납P) AS 전일_생보전체_월납P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '					,SUM(전일_손보전체_월납P) AS 전일_손보전체_월납P '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			 FROM	#계약_장기신계약업로드_전일_자료 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			 WHERE	본부코드 LIKE ''' + @n본부코드 + '%'' '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + '			 GROUP BY 본부코드) AS C '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + ' ON		B.본부코드 = C.본부코드 '
	SELECT @BONBUSELSQL02 = @BONBUSELSQL02 + ' GROUP BY A.본부, A.본부명, 전일_전체_월납P, 전일_생보전체_월납P, 전일_손보전체_월납P '

	-- 본부별 집계 UPDATE 쿼리 문장
	SELECT @UPDATESQL02 = @UPDATESQL02 + ' UPDATE	A '
	SELECT @UPDATESQL02 = @UPDATESQL02 + ' SET		재적 = (SELECT SUM(재적수) FROM #조직별재적 WHERE 본부 = A.본부코드) '
	SELECT @UPDATESQL02 = @UPDATESQL02 + '			, 실적전체인원 = ISNULL((SELECT SUM(전체_유실적) FROM #계약_신계약_유실적자료 WHERE 본부코드 = A.본부코드),0) ' 
	SELECT @UPDATESQL02 = @UPDATESQL02 + '			, 실적장기인원 = (SELECT COUNT(사원코드) FROM #계약_장기신계약업로드_자료 WHERE 본부코드 = A.본부코드) '
	SELECT @UPDATESQL02 = @UPDATESQL02 + ' FROM		#본부 A '

	SELECT @UPDATESQL02_1 = @UPDATESQL02_1 + ' UPDATE	A '
	SELECT @UPDATESQL02_1 = @UPDATESQL02_1 + ' SET		실적전체율 = CONVERT(NUMERIC(18, 2), ROUND((실적전체인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL02_1 = @UPDATESQL02_1 + '			, 실적장기율 = CONVERT(NUMERIC(18, 2), ROUND((실적장기인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL02_1 = @UPDATESQL02_1 + '			, 인당생산성 = CASE WHEN ISNULL(실적장기인원, 0) = 0 THEN 0 ELSE FLOOR(ISNULL(전체_월납P, 0) / ISNULL(실적장기인원, 0)) END '
	SELECT @UPDATESQL02_1 = @UPDATESQL02_1 + ' FROM		#본부 A '

	SELECT @UPDATESQL02_2 = @UPDATESQL02_2 + ' UPDATE	A '
	SELECT @UPDATESQL02_2 = @UPDATESQL02_2 + ' SET		순서3 = B.순서3 '
	SELECT @UPDATESQL02_2 = @UPDATESQL02_2 + ' FROM		#본부 A '
	SELECT @UPDATESQL02_2 = @UPDATESQL02_2 + '			INNER JOIN #점포 AS B '
	SELECT @UPDATESQL02_2 = @UPDATESQL02_2 + '			ON A.본부코드 = B.점포코드 '


	-- 지사별 집계 SELECT INTO 쿼리 문장(PART 1)
	SELECT @JISASELSQL01 = @JISASELSQL01 + ' SELECT		A.본부 AS 본부코드, A.지사 AS 지사코드, '''' AS 지점코드, '''' AS 팀코드 '
	SELECT @JISASELSQL01 = @JISASELSQL01 + '			, A.본부명, A.지사명, '''' AS 지점명, '''' AS 팀명, '''' AS 사원코드 '

	SELECT @JISASELSQL01 = @JISASELSQL01 + '			, 0 AS 재적 '
	SELECT @JISASELSQL01 = @JISASELSQL01 + '			, 0 AS 실적전체인원 '
	SELECT @JISASELSQL01 = @JISASELSQL01 + '			, CONVERT(NUMERIC(18, 1), 0.0) AS 실적전체율 '
	SELECT @JISASELSQL01 = @JISASELSQL01 + '			, 0 AS 실적장기인원 '
	SELECT @JISASELSQL01 = @JISASELSQL01 + '			, CONVERT(NUMERIC(18, 1), 0.0) AS 실적장기율 '
	SELECT @JISASELSQL01 = @JISASELSQL01 + '			, CONVERT(NUMERIC(18, 0), 0) AS 인당생산성 '

	-- 지사별 집계 SELECT INTO 쿼리 문장(PART 2)
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0) - ISNULL(전일_전체_월납P, 0)) AS 당일_전체_월납P '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(생보전체_월납P), 0) - ISNULL(전일_생보전체_월납P, 0)) AS 당일_생보전체_월납P '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(손보전체_월납P), 0) - ISNULL(전일_손보전체_월납P, 0)) AS 당일_손보전체_월납P '

	SELECT @JISASELSQL02 = @JISASELSQL02 + '			, ISNULL(SUM(전체_건수), 0) AS 전체_건수 '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_보험료), 0)) AS 전체_보험료 '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0)) AS 전체_월납P '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납환산P), 0)) AS 전체_월납환산P '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_환산성적), 0)) AS 전체_환산성적 '

	SELECT @JISASELSQL02 = @JISASELSQL02 + '			, CONVERT(NUMERIC(18, 0), 0) AS 순서3, 2 AS 순서4 '
	SELECT @JISASELSQL02 = @JISASELSQL02 + ' INTO		#지사 '
	SELECT @JISASELSQL02 = @JISASELSQL02 + ' FROM		(SELECT	본부, 본부명, 지사, 지사명 '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			 FROM	#조직별재적 '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			 WHERE	본부 LIKE ''' + @n본부코드 + '%'' '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			 AND	지사 LIKE ''' + @n지사코드 + '%'' '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			 GROUP BY 본부, 본부명, 지사, 지사명) AS A '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			LEFT OUTER JOIN #계약_장기신계약업로드_자료 AS B '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			ON A.본부 = B.본부코드 '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			AND A.지사 = B.지사코드 '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			AND B.본부코드 LIKE ''' + @n본부코드 + '%'' '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			AND B.지사코드 LIKE ''' + @n지사코드 + '%'' '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			LEFT OUTER JOIN '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			(SELECT	본부코드, 지사코드 '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '					, SUM(전일_전체_월납P) AS 전일_전체_월납P '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '					, SUM(전일_생보전체_월납P) AS 전일_생보전체_월납P '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '					, SUM(전일_손보전체_월납P) AS 전일_손보전체_월납P '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			 FROM	#계약_장기신계약업로드_전일_자료 '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			 WHERE	본부코드 LIKE ''' + @n본부코드 + '%'' '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			 AND	지사코드 LIKE ''' + @n지사코드 + '%'' '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			 GROUP BY 본부코드, 지사코드) AS C '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			ON B.본부코드 = C.본부코드 '
	SELECT @JISASELSQL02 = @JISASELSQL02 + '			AND B.지사코드 = C.지사코드 '
	SELECT @JISASELSQL02 = @JISASELSQL02 + ' GROUP BY A.본부, A.본부명, A.지사, A.지사명, 전일_전체_월납P, 전일_생보전체_월납P, 전일_손보전체_월납P '

	-- 지사별 집계 UPDATE 쿼리 문장
	SELECT @UPDATESQL03 = @UPDATESQL03 + ' UPDATE	A '
	SELECT @UPDATESQL03 = @UPDATESQL03 + ' SET		재적 = (SELECT SUM(재적수) FROM #조직별재적 WHERE 본부 = A.본부코드 AND 지사 = A.지사코드) '
	SELECT @UPDATESQL03 = @UPDATESQL03 + '			, 실적전체인원 = ISNULL((SELECT SUM(전체_유실적) FROM #계약_신계약_유실적자료 WHERE 본부코드 = A.본부코드 AND 지사코드 = A.지사코드),0) ' 
	SELECT @UPDATESQL03 = @UPDATESQL03 + '			, 실적장기인원 = (SELECT COUNT(사원코드) FROM #계약_장기신계약업로드_자료 WHERE 본부코드 = A.본부코드 AND 지사코드 = A.지사코드) '
	SELECT @UPDATESQL03 = @UPDATESQL03 + ' FROM		#지사 A '

	SELECT @UPDATESQL03_1 = @UPDATESQL03_1 + ' UPDATE	A '
	SELECT @UPDATESQL03_1 = @UPDATESQL03_1 + ' SET		실적전체율 = CONVERT(NUMERIC(18, 2), ROUND((실적전체인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL03_1 = @UPDATESQL03_1 + '			, 실적장기율 = CONVERT(NUMERIC(18, 2), ROUND((실적장기인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL03_1 = @UPDATESQL03_1 + '			, 인당생산성 = CASE WHEN ISNULL(실적장기인원, 0) = 0 THEN 0 ELSE FLOOR(ISNULL(전체_월납P, 0) / ISNULL(실적장기인원, 0)) END '
	SELECT @UPDATESQL03_1 = @UPDATESQL03_1 + ' FROM		#지사 A '

	SELECT @UPDATESQL03_2 = @UPDATESQL03_2 + ' UPDATE	A '
	SELECT @UPDATESQL03_2 = @UPDATESQL03_2 + ' SET		순서3 = B.순서3 '
	SELECT @UPDATESQL03_2 = @UPDATESQL03_2 + ' FROM		#지사 A '
	SELECT @UPDATESQL03_2 = @UPDATESQL03_2 + '			INNER JOIN #점포 AS B '
	SELECT @UPDATESQL03_2 = @UPDATESQL03_2 + '			ON A.지사코드 = B.점포코드 '


	-- 지점별 집계 SELECT INTO 쿼리 문장(PART 1)
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + ' SELECT	A.본부 AS 본부코드, A.지사 AS 지사코드, A.지점 AS 지점코드, '''' AS 팀코드 '
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			, A.본부명, A.지사명, A.지점명, '''' AS 팀명, '''' AS 사원코드 '

	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			, 0 AS 재적 '
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			, 0 AS 실적전체인원 '
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			, CONVERT(NUMERIC(18, 1), 0.0) AS 실적전체율 '
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			, 0 AS 실적장기인원 '
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			, CONVERT(NUMERIC(18, 1), 0.0) AS 실적장기율 '
	SELECT @JIJUMSELSQL01 = @JIJUMSELSQL01 + '			, CONVERT(NUMERIC(18, 0), 0) AS 인당생산성 '

	-- 지점별 집계 SELECT INTO 쿼리 문장(PART 2)
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0) - ISNULL(전일_전체_월납P, 0)) AS 당일_전체_월납P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(생보전체_월납P), 0) - ISNULL(전일_생보전체_월납P, 0)) AS 당일_생보전체_월납P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(손보전체_월납P), 0) - ISNULL(전일_손보전체_월납P, 0)) AS 당일_손보전체_월납P '

	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, ISNULL(SUM(전체_건수), 0) AS 전체_건수 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_보험료), 0)) AS 전체_보험료 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0)) AS 전체_월납P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납환산P), 0)) AS 전체_월납환산P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_환산성적), 0)) AS 전체_환산성적 '

	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), 0) AS 순서3, 3 AS 순서4 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' INTO		#지점 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' FROM		(SELECT	본부, 본부명, 지사, 지사명, 지점, 지점명 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 FROM	#조직별재적 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 WHERE	본부 LIKE ''' + @n본부코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 AND	지사 LIKE ''' + @n지사코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 AND	지점 LIKE ''' + @n지점코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 GROUP BY 본부, 본부명, 지사, 지사명, 지점, 지점명) AS A '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			LEFT OUTER JOIN #계약_장기신계약업로드_자료 AS B '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			ON A.본부 = B.본부코드 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			AND A.지사 = B.지사코드 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			AND A.지점 = B.지점코드 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			AND B.본부코드 LIKE ''' + @n본부코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			AND B.지사코드 LIKE ''' + @n지사코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			AND B.지점코드 LIKE ''' + @n지점코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			LEFT OUTER JOIN '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			(SELECT	본부코드, 지사코드, 지점코드 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '					, SUM(전일_전체_월납P) AS 전일_전체_월납P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '					, SUM(전일_생보전체_월납P) AS 전일_생보전체_월납P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '					, SUM(전일_손보전체_월납P) AS 전일_손보전체_월납P '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 FROM	#계약_장기신계약업로드_전일_자료 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 WHERE	본부코드 LIKE ''' + @n본부코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 AND	지사코드 LIKE ''' + @n지사코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 AND	지점코드 LIKE ''' + @n지점코드 + '%'' '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			 GROUP BY 본부코드, 지사코드, 지점코드) AS C '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			ON B.본부코드 = C.본부코드 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			AND B.지사코드 = C.지사코드 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + '			AND B.지점코드 = C.지점코드 '
	SELECT @JIJUMSELSQL02 = @JIJUMSELSQL02 + ' GROUP BY A.본부, A.본부명, A.지사, A.지사명, A.지점, A.지점명, 전일_전체_월납P, 전일_생보전체_월납P, 전일_손보전체_월납P '

	-- 지점별 집계 UPDATE 쿼리 문장
	SELECT @UPDATESQL04 = @UPDATESQL04 + ' UPDATE	A '
	SELECT @UPDATESQL04 = @UPDATESQL04 + ' SET		재적 = (SELECT SUM(재적수) FROM #조직별재적 WHERE 본부 = A.본부코드 AND 지사 = A.지사코드 AND 지점 = A.지점코드) '
	SELECT @UPDATESQL04 = @UPDATESQL04 + '			, 실적전체인원 = ISNULL((SELECT SUM(전체_유실적) FROM #계약_신계약_유실적자료 WHERE 본부코드 = A.본부코드 AND 지사코드 = A.지사코드 AND 지점코드 = A.지점코드),0)' 
	SELECT @UPDATESQL04 = @UPDATESQL04 + '			, 실적장기인원 = (SELECT COUNT(사원코드) FROM #계약_장기신계약업로드_자료 WHERE 본부코드 = A.본부코드 AND 지사코드 = A.지사코드 AND 지점코드 = A.지점코드) '
	SELECT @UPDATESQL04 = @UPDATESQL04 + ' FROM		#지점 A '

	SELECT @UPDATESQL04_1 = @UPDATESQL04_1 + ' UPDATE	A '
	SELECT @UPDATESQL04_1 = @UPDATESQL04_1 + ' SET		실적전체율 = CONVERT(NUMERIC(18, 2), ROUND((실적전체인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL04_1 = @UPDATESQL04_1 + '			, 실적장기율 = CONVERT(NUMERIC(18, 2), ROUND((실적장기인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL04_1 = @UPDATESQL04_1 + '			, 인당생산성 = CASE WHEN ISNULL(실적장기인원, 0) = 0 THEN 0 ELSE FLOOR(ISNULL(전체_월납P, 0) / ISNULL(실적장기인원, 0)) END '
	SELECT @UPDATESQL04_1 = @UPDATESQL04_1 + ' FROM		#지점 A '

	SELECT @UPDATESQL04_2 = @UPDATESQL04_2 + ' UPDATE	A '
	SELECT @UPDATESQL04_2 = @UPDATESQL04_2 + ' SET		순서3 = B.순서3 '
	SELECT @UPDATESQL04_2 = @UPDATESQL04_2 + ' FROM		#지점 A '
	SELECT @UPDATESQL04_2 = @UPDATESQL04_2 + '			INNER JOIN #점포 AS B '
	SELECT @UPDATESQL04_2 = @UPDATESQL04_2 + '			ON A.지점코드 = B.점포코드 '


	-- 팀별 집계 SELECT INTO 쿼리 문장(PART 1)
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + ' SELECT		A.본부 AS 본부코드, A.지사 AS 지사코드, A.지점 AS 지점코드, A.팀 AS 팀코드 '
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			, A.본부명, A.지사명, A.지점명, A.팀명, '''' AS 사원코드 '
	
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			, 0 AS 재적 '
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			, 0 AS 실적전체인원 '
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			, CONVERT(NUMERIC(18, 2), 0.0) AS 실적전체율 '
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			, 0 AS 실적장기인원 '
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			, CONVERT(NUMERIC(18, 2), 0.0) AS 실적장기율 '
	SELECT @TEAMSELSQL01 = @TEAMSELSQL01 + '			, CONVERT(NUMERIC(18, 0), 0) AS 인당생산성 '

	-- 팀별 집계 SELECT INTO 쿼리 문장(PART 2)
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0) - ISNULL(전일_전체_월납P, 0)) AS 당일_전체_월납P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(생보전체_월납P), 0) - ISNULL(전일_생보전체_월납P, 0)) AS 당일_생보전체_월납P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(손보전체_월납P), 0) - ISNULL(전일_손보전체_월납P, 0)) AS 당일_손보전체_월납P '

	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			, ISNULL(SUM(전체_건수), 0) AS 전체_건수 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_보험료), 0)) AS 전체_보험료 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납P), 0)) AS 전체_월납P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_월납환산P), 0)) AS 전체_월납환산P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), ISNULL(SUM(전체_환산성적), 0)) AS 전체_환산성적 '

	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			, CONVERT(NUMERIC(18, 0), 0) AS 순서3, 4 AS 순서4 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' INTO		#팀 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' FROM		(SELECT	본부, 본부명, 지사, 지사명, 지점, 지점명, 팀, 팀명 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 FROM	#조직별재적 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 WHERE	본부 LIKE ''' + @n본부코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 AND	지사 LIKE ''' + @n지사코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 AND	지점 LIKE ''' + @n지점코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 AND	팀 LIKE ''' + @n팀코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 GROUP BY 본부, 본부명, 지사, 지사명, 지점, 지점명, 팀, 팀명) as a '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			left outer join #계약_장기신계약업로드_자료 as b '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			on a.본부 = b.본부코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			and a.지사 = b.지사코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			and a.지점 = b.지점코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			and a.팀 = b.팀코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			and b.본부코드 like ''' + @n본부코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			and b.지사코드 like ''' + @n지사코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			and b.지점코드 like ''' + @n지점코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			and b.팀코드 like ''' + @n팀코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			left outer join '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			(select	본부코드, 지사코드, 지점코드, 팀코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '					, sum(전일_전체_월납P) as 전일_전체_월납P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '					, sum(전일_생보전체_월납P) as 전일_생보전체_월납P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '					, sum(전일_손보전체_월납P) as 전일_손보전체_월납P '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 from	#계약_장기신계약업로드_전일_자료 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 where	본부코드 like ''' + @n본부코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 and	지사코드 like ''' + @n지사코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 and	지점코드 like ''' + @n지점코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 and	팀코드 like ''' + @n팀코드 + '%'' '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			 group by 본부코드, 지사코드, 지점코드, 팀코드) as c '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			on b.본부코드 = c.본부코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			and b.지사코드 = c.지사코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			and b.지점코드 = c.지점코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + '			and b.팀코드 = c.팀코드 '
	SELECT @TEAMSELSQL02 = @TEAMSELSQL02 + ' group by a.본부, a.본부명, a.지사, a.지사명, a.지점, a.지점명, a.팀, a.팀명, 전일_전체_월납P, 전일_생보전체_월납P, 전일_손보전체_월납P '

	-- 팀별 집계 Update 쿼리 문장
	SELECT @UPDATESQL05 = @UPDATESQL05 + ' update	a '
	SELECT @UPDATESQL05 = @UPDATESQL05 + ' set		재적 = (select sum(재적수) from #조직별재적 where 본부 = a.본부코드 and 지사 = a.지사코드 and 지점 = a.지점코드 and 팀 = a.팀코드) '
	SELECT @UPDATESQL05 = @UPDATESQL05 + '			, 실적전체인원 = isnull((select sum(전체_유실적) from #계약_신계약_유실적자료 where 본부코드 = a.본부코드 and 지사코드 = a.지사코드 and 지점코드 = a.지점코드 and 팀코드 = a.팀코드),0) ' 
	SELECT @UPDATESQL05 = @UPDATESQL05 + '			, 실적장기인원 = (select count(사원코드) from #계약_장기신계약업로드_자료 where 본부코드 = a.본부코드 and 지사코드 = a.지사코드 and 지점코드 = a.지점코드 and 팀코드 = a.팀코드) '
	SELECT @UPDATESQL05 = @UPDATESQL05 + ' from		#팀 a '

	SELECT @UPDATESQL05_1 = @UPDATESQL05_1 + ' update	a '
	SELECT @UPDATESQL05_1 = @UPDATESQL05_1 + ' set		실적전체율 = convert(numeric(18, 2), round((실적전체인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL05_1 = @UPDATESQL05_1 + '			, 실적장기율 = convert(numeric(18, 2), round((실적장기인원 * 1.0 / 재적) * 100, 1)) '
	SELECT @UPDATESQL05_1 = @UPDATESQL05_1 + '			, 인당생산성 = case when isnull(실적장기인원, 0) = 0 then 0 else floor(isnull(전체_월납P, 0) / isnull(실적장기인원, 0)) end '
	SELECT @UPDATESQL05_1 = @UPDATESQL05_1 + ' from		#팀 a '

	SELECT @UPDATESQL05_2 = @UPDATESQL05_2 + ' update	a '
	SELECT @UPDATESQL05_2 = @UPDATESQL05_2 + ' set		순서3 = b.순서3 '
	SELECT @UPDATESQL05_2 = @UPDATESQL05_2 + ' from		#팀 a '
	SELECT @UPDATESQL05_2 = @UPDATESQL05_2 + '			inner join #점포 as b '
	SELECT @UPDATESQL05_2 = @UPDATESQL05_2 + '			on a.팀코드 = b.점포코드 '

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

		+ ' ' + @BONBUSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @BONBUSELSQL02	-- 본부별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL02 + ' ' + @UPDATESQL02_1 + ' ' + @UPDATESQL02_2						-- 본부별 집계 Update 쿼리 문장

		/*
		+ ' ' + @JISASELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JISASELSQL02		-- 지사별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL03 + ' ' + @UPDATESQL03_1 + ' ' + @UPDATESQL03_2						-- 지사별 집계 Update 쿼리 문장
		*/

		+ ' ' + @JIJUMSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @JIJUMSELSQL02	-- 지점별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL04 + ' ' + @UPDATESQL04_1 + ' ' + @UPDATESQL04_2						-- 지점별 집계 Update 쿼리 문장

		+ ' ' + @TEAMSELSQL01 + @SUBSELSQL01 + @SUBSELSQL02 + @SUBSELSQL03 + @TEAMSELSQL02		-- 팀별 집계 Select into 쿼리 문장
		+ ' ' + @UPDATESQL05 + ' ' + @UPDATESQL05_1 + ' ' + @UPDATESQL05_2						-- 팀별 집계 Update 쿼리 문장
		
		+ ' ' + 'select *,''1'' sup_본부,''1'' sup_지사,''1'' sup_지점,''1'' sup_팀 from ('
		+ ' ' + '	select * from #본부 where 순서3 <> 0 '
		/*
		+ ' ' + '	union '
		+ ' ' + '	select * from #지사 where 순서3 <> 0'
		*/
		+ ' ' + '	union '
		+ ' ' + '	select * from #지점 where 순서3 <> 0'
		+ ' ' + '	union '
		+ ' ' + '	select * from #팀 where 순서3 <> 0'
		+ ' ' + '	union '
		+ ' ' + '	select * from #회사 '
		+ ' ' + ') AA '
		+ ' ' + 'order by 순서3, 순서4'															-- 전체 결과 쿼리 문장
	)
END
