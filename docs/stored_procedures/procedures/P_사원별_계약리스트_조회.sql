
-- =============================================
-- Author:		김진영
-- Create date: 2020-09-28 
-- Description:	 종신계약_다건설계 조회 : 사원별 증권번호(계약)리스트


  -- 기존 조회 쿼리...
-- select a.* from 리스크_종신다건설계사V a inner join F_ORG_TopDown('0000000000') OG on a.직상점포코드 = OG.점포코드  where 기준년월 = '201911'
-- select * from 리스크_종신다건설계사v
-- EXEC dbo.P_종신계약_다건설계_조회 '0000000000', '201911' ,'' ,'' ,'' ,'2' 
-- =============================================


-- 생성
CREATE PROCEDURE [dbo].[P_사원별_계약리스트_조회]
(
	@사원코드			VARCHAR(10)	= ''
	, @기준년월			VARCHAR(8)	= ''
	, @구분				VARCHAR(30) = ''
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE 
	@전월    VARCHAR(6) = CONVERT(VARCHAR(6),DATEADD(M,-1,@기준년월+'01'),112),
	@전전월  VARCHAR(6) = CONVERT(VARCHAR(6),DATEADD(M,-2,@기준년월+'01'),112)

	if @구분 = '전전월종신' begin

		SELECT  LEFT(a.계약일자,6) 업적년월,a.증권번호, 수금사원코드, a.보종코드, 
			CASE WHEN a.보종코드 IN ('생종', '생CI', '생변종') THEN 원보험료 ELSE 0 END 보험료
		,	a.보험사코드, 보험사명, a.계약일자, 계약자명
		,	상품명
		,	최종납입회차
		,	LEFT(최종납입월도,6) AS 최종납입월도
		,	a.계약상태
		,   b.계약상태명 as 현재계약상태
		,	모집_사원명, 모집사원코드
		,	수금_사원명
	 FROM 리스크_종신단건설계사_계약집계 a(nolock)
	     inner join 계약마스터2v  b on a.관련사원코드 = b.수금사원코드 and a.보험사코드 = b.보험사코드 
		                                 and a.증권번호 = b.증권번호  AND ISNULL(b.수금사원코드,'') <> ''  
	  WHERE a.기준년월    = @기준년월  
		and LEFT(a.계약일자,6) =  @전전월 
		AND a.관련사원코드 = @사원코드
		AND a.보종코드 IN ('생종', '생CI', '생변종') 

/*
		FROM 계약마스터2V  A
--		WHERE LEFT(계약일자,6) BETWEEN @전전월 AND  @기준년월 -- 3개월자료를 가져온다.
		WHERE LEFT(계약일자,6) = @전전월 -- 3개월자료를 가져온다.
		AND 보종코드 IN ('생종', '생CI', '생변종') 
		AND ISNULL(수금사원코드,'') <> '' 
		AND 계약상태 IN ('C01')  -- 정상만 ? ('C05','C07','C08')  
		AND A.수금사원코드 = @사원코드
		  */

	end

	ELSE if @구분 = '직전월종신' begin

		SELECT  LEFT(a.계약일자,6) 업적년월, a.증권번호, 수금사원코드, a.보종코드,  
			CASE WHEN a.보종코드 IN ('생종', '생CI', '생변종') THEN 원보험료 ELSE 0 END 보험료
		,	a.보험사코드, 보험사명, a.계약일자, 계약자명
		,	상품명
		,	최종납입회차
		,	LEFT(최종납입월도,6) AS 최종납입월도
		,	a.계약상태
		,   b.계약상태명 as 현재계약상태
		,	모집_사원명, 모집사원코드
		,	수금_사원명
	 FROM 리스크_종신단건설계사_계약집계 a(nolock)
	     inner join 계약마스터2v  b on a.관련사원코드 = b.수금사원코드 and a.보험사코드 = b.보험사코드 
		                                 and a.증권번호 = b.증권번호  AND ISNULL(b.수금사원코드,'') <> ''  
	  WHERE a.기준년월    = @기준년월  
		and LEFT(a.계약일자,6) =  @전월 
		AND a.관련사원코드 = @사원코드
		AND a.보종코드 IN ('생종', '생CI', '생변종') 

		/*
		FROM 계약마스터2V  A
--		WHERE LEFT(계약일자,6) BETWEEN @전전월 AND  @기준년월 -- 3개월자료를 가져온다.
		WHERE LEFT(계약일자,6) = @전월 -- 3개월자료를 가져온다.
		AND 보종코드 IN ('생종', '생CI', '생변종') 
		AND ISNULL(수금사원코드,'') <> '' 
		AND 계약상태 IN ('C01')  -- 정상만 ? ('C05','C07','C08')  
		AND A.수금사원코드 = @사원코드
		*/
	END

	ELSE if @구분 = '종신' begin

		SELECT  LEFT(a.계약일자,6) 업적년월,a.증권번호, 수금사원코드, a.보종코드, -- 1 신계약_건수, 원보험료 AS 신계약_보험료, 
			CASE WHEN a.보종코드 IN ('생종', '생CI', '생변종') THEN 원보험료 ELSE 0 END 보험료
		,	a.보험사코드, 보험사명, a.계약일자, 계약자명
		,	상품명
		,	최종납입회차
		,	LEFT(최종납입월도,6) AS 최종납입월도
		,	a.계약상태
		,   b.계약상태명 as 현재계약상태
		,	모집_사원명, 모집사원코드
		,	수금_사원명

	  FROM 리스크_종신단건설계사_계약집계 a(nolock)
	     inner join 계약마스터2v  b on a.관련사원코드 = b.수금사원코드 and a.보험사코드 = b.보험사코드 
		                                 and a.증권번호 = b.증권번호  AND ISNULL(b.수금사원코드,'') <> ''  
	  WHERE a.기준년월    = @기준년월  
		and a.계약일자 like  @기준년월+'%'
		AND a.관련사원코드 = @사원코드
		AND a.보종코드 IN ('생종', '생CI', '생변종') 

		/*
		FROM 계약마스터2V  A
--		WHERE LEFT(계약일자,6) BETWEEN @전전월 AND  @기준년월 -- 3개월자료를 가져온다.
		WHERE LEFT(계약일자,6) = @기준년월-- 3개월자료를 가져온다.
		AND 보종코드 IN ('생종', '생CI', '생변종') 
		AND ISNULL(수금사원코드,'') <> '' 
		AND 계약상태 IN ('C01')  -- 정상만 ? ('C05','C07','C08')  
		AND A.수금사원코드 = @사원코드
		*/
	END

	ELSE if @구분 = '신계약' begin

		SELECT LEFT(a.계약일자,6) 업적년월, a.증권번호, b.수금사원코드, a.보종코드, 원보험료 AS 보험료
			,	a.보험사코드, 보험사명, a.계약일자, 계약자명
			,	상품명
			,	최종납입회차
			,	LEFT(최종납입월도,6) AS 최종납입월도
			,	a.계약상태
			,   b.계약상태명 as 현재계약상태
			,	모집_사원명, 모집사원코드
			,	수금_사원명, 수정일자, b.상태변경일자  
		FROM 리스크_종신단건설계사_계약집계 a(nolock)
		   inner join 계약마스터2v  b on a.관련사원코드 = b.수금사원코드 and a.보험사코드 = b.보험사코드 
		                                 and a.증권번호 = b.증권번호  AND ISNULL(b.수금사원코드,'') <> ''  
		WHERE a.기준년월    = @기준년월  
		 and a.계약일자 like  @기준년월+'%'
		 AND a.관련사원코드 = @사원코드

	END

	ELSE if @구분 = '당월' begin --계약다건설계사 화면 2021.02.26 추가
		SELECT	LEFT(B.계약일자,6) AS 업적년월, A.증권번호, A.수금사원코드, A.보종코드
				,A.원보험료 AS 보험료 
				,A.보험사코드, 보험사명, B.계약일자, 계약자명
				,상품명
				,최종납입회차
				,LEFT(최종납입월도,6) AS 최종납입월도
				,A.계약상태
				,B.계약상태명 AS 현재계약상태
				,모집_사원명 ,모집사원코드
				,수금_사원명
		FROM	리스크_계약다건설계사_당월상세 AS A
		INNER JOIN
				계약마스터_통계V AS B
		ON		A.증권번호 = B.증권번호
		WHERE	A.기준년월 = @기준년월
		AND		A.수금사원코드 = @사원코드
	END


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	-- select * from 리스크_종신다건설계사 where 기준년월 ='202101' and 관련사원코드 = 'M430670'

END
