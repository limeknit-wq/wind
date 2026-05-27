-- =============================================
-- Author:		김정기
-- Create date: 2019.07.09
-- Description:	수수료지급명세서_구수당팝업

-- exec P_PayPersonListF_수수료지급명세서_리포트_구수당팝업 '000021', '201904'
-- exec P_PayPersonListF_수수료지급명세서_리포트_구수당팝업 '000021', '201706'
--	select * from PAY_지급수수료_지급_구수당 where 지급년월 = '201904' and 사원코드 = '000021'
--	select * from PAY_지급수수료_환수_구수당 where 지급년월 = '201904' and 사원코드 = '000021'
--	select * from 수수료집계_사원_구수당 where 지급년월 = '201904' and 사원코드 = '000021'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayPersonListF_수수료지급명세서_리포트_구수당팝업] 
	@사원코드	varchar(10) = ''
	,@지급년월	varchar(6) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

		--declare
		--	@사원코드 varchar(10) = '000029'
		--	,@지급년월 varchar(6) = '201804'
		-- drop table #TMP_구수당결과
		
		CREATE TABLE #TMP_구수당결과 (
			지급년월	VARCHAR(10) NULL
			,본부명		VARCHAR(80) NULL
			,지점명		VARCHAR(80) NULL
			,사원코드	VARCHAR(10) NULL
			,사원명		VARCHAR(10) NULL
			,위촉일자	VARCHAR(10) NULL
			,구분		VARCHAR(80) NULL
			,수당항목	VARCHAR(80) NULL
			,비고		INT DEFAULT 0
		)
		
	--	select * From 사원점포변경이력 where 사원코드 = '000021'
	--	select * From 사원점포변경이력_시점별V where 사원코드 = '000021'

		
		INSERT INTO #TMP_구수당결과(지급년월, 본부명, 지점명, 사원코드, 사원명, 위촉일자, 구분, 수당항목, 비고)
		SELECT	A.지급년월, C.본부명, C.지점명, A.사원코드, B.사원명, B.위촉일자, '지급내역', A.수당구분, SUM(A.지급금액)
		FROM	PAY_지급수수료_지급_구수당 AS A
		INNER JOIN
				사원마스터 AS B
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원점포변경이력_시점별V AS C
		ON		A.사원코드 = C.사원코드
		AND		(CONVERT(VARCHAR(6),DATEADD(MM, -1, @지급년월+'01'),112) BETWEEN C.시작년월 AND C.종료년월)
		WHERE	A.사원코드 = @사원코드
		AND		A.지급년월 = @지급년월
		GROUP BY A.지급년월, C.본부명, C.지점명, A.사원코드, B.사원명, B.위촉일자, A.수당구분
		
		INSERT INTO #TMP_구수당결과(지급년월, 본부명, 지점명, 사원코드, 사원명, 위촉일자, 구분, 수당항목, 비고)
		SELECT	A.지급년월, C.본부명, C.지점명, A.사원코드, B.사원명, B.위촉일자,'환수내역', 수당구분, SUM(환수금액)
		FROM	PAY_지급수수료_환수_구수당 AS A
		INNER JOIN
				사원마스터 AS B
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원점포변경이력_시점별V AS C
		ON		A.사원코드 = C.사원코드
		AND		(CONVERT(VARCHAR(6),DATEADD(MM, -1, @지급년월+'01'),112) BETWEEN C.시작년월 AND C.종료년월)
		WHERE	A.사원코드 = @사원코드
		AND		A.지급년월 = @지급년월
		GROUP BY A.지급년월, C.본부명, C.지점명, A.사원코드, B.사원명, B.위촉일자, A.수당구분
		
		INSERT INTO #TMP_구수당결과(지급년월, 본부명, 지점명, 사원코드, 사원명, 위촉일자, 구분, 수당항목, 비고)
		SELECT	A.지급년월, C.본부명, C.지점명, A.사원코드, B.사원명, B.위촉일자,'총계', '금월수당계',금월수당계
		FROM	수수료집계_사원_구수당 AS A
		INNER JOIN
				사원마스터 AS B
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원점포변경이력_시점별V AS C
		ON		A.사원코드 = C.사원코드
		AND		(CONVERT(VARCHAR(6),DATEADD(MM, -1, @지급년월+'01'),112) BETWEEN C.시작년월 AND C.종료년월)
		WHERE	A.사원코드 = @사원코드
		AND		A.지급년월 = @지급년월
		
		INSERT INTO #TMP_구수당결과(지급년월, 본부명, 지점명, 사원코드, 사원명, 위촉일자, 구분, 수당항목, 비고)
		SELECT	A.지급년월, C.본부명, C.지점명, A.사원코드, B.사원명, B.위촉일자,'총계', '세전선지급합계',세전선지급합계
		FROM	수수료집계_사원_구수당 AS A
		INNER JOIN
				사원마스터 AS B
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원점포변경이력_시점별V AS C
		ON		A.사원코드 = C.사원코드
		AND		(CONVERT(VARCHAR(6),DATEADD(MM, -1, @지급년월+'01'),112) BETWEEN C.시작년월 AND C.종료년월)
		WHERE	A.사원코드 = @사원코드
		AND		A.지급년월 = @지급년월
		
		INSERT INTO #TMP_구수당결과(지급년월, 본부명, 지점명, 사원코드, 사원명, 위촉일자, 구분, 수당항목, 비고)
		SELECT	A.지급년월, C.본부명, C.지점명, A.사원코드, B.사원명, B.위촉일자,'총계', '과세표준금액',과세표준금액
		FROM	수수료집계_사원_구수당 AS A
		INNER JOIN
				사원마스터 AS B
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원점포변경이력_시점별V AS C
		ON		A.사원코드 = C.사원코드
		AND		(CONVERT(VARCHAR(6),DATEADD(MM, -1, @지급년월+'01'),112) BETWEEN C.시작년월 AND C.종료년월)
		WHERE	A.사원코드 = @사원코드
		AND		A.지급년월 = @지급년월
		
		
		INSERT INTO #TMP_구수당결과(지급년월, 본부명, 지점명, 사원코드, 사원명, 위촉일자, 구분, 수당항목, 비고)
		SELECT	A.지급년월, C.본부명, C.지점명, A.사원코드, B.사원명, B.위촉일자,'총계', '사업소득세',사업소득세
		FROM	수수료집계_사원_구수당 AS A
		INNER JOIN
				사원마스터 AS B
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원점포변경이력_시점별V AS C
		ON		A.사원코드 = C.사원코드
		AND		(CONVERT(VARCHAR(6),DATEADD(MM, -1, @지급년월+'01'),112) BETWEEN C.시작년월 AND C.종료년월)
		WHERE	A.사원코드 = @사원코드
		AND		A.지급년월 = @지급년월
		
		INSERT INTO #TMP_구수당결과(지급년월, 본부명, 지점명, 사원코드, 사원명, 위촉일자, 구분, 수당항목, 비고)
		SELECT	A.지급년월, C.본부명, C.지점명, A.사원코드, B.사원명, B.위촉일자,'총계', '지방소득세',지방소득세
		FROM	수수료집계_사원_구수당 AS A
		INNER JOIN
				사원마스터 AS B
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원점포변경이력_시점별V AS C
		ON		A.사원코드 = C.사원코드
		AND		(CONVERT(VARCHAR(6),DATEADD(MM, -1, @지급년월+'01'),112) BETWEEN C.시작년월 AND C.종료년월)
		WHERE	A.사원코드 = @사원코드
		AND		A.지급년월 = @지급년월
		
		
		INSERT INTO #TMP_구수당결과(지급년월, 본부명, 지점명, 사원코드, 사원명, 위촉일자, 구분, 수당항목, 비고)
		SELECT	A.지급년월, C.본부명, C.지점명, A.사원코드, B.사원명, B.위촉일자,'총계', '세금계',세금계
		FROM	수수료집계_사원_구수당 AS A
		INNER JOIN
				사원마스터 AS B
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원점포변경이력_시점별V AS C
		ON		A.사원코드 = C.사원코드
		AND		(CONVERT(VARCHAR(6),DATEADD(MM, -1, @지급년월+'01'),112) BETWEEN C.시작년월 AND C.종료년월)
		WHERE	A.사원코드 = @사원코드
		AND		A.지급년월 = @지급년월
		
		INSERT INTO #TMP_구수당결과(지급년월, 본부명, 지점명, 사원코드, 사원명, 위촉일자, 구분, 수당항목, 비고)
		SELECT	A.지급년월, C.본부명, C.지점명, A.사원코드, B.사원명, B.위촉일자,'총계', '공제계',공제계
		FROM	수수료집계_사원_구수당 AS A
		INNER JOIN
				사원마스터 AS B
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원점포변경이력_시점별V AS C
		ON		A.사원코드 = C.사원코드
		AND		(CONVERT(VARCHAR(6),DATEADD(MM, -1, @지급년월+'01'),112) BETWEEN C.시작년월 AND C.종료년월)
		WHERE	A.사원코드 = @사원코드
		AND		A.지급년월 = @지급년월
		
		INSERT INTO #TMP_구수당결과(지급년월, 본부명, 지점명, 사원코드, 사원명, 위촉일자, 구분, 수당항목, 비고)
		SELECT	A.지급년월, C.본부명, C.지점명, A.사원코드, B.사원명, B.위촉일자,'총계', '차인지급액',차인지급액
		FROM	수수료집계_사원_구수당 AS A
		INNER JOIN
				사원마스터 AS B
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원점포변경이력_시점별V AS C
		ON		A.사원코드 = C.사원코드
		AND		(CONVERT(VARCHAR(6),DATEADD(MM, -1, @지급년월+'01'),112) BETWEEN C.시작년월 AND C.종료년월)
		WHERE	A.사원코드 = @사원코드
		AND		A.지급년월 = @지급년월
		
		INSERT INTO #TMP_구수당결과(지급년월, 본부명, 지점명, 사원코드, 사원명, 위촉일자, 구분, 수당항목, 비고)
		SELECT	A.지급년월, C.본부명, C.지점명, A.사원코드, B.사원명, B.위촉일자,'총계', '실이체금액',실이체금액
		FROM	수수료집계_사원_구수당 AS A
		INNER JOIN
				사원마스터 AS B
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원점포변경이력_시점별V AS C
		ON		A.사원코드 = C.사원코드
		AND		(CONVERT(VARCHAR(6),DATEADD(MM, -1, @지급년월+'01'),112) BETWEEN C.시작년월 AND C.종료년월)
		WHERE	A.사원코드 = @사원코드
		AND		A.지급년월 = @지급년월
		
		
		
		SELECT * FROM #TMP_구수당결과
		DROP TABLE #TMP_구수당결과

		SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
