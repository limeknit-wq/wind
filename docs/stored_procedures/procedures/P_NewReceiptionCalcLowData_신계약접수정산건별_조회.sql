-- =============================================
-- Author:		IC,Kim
-- Create date: 2016.05.15
-- Description:	신계약 접수정산(건별) - 장기 보험
-- 20171220 박병섭 K성적 업데이트

-- exec P_NewReceiptionCalcLowData_신계약접수정산건별_조회 '0','0000000676','접수','20170501','20170531','',NULL,'','216567' 
-- exec P_NewReceiptionCalcLowData_신계약접수정산건별_조회 '0','0000000000','접수','20191101','20191110' 
-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionCalcLowData_신계약접수정산건별_조회](
	@GBN			VARCHAR(1)	= '0'
	,@점포코드		VARCHAR(10)	= ''
	,@접수상태		VARCHAR(10)	= ''
	,@계약시작일	VARCHAR(8)	= ''
	,@계약종료일	VARCHAR(8)	= ''
	,@보험사구분	VARCHAR(2)	= ''
	,@보험사코드	VARCHAR(10)	= ''
	,@사원코드		VARCHAR(10)	= ''
	,@계약자		VARCHAR(20) = ''
	,@조회사원		VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
	     @n사업단코드  VARCHAR(10) = ''
		,@n본부코드	   VARCHAR(10) = ''
		,@n지점코드	   VARCHAR(10) = ''
		,@n센터코드	   VARCHAR(10) = ''
		,@n팀코드	   VARCHAR(10) = ''
		,@n보험사코드  VARCHAR(10) = ''

	SET	@접수상태		= ISNULL(@접수상태, '')
	SET	@계약시작일		= ISNULL(@계약시작일, '00000000')
	SET	@계약종료일		= ISNULL(@계약종료일, '99991231')
	SET	@보험사코드		= ISNULL(@보험사코드, '')
	SET	@사원코드		= ISNULL(@사원코드, '')
	SET	@계약자			= ISNULL(@계약자, '')

	-- 20170529 S 해당사원이 팀장A이면 해당사원의 팀까지만 실적을 모아서 보여준다.
	DECLARE
		@나의권한		VARCHAR(10) = ''
		,@new점포코드	VARCHAR(10) = ''

	SELECT	@나의권한		= CD_ORG_AUTHORITY FROM SY_SYSUSER WHERE NO_EMP = @조회사원
	SELECT	@new점포코드	= ISNULL(@점포코드, '0000000000')

	SELECT	 @n사업단코드		= ISNULL(사업단, '')
	        ,@n본부코드		= ISNULL(본부, '')
			,@n지점코드		= ISNULL(지점, '')
			,@n센터코드		= ISNULL(센터, '')
			,@n팀코드		= ISNULL(팀, '')
	FROM	F_ORG_TopDown_현시점(@new점포코드)
	WHERE	점포코드 = @new점포코드


	-- 사원마스터V 집계 -> #사원마스터
	-- 2019.06.05 재적기준으로 변경
	SELECT	A.사업단, A.본부, A.지점, A.센터, A.팀, A.사업단명, A.본부명, ISNULL(A.지점명,'') 지점명, ISNULL(A.센터명,'') 센터명, ISNULL(A.팀명,'') 팀명, A.사원코드, A.사원명, A.퇴직여부, A.직상점포코드
			,CONVERT(NUMERIC(18, 0), 0) AS 순서3
	INTO	#사원마스터
	FROM	사원마스터V AS A(nolock)
	INNER JOIN
			dbo.F_재적기준(@점포코드, LEFT(@계약종료일,6)) AS J
	ON		A.사원코드 = J.사원코드
	AND		업적대상여부 = 'Y' 
	 
	CREATE NONCLUSTERED INDEX IDX_#사원마스터12 ON #사원마스터(사원코드);

	-- select * from F_재적기준('0000000001','201907')

	--조회할 보험사코드 설정
	IF @보험사구분 = 'M'      SET @n보험사코드 = '%'
	ELSE IF @보험사구분 = 'L' SET @n보험사코드 = 'ISR1'+'%'
	ELSE SET @n보험사코드 = 'ISR2'+'%'

	IF @보험사코드 <> ''      SET @n보험사코드 = @보험사코드+'%'

	--보험사코드
	---------------------------------------------------------//시작
    CREATE TABLE #보험사코드(보험사코드 VARCHAR(10))

    INSERT #보험사코드(보험사코드)
    SELECT CD_CODE
      FROM SY_HRCODE (nolock)
     WHERE CL_CODE = 'IS01' 
       AND CD_CODE LIKE @n보험사코드
	   
	--생보선택시 메트라이프생명제외
   -- IF @보험사구분 = 'L' DELETE FROM  #보험사코드 WHERE 보험사코드 = 'ISR112';

    CREATE CLUSTERED INDEX IX_AA ON #보험사코드(보험사코드);
	---------------------------------------------------------//끝

	IF @GBN = 'A'
	BEGIN
		-- 최종작업일 
		SELECT	'(' + CONVERT(NVARCHAR(22), DATEADD(D, 0, MAX(등록일자)), 120) + ' 현재)' AS 최종작업일시
		FROM	신계약마스터 AS A(nolock)
		WHERE	A.계약일자 BETWEEN @계약시작일 AND @계약종료일
		AND		A.보험사코드 LIKE @n보험사코드
	    AND		ISNULL(A.계약자명, '') LIKE @계약자 + '%'
		AND		ISNULL(A.접수상태, '') LIKE @접수상태 + '%'
	END

	IF @GBN = '0'
	BEGIN -- 첫번째탭, 장기신계약조회 --------------------------------------
		CREATE TABLE #점포(
			점포코드   NVARCHAR(10)
			,순서3      NUMERIC(18,0)
		)

		-- 점포 부분 집계
		INSERT INTO #점포
		SELECT	점포코드, 순서3
		FROM	F_ORG_TopDown_현시점(@new점포코드)
		ORDER BY 순서3
		 
		-- 기본 데이터 집계
		SELECT	 SW.사업단명
		        ,SW.본부명
				,SW.단축본부명 
				,ISNULL(SW.지점명,'') AS 지점명
				,ISNULL(SW.센터명,'') AS 센터명
				,ISNULL(SW.팀명,'')   AS 팀명
				,SW.사업단 
				,SW.본부
				,SW.지점
				,SW.센터
				,SW.팀
				,A.접수상태
				,A.보험사코드
				,DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
				,A.증권번호
				,A.모집인사용인코드 AS 사용인코드
				--,A.모집인사원코드 AS 사원코드
				,A.모집인사원코드 as 사원코드
				,SW.사원명
				, A.실납입보험료  AS 영수보험료
				,(CASE WHEN A.납입방법 = '월납' THEN A.월납P  ELSE 0 END) AS 월납P
				--,CONVERT(NUMERIC(18, 0), CASE WHEN ISNULL(A.납입방법,'') = '월납' THEN A.월납P ELSE A.월납환산P END) AS 월납환산P
				, 0 as MC
				,A.계약일자
				,ISNULL(A.계약자명,'') AS 계약자명
				,A.주피보험자
				,A.상품명
				,A.보종코드
				,A.납입방법 AS 납입주기
				,DBO.UFN_GET_NMCODE('IS22', A.보종코드) AS 보종명
				,CONVERT(NUMERIC(18, 0), 0) AS 순서3
				,10 AS 순서4
				--,CONVERT(NUMERIC(18, 1), (1 * (SH.공유율 / 100.0))) AS 건수
				, 1 건수
		INTO	#TMP_계약
		FROM	신계약마스터 AS A(nolock)
		--INNER JOIN
		--		수수료공유자 AS SH
		--ON		A.증권번호 = SH.증권번호
		--AND		A.보험사코드 = SH.보험사코드
		INNER JOIN
				사원마스터V AS SW
		ON		A.모집인사원코드 = SW.사원코드

		INNER JOIN #사원마스터 AS TS ON A.모집인사원코드 = TS.사원코드  --선택한 조직에 있는 대상자만 조회(※2019.06.27 백성흠 추가)

		INNER JOIN #보험사코드 SY ON A.보험사코드 = SY.보험사코드 
		WHERE	A.계약일자 BETWEEN @계약시작일 AND @계약종료일
		AND		A.모집인사원코드 LIKE @사원코드 + '%'
		AND     A.접수상태 = @접수상태
	    

	    IF @계약자 <> ''
		BEGIN
		     DELETE FROM #TMP_계약 WHERE 계약자명 NOT LIKE @계약자
		END 

		UPDATE	A
		SET		순서3 = C.순서3
		FROM	#tmp_계약 AS A
		INNER JOIN
				사원마스터V AS B
		ON		A.사원코드 = B.사원코드
		INNER JOIN
				점포마스터 AS C
		ON		B.직상점포코드 = C.점포코드  

		

		-- 회사계
		-- DROP TABLE #회사
		SELECT	'회사계' 사업단명 , '' AS 본부명, '' AS 단축본부명, '' AS 지점명, '' AS 센터명, '' AS 팀명, '' 사업단, '' AS 본부, '' AS 지점, '' AS 센터, '' AS 팀
				,'' AS 접수상태, '' AS 보험사코드, '' AS 보험사명, '' AS 증권번호
				,'' AS 사용인코드, '' AS 사원코드, '' AS 사원명
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(영수보험료, 0))) AS 영수보험료
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(월납P, 0))) AS 월납P
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(MC, 0))) AS MC
				,'' AS 계약일자, '' AS 계약자명, '' AS 주피보험자, '' AS 상품명, '' AS 보종코드, '' AS 납입주기, '' AS 보종명
				,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 0 AS 순서4, sum(건수) AS 건수
		INTO	#회사
		FROM	#TMP_계약

		-- 사업단별
		-- DROP TABLE #사업단
		SELECT	사업단명, '' 본부명, '' 단축본부명, '' AS 지점명, '' AS 센터명, '' AS 팀명,  사업단, '' 본부, '' AS 지점, '' AS 센터, '' AS 팀
				,'' AS 접수상태, '' AS 보험사코드, '' AS 보험사명, '' AS 증권번호
				,'' AS 사용인코드, '' AS 사원코드, '' AS 사원명
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(영수보험료, 0))) AS 영수보험료
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(월납P, 0))) AS 월납P
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(MC, 0))) AS MC
				,'' AS 계약일자, '' AS 계약자명, '' AS 주피보험자, '' AS 상품명, '' AS 보종코드, '' AS 납입주기, '' AS 보종명
				,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 1 AS 순서4, sum(건수) AS 건수
		INTO	#사업단
		FROM	#TMP_계약
		WHERE	사업단 LIKE @n사업단코드 + '%'
		GROUP BY 사업단명, 사업단

		-- 본부 순서 UPDATE
		UPDATE	A
		SET		순서3 = B.순서3
		FROM	#사업단 AS A
		INNER JOIN
				#점포 AS B
		ON		A.사업단 = B.점포코드

		-- 본부별
		-- DROP TABLE #본부
		SELECT	사업단명, 본부명, 단축본부명, '' AS 지점명, '' AS 센터명, '' AS 팀명, 사업단, 본부, '' AS 지점, '' AS 센터, '' AS 팀
				,'' AS 접수상태, '' AS 보험사코드, '' AS 보험사명, '' AS 증권번호
				,'' AS 사용인코드, '' AS 사원코드, '' AS 사원명
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(영수보험료, 0))) AS 영수보험료
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(월납P, 0))) AS 월납P
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(MC, 0))) AS MC
				,'' AS 계약일자, '' AS 계약자명, '' AS 주피보험자, '' AS 상품명, '' AS 보종코드, '' AS 납입주기, '' AS 보종명
				,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 2 AS 순서4, sum(건수) AS 건수
		INTO	#본부 
		FROM	#TMP_계약
		WHERE	본부 LIKE @n본부코드 + '%'
		GROUP BY 사업단명, 본부명, 단축본부명, 사업단, 본부

		-- 본부 순서 UPDATE
		UPDATE	A
		SET		순서3 = B.순서3
		FROM	#본부 AS A
		INNER JOIN
				#점포 AS B
		ON		A.본부 = B.점포코드
	  
		-- 지점별
		-- DROP TABLE #지점
		SELECT	사업단명, 본부명, 단축본부명,지점명, '' 센터명, '' AS 팀명, 사업단, 본부, 지점, '' 센터, '' AS 팀
				,'' AS 접수상태, '' AS 보험사코드, '' AS 보험사명, '' AS 증권번호
				,'' AS 사용인코드, '' AS 사원코드, '' AS 사원명
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(영수보험료, 0))) AS 영수보험료
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(월납P, 0))) AS 월납P
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(MC, 0))) AS MC
				,'' AS 계약일자, '' AS 계약자명, '' AS 주피보험자, '' AS 상품명, '' AS 보종코드, '' AS 납입주기, '' AS 보종명
				,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 3 AS 순서4, sum(건수) AS 건수
		INTO	#지점
		FROM	#TMP_계약
		WHERE	본부 LIKE @n본부코드 + '%'
		AND		지점 LIKE @n지점코드 + '%'
		GROUP BY 사업단명, 본부명, 단축본부명, 지점명, 사업단, 본부, 지점

		-- 지점 순서 UPDATE
		UPDATE	A
		SET		순서3 = B.순서3
		FROM	#지점 AS A
		INNER JOIN
				#점포 AS B
		ON		A.지점 = B.점포코드

		/*
		-- 팀별
		-- DROP TABLE #팀
		SELECT	본부명, 단축본부명, 지사명, 지점명, 팀명, 본부, 지사, 지점, 팀
				,'' AS 접수상태, '' AS 보험사코드, '' AS 보험사명, '' AS 증권번호
				,'' AS 사용인코드, '' AS 사원코드, '' AS 사원명
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(영수보험료, 0))) AS 영수보험료
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(월납P, 0))) AS 월납P
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(MC, 0))) AS MC
				,'' AS 계약일자, '' AS 계약자명, '' AS 주피보험자, '' AS 상품명, '' AS 보종코드, '' AS 납입주기, '' AS 보종명
				,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 4 AS 순서4, sum(건수) AS 건수
		INTO	#팀
		FROM	#TMP_계약
		WHERE	본부 LIKE @n본부코드 + '%'
		AND		지점 LIKE @n지점코드 + '%'
		AND		팀 LIKE @n팀코드 + '%'
		GROUP BY 본부명, 단축본부명, 지사명, 지점명, 팀명, 본부, 지사, 지점, 팀

		-- 팀 순서 UPDATE
		UPDATE	A
		SET		순서3 = B.순서3
		FROM	#팀 AS A
		INNER JOIN
				#점포 AS B
		ON		A.팀 = B.점포코드
		*/


		-- 최종결과... 
		IF(@사원코드 = '' ) -- AND @나의권한 <> '05')   
		BEGIN
			SELECT	* ,'1' AS sup_사업단, '1' AS sup_본부, '1' AS sup_지점
			FROM	(
			            SELECT	*
						FROM	#사업단
						UNION ALL
						SELECT	*
						FROM	#본부
						UNION ALL
						SELECT	*
						FROM	#지점
						/*UNION ALL
						SELECT	*
						FROM	#팀*/
						UNION ALL
						SELECT	*
						FROM	#회사
						UNION ALL
						SELECT	*
						FROM	#TMP_계약
						WHERE	ISNULL(사업단,'') LIKE @n사업단코드 + '%'
						AND		ISNULL(본부,'') LIKE @n본부코드 + '%'
						AND		ISNULL(지점,'') LIKE @n지점코드 + '%'
					) AS AA
			WHERE	NOT (순서3 = 0 AND 사업단명 <> '회사계') 
			ORDER BY 순서3, 순서4
		END
		/*
		IF(@사원코드 = '' AND @나의권한 = '05') -- 팀장?
		BEGIN
			SELECT	*, '1' AS sup_사업단, '1' AS sup_본부, '1' AS sup_지점
			FROM	(
						SELECT	*
						FROM	#팀
						WHERE	ISNULL(본부,'') LIKE @n본부코드 + '%'
						AND		ISNULL(지점,'') LIKE @n지점코드 + '%'
						AND		ISNULL(팀,'') LIKE @n팀코드 + '%'
						UNION ALL
						SELECT	*
						FROM	#TMP_계약
						WHERE	ISNULL(본부,'') LIKE @n본부코드 + '%'
						AND		ISNULL(지점,'') LIKE @n지점코드 + '%'
						AND		ISNULL(팀,'') LIKE @n팀코드 + '%'
					) AS AA
			WHERE	NOT (순서3 = 0 AND 사업단명 <> '회사계')
			ORDER BY 순서3, 순서4
		END
		*/

		IF(@사원코드 <> '')
		BEGIN
			SELECT	*, '1' AS sup_사업단, '1' AS sup_본부, '1' AS sup_지점
			FROM	(
						SELECT	*
						FROM	#TMP_계약
						WHERE	ISNULL(사업단,'') LIKE @n사업단코드 + '%'
						AND		ISNULL(본부,'') LIKE @n본부코드 + '%'
						AND		ISNULL(지점,'') LIKE @n지점코드 + '%'
					) AS AA
			WHERE	NOT (순서3 = 0 AND 사업단명 <> '회사계') 
			ORDER BY 순서3, 순서4
		END
	
	    DROP TABLE #TMP_계약;
	    DROP TABLE #사업단;
	    DROP TABLE #지점;
	    DROP TABLE #본부;
	    DROP TABLE #점포;
	    DROP TABLE #회사;	
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END