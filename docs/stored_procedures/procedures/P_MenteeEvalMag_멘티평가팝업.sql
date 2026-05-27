-- =============================================
-- Author:		김진영
-- Create date: 2019.05.25
-- Description:	멘티평가 팝업
-- 최저업적대상자 팝업 참고

-- exec P_MinBusinessPostTarget_최저업적대상자팝업 '201903','001138'

-- exec P_MenteeEvalMag_멘티평가팝업 '201905','000555'
-- =============================================
CREATE PROCEDURE [dbo].[P_MenteeEvalMag_멘티평가팝업] 
	@기준년월	VARCHAR(6) = ''
	,@사원코드	VARCHAR(10) = '' 
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE
		@ONE_YEAR		VARCHAR(6) = ''
		,@TWO_YEAR		VARCHAR(6) = ''
		,@THREE_YEAR	VARCHAR(6) = ''
		,@FOUR_YEAR		VARCHAR(6) = ''
		,@FIVE_YEAR		VARCHAR(6) = ''
		,@SIX_YEAR		VARCHAR(6) = ''

	SELECT @ONE_YEAR	= CONVERT(VARCHAR(6), DATEADD(MONTH,-6,@기준년월+'01'),112)
	SELECT @TWO_YEAR	= CONVERT(VARCHAR(6), DATEADD(MONTH,-5,@기준년월+'01'),112)
	SELECT @THREE_YEAR	= CONVERT(VARCHAR(6), DATEADD(MONTH,-4,@기준년월+'01'),112)
	SELECT @FOUR_YEAR	= CONVERT(VARCHAR(6), DATEADD(MONTH,-3,@기준년월+'01'),112)
	SELECT @FIVE_YEAR	= CONVERT(VARCHAR(6), DATEADD(MONTH,-2,@기준년월+'01'),112)
	SELECT @SIX_YEAR	= CONVERT(VARCHAR(6), DATEADD(MONTH,-1,@기준년월+'01'),112)

	--DROP TABLE #TMP_월별
	CREATE TABLE #TMP_월별(
		사원코드			VARCHAR(10)
		,년월1_MC			NUMERIC(18,1) DEFAULT 0
		,년월1_C			NUMERIC(18,1) DEFAULT 0
		,년월2_MC			NUMERIC(18,1) DEFAULT 0
		,년월2_C			NUMERIC(18,1) DEFAULT 0
		,년월3_MC			NUMERIC(18,1) DEFAULT 0
		,년월3_C			NUMERIC(18,1) DEFAULT 0
		,년월4_MC			NUMERIC(18,1) DEFAULT 0
		,년월4_C			NUMERIC(18,1) DEFAULT 0
		,년월5_MC			NUMERIC(18,1) DEFAULT 0
		,년월5_C			NUMERIC(18,1) DEFAULT 0
		,년월6_MC			NUMERIC(18,1) DEFAULT 0
		,년월6_C			NUMERIC(18,1) DEFAULT 0

		,년월1				VARCHAR(6)
		,년월2				VARCHAR(6)
		,년월3				VARCHAR(6)
		,년월4				VARCHAR(6)
		,년월5				VARCHAR(6)
		,년월6				VARCHAR(6)
	)

	INSERT INTO #TMP_월별

	SELECT 사원코드
	, CASE WHEN 산출년월 = @ONE_YEAR THEN SUM(CASE WHEN 보험사코드 = 'ISR112' THEN MC ELSE 0 END) END AS 년월1_MC
	, CASE WHEN 산출년월 = @ONE_YEAR THEN SUM(CASE WHEN 보험사코드 <> 'ISR112' THEN MC ELSE 0 END) END AS 년월1_C

	, CASE WHEN 산출년월 = @TWO_YEAR THEN SUM(CASE WHEN 보험사코드 = 'ISR112' THEN MC ELSE 0 END) END AS 년월2_MC
	, CASE WHEN 산출년월 = @TWO_YEAR THEN SUM(CASE WHEN 보험사코드 <> 'ISR112' THEN MC ELSE 0 END) END AS 년월2_C
	
	, CASE WHEN 산출년월 = @THREE_YEAR THEN SUM(CASE WHEN 보험사코드 = 'ISR112' THEN MC ELSE 0 END) END AS 년월3_MC
	, CASE WHEN 산출년월 = @THREE_YEAR THEN SUM(CASE WHEN 보험사코드 <> 'ISR112' THEN MC ELSE 0 END) END AS 년월3_C

	, CASE WHEN 산출년월 = @FOUR_YEAR THEN SUM(CASE WHEN 보험사코드 = 'ISR112' THEN MC ELSE 0 END) END AS 년월4_MC
	, CASE WHEN 산출년월 = @FOUR_YEAR THEN SUM(CASE WHEN 보험사코드 <> 'ISR112' THEN MC ELSE 0 END) END AS 년월4_C

	, CASE WHEN 산출년월 = @FIVE_YEAR THEN SUM(CASE WHEN 보험사코드 = 'ISR112' THEN MC ELSE 0 END) END AS 년월5_MC
	, CASE WHEN 산출년월 = @FIVE_YEAR THEN SUM(CASE WHEN 보험사코드 <> 'ISR112' THEN MC ELSE 0 END) END AS 년월5_C

	, CASE WHEN 산출년월 = @SIX_YEAR THEN SUM(CASE WHEN 보험사코드 = 'ISR112' THEN MC ELSE 0 END) END AS 년월6_MC
	, CASE WHEN 산출년월 = @SIX_YEAR THEN SUM(CASE WHEN 보험사코드 <> 'ISR112' THEN MC ELSE 0 END) END AS 년월6_C

	, @ONE_YEAR	
	, @TWO_YEAR	
	, @THREE_YEAR
	, @FOUR_YEAR	
	, @FIVE_YEAR	
	, @SIX_YEAR	

	FROM 계약_유지율_보험사별 A
  
	WHERE 사원코드 = @사원코드
	AND 산출년월 BETWEEN @ONE_YEAR AND @SIX_YEAR AND 보험사코드 LIKE 'ISR1%'
	GROUP BY 산출년월, 사원코드

	SELECT TMP.사원코드
		,	M.사원명
		   ,MAX(년월1_MC) AS 년월1_MC
		   ,MAX(년월1_C	) AS 년월1_C
		   ,MAX(년월2_MC) AS 년월2_MC
		   ,MAX(년월2_C	) AS 년월2_C
		   ,MAX(년월3_MC) AS 년월3_MC
		   ,MAX(년월3_C	) AS 년월3_C
		   ,MAX(년월4_MC) AS 년월4_MC
		   ,MAX(년월4_C	) AS 년월4_C
		   ,MAX(년월5_MC) AS 년월5_MC
		   ,MAX(년월5_C	) AS 년월5_C
		   ,MAX(년월6_MC) AS 년월6_MC
		   ,MAX(년월6_C	) AS 년월6_C
		   ,년월1 
		   ,년월2
		   ,년월3
		   ,년월4
		   ,년월5
		   ,년월6

	FROM #TMP_월별 TMP
	INNER JOIN 사원마스터V M ON TMP.사원코드 = M.사원코드
	GROUP BY	TMP.사원코드
	,			M.사원명
	,			년월1 
	,			년월2
	,			년월3
	,			년월4
	,			년월5
	,			년월6
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
