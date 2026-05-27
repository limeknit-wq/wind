
-- =============================================
-- Author:		박지영
-- Create date: 2020 01 13
-- Description:	집중관리 종신계약_다건설계 조회


  -- 기존 조회 쿼리...
-- select a.* from 리스크_종신다건설계사V a inner join F_ORG_TopDown('0000000000') OG on a.직상점포코드 = OG.점포코드  where 기준년월 = '201911'
-- select * from 리스크_종신다건설계사v
-- EXEC dbo.P_종신계약_다건설계_조회 '0000000000', '201911' ,'' ,'' ,'' ,'2' 
-- =============================================


-- 생성
CREATE PROCEDURE [dbo].[P_종신계약_다건설계_조회]
(
	@점포코드			VARCHAR(10)	= ''
	, @기준년월			VARCHAR(8)	= ''
	, @진행상태			VARCHAR(10)	= ''
	, @관련사원코드		VARCHAR(10)	= ''
	, @사유등록			VARCHAR(100)= ''
	, @인사유의자여부	VARCHAR(10)	= ''
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	if @진행상태 = '99' begin

		SELECT A.기준년월
		, A.진행상태
		, A.인사유의자여부
		, A.사유등록

		, A.사업단 AS 사업단코드
		, A.사업단명 AS 사업단
		, A.지점 AS 지점코드
		, A.지점명 AS 지점
		, A.관련사원코드 AS 사원코드
		, A.사원명

		, A.전전월건수
		, A.전전월보험료
		, A.전월건수
		, A.전월보험료
		  
		, A.종신건수
		, A.종신보험료
		  
		, A.신계약건수
		, A.신계약보험료
		
		, A.종신건수비율
		, A.종신보험료비율
		  
		, A.유지율_13회차
		, A.유지율_18회차
		, A.유지율_25회차
		, A.보증보험합계
		, A.RMS등급
					
		, 0 AS CHK

	FROM 리스크_종신다건설계사V AS A 
	INNER JOIN F_ORG_TopDown(@점포코드) OG on A.직상점포코드 = OG.점포코드
	
	WHERE 기준년월 = @기준년월
	AND	관련사원코드 LIKE @관련사원코드 +'%'
	AND	(
			(@인사유의자여부 = '1' AND 인사유의자여부 = 'Y')
			OR
			(@인사유의자여부 = '2' AND ISNULL(인사유의자여부, '') <> 'Y')
			OR
			(ISNULL(@인사유의자여부,'') = '' AND 1=1)
	)

	AND	(
			(@사유등록 = '1' AND ISNULL(A.사유등록,'') <> '')
			OR
			(@사유등록 = '2' AND ISNULL(A.사유등록, '') = '')
			OR
			(ISNULL(@사유등록,'') = '' AND 1=1)
	)

	AND		A.진행상태 <> '04' --본사승인

	ORDER BY OG.순서3

	end

	else begin
	
	SELECT A.기준년월
		, A.진행상태
		, A.인사유의자여부
		, A.사유등록

		, A.사업단 AS 사업단코드
		, A.사업단명 AS 사업단
		, A.지점 AS 지점코드
		, A.지점명 AS 지점
		, A.관련사원코드 AS 사원코드
		, A.사원명

		, A.전전월건수
		, A.전전월보험료
		, A.전월건수
		, A.전월보험료
		  
		, A.종신건수
		, A.종신보험료
		  
		, A.신계약건수
		, A.신계약보험료
		
		, A.종신건수비율
		, A.종신보험료비율
		  
		, A.유지율_13회차
		, A.유지율_18회차
		, A.유지율_25회차
		, A.보증보험합계
		, A.RMS등급
					
		, 0 AS CHK

	FROM 리스크_종신다건설계사V AS A 
	INNER JOIN F_ORG_TopDown(@점포코드) OG on A.직상점포코드 = OG.점포코드
	
	WHERE 기준년월 = @기준년월
	AND	관련사원코드 LIKE @관련사원코드 +'%'
	AND	(
			(@인사유의자여부 = '1' AND 인사유의자여부 = 'Y')
			OR
			(@인사유의자여부 = '2' AND ISNULL(인사유의자여부, '') <> 'Y')
			OR
			(ISNULL(@인사유의자여부,'') = '' AND 1=1)
	)

	AND	(
			(@사유등록 = '1' AND ISNULL(A.사유등록,'') <> '')
			OR
			(@사유등록 = '2' AND ISNULL(A.사유등록, '') = '')
			OR
			(ISNULL(@사유등록,'') = '' AND 1=1)
	)

	AND		A.진행상태 LIKE @진행상태 + '%'

	ORDER BY OG.순서3
	end

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	
END
