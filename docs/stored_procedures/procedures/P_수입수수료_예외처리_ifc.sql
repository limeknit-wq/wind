

-- =============================================
-- Author:		김진영
-- Create date: 2019.07.24
-- Description:	수입수수료_예외처리_조회
-- EXEC P_수입수수료_예외처리_bak20200309 '202001',N'ISR101',N'교보생명'
-- =============================================
CREATE PROCEDURE [dbo].[P_수입수수료_예외처리_ifc] 
	 @업적년월	 VARCHAR(10)='' 
	,@보험사코드 VARCHAR(10)=''
	,@보험사명   VARCHAR(50)=''	
AS
BEGIN 
	
	SET NOCOUNT ON;

	DECLARE @본문	NVARCHAR(500),
			@PARAMS NVARCHAR(50),
			@TOTAMT NUMERIC(18,0)

	CREATE TABLE #TMP_결과(
		임차         NUMERIC(18,0) DEFAULT 0,
		시책         NUMERIC(18,0) DEFAULT 0,
		기타         NUMERIC(18,0) DEFAULT 0 
	)

	--SET @보험사명 = (CASE WHEN @보험사명 = 'ABL생명'    THEN '알리안츠생명'
	--					  WHEN @보험사명 = '오렌지생명' THEN 'ING생명'
	--					  ELSE @보험사명 
	--				 END)

	IF EXISTS(SELECT 'X' FROM sysobjects WHERE NAME  = 'mega_ifc..Pay_'+@보험사명) 
	BEGIN
		SELECT	*
				,(SELECT TOP 1 STR_RELATION4 
				  FROM	SY_HRCODE WITH (NOLOCK) 
				  WHERE CL_CODE = 'IS320' 
				  AND	NM_CODE = A.지급_공제항목  
				  AND STR_RELATION3 = (CASE WHEN A.과표여부 ='Y' THEN '과표' ELSE '비과표' END )
				  ) 구분
		INTO	#TMP_임시
		FROM	Pay_수수료_예외처리2 AS A WITH (NOLOCK)
		WHERE	A.업적년월 = @업적년월 
		AND		A.보험사코드 = @보험사코드
		AND		A.예외처리구분 ='수입' 
		and		(보험사코드 is not null or 보험사코드 <> '') 

		SELECT  (CASE WHEN ISNULL(구분,'') = '' THEN '기타' ELSE 구분 END) AS 구분,ISNULL(지급액,0) - ISNULL(공제액,0) 금액 
		INTO	#TMP
		FROM	#TMP_임시

		INSERT INTO #TMP_결과(임차)
			SELECT ISNULL(SUM(금액),0) FROM #TMP WHERE 구분 ='임차'
		INSERT INTO #TMP_결과(시책)
			SELECT ISNULL(SUM(금액),0) FROM #TMP WHERE 구분 ='시책'
		INSERT INTO #TMP_결과(기타)
			SELECT ISNULL(SUM(금액),0) FROM #TMP WHERE 구분 ='기타'

		CREATE TABLE #TMP_최종(
			 항목명	 VARCHAR(30)
			,금액	 NUMERIC(18,0)
		)

		 -- 보험사별 합계값 구하기.
		SET @본문		= 'SELECT @TOT = ISNULL(SUM(합계),0) FROM mega_ifc..Pay_'+@보험사명+' WITH (NOLOCK) WHERE 업적년월 = '+@업적년월
		SET @PARAMS		= '@TOT AS NUMERIC(18,0) OUTPUT'

		EXEC SP_EXECUTESQL @본문,@PARAMS,@TOT=@TOTAMT OUTPUT
		
		--SELECT @TOTAMT AS TOTAMT

		INSERT INTO #TMP_최종(항목명,금액)
		SELECT '임차' AS 항목명,SUM(임차) AS 금액 FROM #TMP_결과
		UNION ALL SELECT '시책' AS 항목명,SUM(시책) AS 금액 FROM #TMP_결과
		UNION ALL SELECT '기타' AS 항목명,SUM(기타) AS 금액 FROM #TMP_결과
		UNION ALL SELECT '예외합계' AS 항목명,SUM(임차+시책+기타) AS 금액 FROM #TMP_결과
		UNION ALL SELECT '수수료계' AS 항목명,@TOTAMT AS 금액
	 --UNION ALL SELECT '전체합계' AS 항목명,SUM(임차+시책+기타) + @TOTAMT FROM #TMP_결과
	 
		select * from #TMP_최종

		DROP TABLE #TMP_임시
		DROP TABLE #TMP
		DROP TABLE #TMP_결과
		DROP TABLE #TMP_최종

  END
END

	 
  