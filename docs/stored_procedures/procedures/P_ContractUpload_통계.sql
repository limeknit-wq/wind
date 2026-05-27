-- =============================================
-- Author:		 
-- Create date: 2020.01.08
-- Description:	계약업로드 통계 조회

-- exec P_ContractUpload_통계 '20160401', '20160530', '', '신계약', '장기', 'ISR101'
-- exec P_ContractUpload_통계 NULL, '20160731', '20160819', '보유계약(선택)', '장기', 'ISR105'
-- exec P_ContractUpload_통계 null, '20170209', '20170201', '20170209', '보유계약', null, null

-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_통계]( 
	 @작업시작일자	VARCHAR(8)	= ''
	,@작업종료일자	VARCHAR(8)	= ''
	,@업로드구분	VARCHAR(20)	= ''
	,@계약구분		VARCHAR(10)	= ''
	,@보험사코드	VARCHAR(10)	= ''
	,@보험사구분	VARCHAR(2)	= ''	
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	CREATE TABLE #계약업로드_통계(
		기준일자		VARCHAR(8)
		,업로드구분		VARCHAR(20)
		,보험사코드		VARCHAR(15)
		,보험사명		VARCHAR(50)
		,신계약여부     varchar(1)
		,계약반영여부	VARCHAR(10)
		,수금반영여부   varchar(1)
		,처리건수		INT default 0 
		,원수사미매칭건 INT DEFAULT 0
	)

	DECLARE
		@n보험사코드	VARCHAR(10)
		, @n접수상태	VARCHAR(10)

	--SELECT @조회시작일자	= (CASE	WHEN ISNULL(@조회시작일자, '') = '' THEN '19000101' ELSE @조회시작일자 END)
	--SELECT @조회종료일자	= (CASE	WHEN ISNULL(@조회종료일자, '') = '' THEN '29991231' ELSE @조회종료일자 END)
	SELECT @작업시작일자	= (CASE	WHEN ISNULL(@작업시작일자, '') = '' THEN '19000101' ELSE @작업시작일자 END)
	SELECT @작업종료일자	= (CASE	WHEN ISNULL(@작업종료일자, '') = '' THEN '29991231' ELSE @작업종료일자 END)
	SELECT @n보험사코드		= (CASE	WHEN ISNULL(@보험사코드, '') = ''
									THEN
										(CASE	WHEN ISNULL(@보험사구분, '') = 'L'
												THEN
													'ISR1%'
												WHEN ISNULL(@보험사구분, '') = 'N'
												THEN
													'ISR2%'
												ELSE
													'%%'
												END)
									ELSE
										'%' + @보험사코드 + '%'
									END)

	IF @업로드구분 = '신계약'
	BEGIN
		IF @계약구분 IN ('0', '1')
		BEGIN
			IF @계약구분 = '0' SELECT @n접수상태 = '접수'
			IF @계약구분 = '1' SELECT @n접수상태 = '정산'

			INSERT INTO #계약업로드_통계(기준일자, 업로드구분, 보험사코드, 보험사명, 신계약여부, 계약반영여부, 처리건수)


			SELECT	작업일자 as 계약일자, case when 신계약여부 ='Y' then '신계약' else '보유' end, 보험사코드, DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
					,신계약여부, 계약반영여부,  COUNT(*) AS 처리건수
			FROM	신계약마스터_업로드 AS A(nolock)
			 WHERE	작업일자 >= @작업시작일자
			 AND	작업일자 <= @작업종료일자
			 AND	접수상태 LIKE @n접수상태 + '%'
			GROUP BY 작업일자, 보험사코드 ,신계약여부, 계약반영여부
			--order by 작업일자 desc, 보험사코드, 신계약여부 
		END
	END
	

	IF @업로드구분 = '보유계약'
	BEGIN
		INSERT INTO #계약업로드_통계(기준일자, 업로드구분, 보험사코드, 보험사명, 계약반영여부,수금반영여부, 처리건수)
		SELECT	작업일자, '보유계약', 보험사코드, DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
				, 계약반영여부, 수금반영여부,COUNT(*) AS 처리건수
		FROM	계약_장기보유계약업로드 AS A(nolock)
		where   작업일자 >= @작업시작일자
		  AND	작업일자 <= @작업종료일자 
		GROUP BY 작업일자, 보험사코드, 계약반영여부, 수금반영여부


		-- select * from #계약업로드_통계

		SELECT	A2.기준일자, A.보험사코드, count(*) 원수사미매칭건  --A.증권번호 as 보유계약증번, B.증권번호 as 원수사증번   
		 into #tmp_원수사업는증번  -- drop table #tmp_원수사업는증번
		FROM	계약마스터  AS A(nolock)
		 inner join #계약업로드_통계 A2 on A.보험사코드 = A2.보험사코드 
		 left outer join 계약_장기보유계약업로드 B(nolock) on A.보험사코드 = B.보험사코드 and A.증권번호 = B.증권번호 and A2.기준일자 = B.작업일자 
		where B.증권번호 is null  
		group by A2.기준일자, A.보험사코드 

		
		--select a.*,b.원수사미매칭건
		  update a set 원수사미매칭건 = b.원수사미매칭건
		  from #계약업로드_통계 a
		   inner join #tmp_원수사업는증번 b on a.기준일자 = b.기준일자 and a.보험사코드 = b.보험사코드 

	END

      /*
		IF @계약구분 = '2'
		BEGIN
			INSERT INTO #계약업로드_통계(기준일자, 업로드구분, 보험사코드, 보험사명, 계약반영여부, 처리건수)
			SELECT	영수일자, 업로드구분, 보험사코드, DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
					, 계약반영여부, COUNT(*) AS 처리건수
			FROM	계약_일반계약업로드 AS A
			WHERE	영수일자 >= @작업시작일자
			AND		영수일자 <= @작업종료일자
			AND		업로드구분 = @업로드구분
			GROUP BY 영수일자, 업로드구분, 보험사코드, 계약반영여부
		END

		IF @계약구분 = '자동차'
		BEGIN
			INSERT INTO #계약업로드_통계(기준일자, 업로드구분, 보험사코드, 보험사명, 계약반영여부, 처리건수)
			SELECT	업적년월, '신계약' AS 업로드구분, 보험사코드, DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
					, 처리구분, COUNT(*) AS 처리건수
			FROM	계약_자동차신계약업로드 AS A
			WHERE	업적년월 = left(@작업시작일자,6)
			GROUP BY 업적년월, 보험사코드, 처리구분
		END 
	END
	 
	IF @업로드구분 = '보유계약(선택)'
	BEGIN
		INSERT INTO #계약업로드_통계(기준일자, 업로드구분, 보험사코드, 보험사명, 계약반영여부, 처리건수)
		SELECT	작업일자, '보유계약(선택)', A.보험사코드, DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
				, 계약반영여부, COUNT(*) AS 처리건수
		FROM	계약_보유계약업로드 AS A
		LEFT OUTER JOIN
				계약마스터 AS B
		ON		A.보험사코드 = B.보험사코드
		AND		A.증권번호 = B.증권번호
		AND		B.계약일자 >= @작업시작일자
		AND		B.계약일자 <= @작업종료일자
		WHERE	작업일자 >= @작업시작일자
		AND		작업일자 <= @작업종료일자
		GROUP BY 작업일자, A.보험사코드, 계약반영여부
	END

	IF @업로드구분 = '수수료'
	BEGIN
		IF @계약구분 = '자동차'
		BEGIN
			INSERT INTO #계약업로드_통계(기준일자, 업로드구분, 보험사코드, 보험사명, 계약반영여부, 처리건수)
			SELECT	업적년월, '수수료' AS 업로드구분, 보험사코드, DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
					, 처리구분, COUNT(*) AS 처리건수
			FROM	계약_자동차수수료업로드 AS A
			WHERE	업적년월 = @작업시작일자
			GROUP BY 업적년월, 보험사코드, 처리구분
		END
	END
	 
	IF @업로드구분 = '수금'
	BEGIN
		SELECT @작업시작일자 = LEFT(@작업시작일자, 6)
		SELECT @작업종료일자 = LEFT(@작업종료일자, 6)

		INSERT INTO #계약업로드_통계(기준일자, 업로드구분, 보험사코드, 보험사명, 계약반영여부, 처리건수)
		SELECT	수금반영일자, '수금' AS 업로드구분, 보험사코드, DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
				, 계약반영여부, COUNT(*) AS 처리건수
		FROM	계약_수금업로드 AS A
		WHERE	수금반영일자 BETWEEN @작업시작일자 AND @작업종료일자
		GROUP BY 수금반영일자, 보험사코드, 계약반영여부
	END

	IF @업로드구분 = '계약상태변경'
	BEGIN
		INSERT INTO #계약업로드_통계(기준일자, 업로드구분, 보험사코드, 보험사명, 계약반영여부, 처리건수)
		SELECT	작업일자, '계약상태' AS 업로드구분, 보험사코드, DBO.UFN_GET_NMCODE('IS01', A.보험사코드) AS 보험사명
				, 계약반영여부, COUNT(*) AS 처리건수
		FROM	계약_계약상태업로드 AS A
		WHERE	계약일자 >= @조회시작일자
		AND		계약일자 <= @조회종료일자
		AND		작업일자 >= @작업시작일자
		AND		작업일자 <= @작업종료일자
		GROUP BY 작업일자, 보험사코드, 계약반영여부
	END
	*/
	-- 결과 조회
	SELECT	기준일자, 업로드구분, 보험사코드, 보험사명, 계약반영여부,수금반영여부, 처리건수,원수사미매칭건
	FROM	#계약업로드_통계
	WHERE	보험사코드 LIKE @n보험사코드
	ORDER BY 기준일자 desc, 보험사명, 계약반영여부 DESC

	DROP TABLE #계약업로드_통계;

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

