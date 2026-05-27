-- =============================================
-- Author:		IC,Kim
-- Create date: 2016.05.15
-- Description:	신계약 접수정산(건별) - 장기 보험
-- 20171220 박병섭 K성적 업데이트

-- exec P_NewReceiptionCalcLowData_장기신계약접수정산건별_조회 '0','0000000676','접수','20170501','20170531','',NULL,'','216567'
-- exec P_NewReceiptionCalcLowData_장기신계약접수정산건별_조회 '0','0000000867','접수','20170901','20170931','',NULL,NULL,'ADMIN'
-- exec P_NewReceiptionCalcLowData_장기신계약접수정산건별_조회


-- =============================================
CREATE PROCEDURE [dbo].[P_NewReceiptionCalcLowData_장기신계약접수정산건별_조회](
	@GBN			VARCHAR(1)	= '0'
	,@점포코드		VARCHAR(10)	= ''
	,@접수상태		VARCHAR(10)	= ''
	,@계약시작일	VARCHAR(8)	= ''
	,@계약종료일	VARCHAR(8)	= ''
	,@보험사코드	VARCHAR(10)	= ''
	,@사원코드		VARCHAR(10)	= ''
	,@피보험자		VARCHAR(20) = ''
	,@조회사원		VARCHAR(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
		@n본부코드	VARCHAR(10) = ''
		,@n지사코드	VARCHAR(10) = ''
		,@n지점코드	VARCHAR(10) = ''
		,@n팀코드	VARCHAR(10) = ''

	SELECT	@접수상태		= ISNULL(@접수상태, '')
	SELECT	@보험사코드		= CASE WHEN ISNULL(@보험사코드, '') = '' THEN 'ISR000' ELSE @보험사코드 END
	SELECT	@사원코드		= ISNULL(@사원코드, '')
	SELECT	@피보험자		= ISNULL(@피보험자, '')

	-- 20170529 S 해당사원이 팀장A이면 해당사원의 팀까지만 실적을 모아서 보여준다.
	DECLARE
		@나의권한		VARCHAR(10) = ''
		,@new점포코드	VARCHAR(10) = ''

	SELECT	@나의권한		= CD_ORG_AUTHORITY FROM SY_SYSUSER WHERE NO_EMP = @조회사원
	SELECT	@new점포코드	= ISNULL(@점포코드, '0000000001')

	SELECT	@n본부코드		= ISNULL(본부, '')
			,@n지사코드		= ISNULL(지사, '')
			,@n지점코드		= ISNULL(지점, '')
			,@n팀코드		= ISNULL(팀, '')
	FROM	F_ORG_TopDown_현시점(@new점포코드)
	WHERE	점포코드 = @new점포코드

	IF @GBN = 'A'
	BEGIN
		-- 최종작업일 
		SELECT	'(' + CONVERT(NVARCHAR(22), DATEADD(D, 0, MAX(등록일자)), 120) + ' 현재)' AS 최종작업일시
		FROM	계약_장기신계약업로드 AS A (NOLOCK)
		WHERE	A.계약일자 BETWEEN @계약시작일 AND @계약종료일
		AND		(CASE WHEN @접수상태 = '' THEN '1' ELSE ISNULL(A.접수상태, '접수') END)
		=		(CASE WHEN @접수상태 = '' THEN '1' ELSE @접수상태 END)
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
		SELECT	A.본부명
				,A.단축본부명
				,A.지사명
				,ISNULL(A.지점명,'') 지점명
				,ISNULL(A.팀명,'') 팀명
				,A.본부
				,A.지사
				,A.지점
				,A.팀
				,A.접수상태
				,A.보험사코드
				,A.보험사명
				,A.증권번호
				,A.모집인사용인코드 AS 사용인코드
				,A.모집인사원코드 AS 사원코드
				,ISNULL(A.모집인사원명, '') AS 사원명
				,CONVERT(NUMERIC(18, 0), A.원보험료) AS 영수보험료 
				,(CASE WHEN A.납입방법 = '월납' THEN A.월납P ELSE 0 END) AS 월납P
				,CONVERT(NUMERIC(18, 0), CASE WHEN ISNULL(A.납입방법,'') = '월납' THEN A.월납P ELSE A.월납환산P END) AS 월납환산P
				,CONVERT(NUMERIC(18, 0), A.환산보험료) AS 환산성적
				,A.계약일자
				,A.계약자명
				,A.주피보험자
				,A.상품명
				,A.보종코드
				,A.납입방법 AS 납입주기
				,S2.NM_CODE AS 보종명
				,CONVERT(NUMERIC(18, 0), 0) 순서3, 10 AS 순서4, 1 AS 건수
		INTO	#TMP_계약
		FROM	계약_장기신계약업로드_시점별조직V AS A
		LEFT OUTER JOIN
				SY_HRCODE AS S2 (NOLOCK)
		ON		S2.CL_CODE = 'IS22'
		AND		A.보종코드 = S2.CD_CODE
		WHERE	A.계약일자 BETWEEN @계약시작일 AND @계약종료일
		AND		(CASE @보험사코드	WHEN '' THEN LEFT(A.보험사코드,3)
									WHEN 'ISR000' THEN LEFT(A.보험사코드,3)
									WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
									WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
									ELSE A.보험사코드
									END)
		=
				(CASE @보험사코드	WHEN '' THEN 'ISR'
									WHEN 'ISR000' THEN LEFT(@보험사코드,3)
									WHEN 'ISR100' THEN LEFT(@보험사코드,4)
									WHEN 'ISR200' THEN LEFT(@보험사코드,4)
									ELSE @보험사코드
									END)
		AND		A.모집인사원코드 LIKE @사원코드 + '%'
		AND		ISNULL(A.계약자명, '') LIKE @피보험자 + '%'
		AND		(CASE WHEN @접수상태 = '' THEN '1' ELSE ISNULL(A.접수상태, '접수') END)
		=		(CASE WHEN @접수상태 = '' THEN '1' ELSE @접수상태 END)
	  
		UPDATE	A
		SET		순서3 = C.순서3
		FROM	#tmp_계약 AS A
		INNER JOIN
				사원마스터V AS B (NOLOCK)
		ON		A.사원코드 = B.사원코드
		INNER JOIN
				점포마스터 AS C (NOLOCK)
		ON		B.직상점포코드 = C.점포코드  

		-- 회사계
		-- DROP TABLE #회사
		SELECT	'' AS 본부명, '회사계' AS 단축본부명, '' AS 지사명, '' AS 지점명, '' AS 팀명, '' AS 본부, '' AS 지사, '' AS 지점, '' AS 팀
				,'' AS 접수상태, '' AS 보험사코드, '' AS 보험사명, '' AS 증권번호
				,'' AS 사용인코드, '' AS 사원코드, '' AS 사원명
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(영수보험료, 0))) AS 영수보험료
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(월납P, 0))) AS 월납P
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(월납환산P, 0))) AS 월납환산P
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(환산성적, 0))) AS 환산성적
				,'' AS 계약일자, '' AS 계약자명, '' AS 주피보험자, '' AS 상품명, '' AS 보종코드, '' AS 납입주기, '' AS 보종명
				,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 0 AS 순서4, COUNT(*) AS 건수
		INTO	#회사
		FROM	#TMP_계약

		-- 본부별
		-- DROP TABLE #본부
		SELECT	본부명, 단축본부명, '' AS 지사명, '' AS 지점명, '' AS 팀명, 본부, '' AS 지사, '' AS 지점, '' AS 팀
				,'' AS 접수상태, '' AS 보험사코드, '' AS 보험사명, '' AS 증권번호
				,'' AS 사용인코드, '' AS 사원코드, '' AS 사원명
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(영수보험료, 0))) AS 영수보험료
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(월납P, 0))) AS 월납P
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(월납환산P, 0))) AS 월납환산P
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(환산성적, 0))) AS 환산성적
				,'' AS 계약일자, '' AS 계약자명, '' AS 주피보험자, '' AS 상품명, '' AS 보종코드, '' AS 납입주기, '' AS 보종명
				,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 1 AS 순서4, COUNT(*) AS 건수
		INTO	#본부 
		FROM	#TMP_계약
		WHERE	본부 LIKE @n본부코드 + '%'
		GROUP BY 본부명, 단축본부명, 본부

		-- 본부 순서 UPDATE
		UPDATE	A
		SET		순서3 = B.순서3
		FROM	#본부 AS A
		INNER JOIN
				#점포 AS B
		ON		A.본부 = B.점포코드
	  
		-- 지점별
		-- DROP TABLE #지점
		SELECT	본부명, 단축본부명, 지사명, 지점명, '' AS 팀명, 본부, 지사, 지점, '' AS 팀
				,'' AS 접수상태, '' AS 보험사코드, '' AS 보험사명, '' AS 증권번호
				,'' AS 사용인코드, '' AS 사원코드, '' AS 사원명
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(영수보험료, 0))) AS 영수보험료
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(월납P, 0))) AS 월납P
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(월납환산P, 0))) AS 월납환산P
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(환산성적, 0))) AS 환산성적
				,'' AS 계약일자, '' AS 계약자명, '' AS 주피보험자, '' AS 상품명, '' AS 보종코드, '' AS 납입주기, '' AS 보종명
				,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 3 AS 순서4, COUNT(*) AS 건수
		INTO	#지점
		FROM	#TMP_계약
		WHERE	본부 LIKE @n본부코드 + '%'
		AND		지점 LIKE @n지점코드 + '%'
		GROUP BY 본부명, 단축본부명, 지사명, 지점명, 본부, 지사, 지점

		-- 지점 순서 UPDATE
		UPDATE	A
		SET		순서3 = B.순서3
		FROM	#지점 AS A
		INNER JOIN
				#점포 AS B
		ON		A.지점 = B.점포코드

		-- 팀별
		-- DROP TABLE #팀
		SELECT	본부명, 단축본부명, 지사명, 지점명, 팀명, 본부, 지사, 지점, 팀
				,'' AS 접수상태, '' AS 보험사코드, '' AS 보험사명, '' AS 증권번호
				,'' AS 사용인코드, '' AS 사원코드, '' AS 사원명
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(영수보험료, 0))) AS 영수보험료
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(월납P, 0))) AS 월납P
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(월납환산P, 0))) AS 월납환산P
				,CONVERT(NUMERIC(18, 0), SUM(ISNULL(환산성적, 0))) AS 환산성적
				,'' AS 계약일자, '' AS 계약자명, '' AS 주피보험자, '' AS 상품명, '' AS 보종코드, '' AS 납입주기, '' AS 보종명
				,CONVERT(NUMERIC(18, 0), 0) AS 순서3, 4 AS 순서4, COUNT(*) AS 건수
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
		
		-- 최종결과... 
		IF(@사원코드 = '' AND @나의권한 <> '06')
		BEGIN
			SELECT	* ,'1' AS sup_본부, '1' AS sup_지점, '1' AS sup_팀
			FROM	(
						SELECT	*
						FROM	#본부
						UNION ALL
						SELECT	*
						FROM	#지점
						UNION ALL
						SELECT	*
						FROM	#팀
						UNION ALL
						SELECT	*
						FROM	#회사
						UNION ALL
						SELECT	*
						FROM	#TMP_계약
						WHERE	ISNULL(본부,'') LIKE @n본부코드 + '%'
						AND		ISNULL(지점,'') LIKE @n지점코드 + '%'
						AND		ISNULL(팀,'') LIKE @n팀코드 + '%'
					) AS AA
			WHERE	NOT (순서3 = 0 AND 단축본부명 <> '회사계') 
			ORDER BY 순서3, 순서4
		END

		IF(@사원코드 = '' AND @나의권한 = '06')
		BEGIN
			SELECT	*, '1' AS sup_본부, '1' AS sup_지점, '1' AS sup_팀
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
			WHERE	NOT (순서3 = 0 AND 단축본부명 <> '회사계')
			ORDER BY 순서3, 순서4
		END

		IF(@사원코드 <> '')
		BEGIN
			SELECT	*, '1' AS sup_본부, '1' AS sup_지점, '1' AS sup_팀
			FROM	(
						SELECT	*
						FROM	#TMP_계약
						WHERE	ISNULL(본부,'') LIKE @n본부코드 + '%'
						AND		ISNULL(지점,'') LIKE @n지점코드 + '%'
						AND		ISNULL(팀,'') LIKE @n팀코드 + '%'
					) AS AA
			WHERE	NOT (순서3 = 0 AND 단축본부명 <> '회사계') 
			ORDER BY 순서3, 순서4
		END
	END
END