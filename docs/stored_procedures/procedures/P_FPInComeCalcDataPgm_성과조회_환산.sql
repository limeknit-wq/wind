
/***************************************************************
-- 작성일	:	2018.02.05
-- 작성자	:	BSPARK
-- 설명		:	P_FPInComeCalcDataPgm_성과조회_환산

--	exec P_FPInComeCalcDataPgm_성과조회_환산 '201711', '0000000017', '', '','19000101','20180208',0,36,'','','성과'

***************************************************************/

CREATE PROCEDURE [dbo].[P_FPInComeCalcDataPgm_성과조회_환산]
  @업적년월        VARCHAR(6),
  @점포코드	       VARCHAR(10),  --코인스파트-KIC(0000000023)/CSLIFE(0000000008)/직영-지점채널(0000000017)... (※본부(0000000001)전체 집계 없음)
  @보험사코드      VARCHAR(10) = '',
  @증권번호        VARCHAR(20) = '',
  @계약시작일자    VARCHAR(8)  = '',
  @계약종료일자    VARCHAR(8)  = '',
  @시작회차		   VARCHAR(8)  = '',
  @종료회차		   VARCHAR(8)  = '',
  @보종코드		   VARCHAR(8)  = '',
  @사원코드	       VARCHAR(10) = '',
  @구분			   VARCHAR(10) = ''

AS  

SET QUOTED_IDENTIFIER ON    
SET NOCOUNT ON  


BEGIN

	CREATE TABLE #환산데이터(
	업적년월			varchar(10) NOT NULL,
	사원코드			varchar(15) NOT NULL,
	보험사구분			varchar(4) NULL,
	보험사코드			varchar(6) NULL,
	증권번호			varchar(30) NULL,
	계약상태			varchar(10) NULL,
	신계약건			int NULL,
	보험료				numeric(18, 0) NULL default 0,
	생보원수사환산		numeric(18, 0) NULL default 0,
	손보원수사수정보험	numeric(18, 0) NULL default 0,
	생보K환산			numeric(18, 0) NULL default 0,
	손보K환산			numeric(18, 0) NULL default 0,
	생보환수환산		numeric(18, 0) NULL default 0,
	손보환수환산		numeric(18, 0) NULL default 0,
	생보부활환산		numeric(18, 0) NULL default 0,
	손보부활환산		numeric(18, 0) NULL default 0,
	생보감액환산		numeric(18, 0) NULL default 0,
	손보감액환산		numeric(18, 0) NULL default 0,
	생보승환환산		numeric(18, 0) NULL default 0,
	손보승환환산		numeric(18, 0) NULL default 0,
	생보정산환산		numeric(18, 0) NULL default 0,
	생보성과율			numeric(10, 4) NULL default 0,
	손보성과율			numeric(10, 4) NULL default 0,
	지급율				numeric(10, 4) NULL default 0,
	생보성과수수료		numeric(18, 0) NULL default 0,
	생보유지수수료		numeric(18, 0) NULL default 0,
	생보유지선지급		numeric(18, 0) NULL default 0,
	손보성과수수료		numeric(18, 0) NULL default 0,
	손보유지수수료		numeric(18, 0) NULL default 0,
	익월수수료총계		numeric(18, 0) NULL default 0,
	)

    CREATE TABLE #환산성적결과(
	업적년월			varchar(10) NOT NULL,
	사원코드			varchar(15) NOT NULL,
	사원명				varchar(50) NULL,
	보험사구분			varchar(4) NULL,
	보험사코드			varchar(6) NULL,	
	보험사명			varchar(20) NULL,
	증권번호			varchar(30) NULL,
	신계약건			int NULL,
	보험료				numeric(18, 0) NULL default 0,
	생보원수사환산		numeric(18, 0) NULL default 0,
	손보원수사수정보험	numeric(18, 0) NULL default 0,
	생보K환산			numeric(18, 0) NULL default 0,
	손보K환산			numeric(18, 0) NULL default 0,
	생보환수환산		numeric(18, 0) NULL default 0,
	손보환수환산		numeric(18, 0) NULL default 0,
	생보부활환산		numeric(18, 0) NULL default 0,
	손보부활환산		numeric(18, 0) NULL default 0,
	생보감액환산		numeric(18, 0) NULL default 0,
	손보감액환산		numeric(18, 0) NULL default 0,
	생보승환환산		numeric(18, 0) NULL default 0,
	손보승환환산		numeric(18, 0) NULL default 0,
	생보정산환산		numeric(18, 0) NULL default 0,
	생보성과율			numeric(10, 4) NULL default 0,
	손보성과율			numeric(10, 4) NULL default 0,
	지급율				numeric(10, 4) NULL default 0,
	생보성과수수료		numeric(18, 0) NULL default 0,	
	생보유지선지급		numeric(18, 0) NULL default 0,
	생보유지수수료		numeric(18, 0) NULL default 0,
	손보성과수수료		numeric(18, 0) NULL default 0,
	손보유지수수료		numeric(18, 0) NULL default 0,
	익월수수료총계		numeric(18, 0) NULL default 0
	) 

	IF ( @구분 = '성과' )
	BEGIN
		INSERT INTO #환산데이터(업적년월,사원코드,보험사구분,보험사코드,증권번호,계약상태,신계약건,보험료,생보원수사환산,손보원수사수정보험	
		,생보K환산,손보K환산		
		,생보정산환산,생보성과율,손보성과율,지급율,생보성과수수료,생보유지수수료,생보유지선지급,손보성과수수료,손보유지수수료,익월수수료총계		
		)

		SELECT	A.업적년월
		,		A.사원코드
		,		CASE LEFT(B.CD_CODE,4) WHEN 'ISR1' THEN '생보'
									   WHEN 'ISR2' THEN '손보'
									   END  보험사구분
		,		A.보험사코드
		,		A.증권번호
		,		CASE WHEN A.납입회차 = 1 THEN 'C01' ELSE A.계약상태 END 계약상태
		,		CASE WHEN A.납입회차 = 1 THEN 1 ELSE 0 END 신계약건
		,		보험료
		,		case when left(보험사코드,4) = 'ISR1' then isnull(초년도환산보험료,0) else 0 end		생보원수사환산
		,		case when left(보험사코드,4) = 'ISR2' then isnull(초년도환산보험료,0) else 0 end		손보원수사수정보험
		,		case when left(보험사코드,4) = 'ISR1' then isnull(정산성적,0) else 0 end	생보K환산
		,		case when left(보험사코드,4) = 'ISR2' then isnull(정산성적,0) else 0 end	손보K환산
		
		,		case when left(보험사코드,4) = 'ISR1' then isnull(정산성적,0) else 0 end	생보정산환산
		,		case when left(보험사코드,4) = 'ISR1'
					 then A.성과율	else 0.0 end				생보성과율
		,		case when left(보험사코드,4) = 'ISR2'
					 then CASE WHEN A.납입회차 = 1 THEN A.지급율	else 0.0 end end				손보성과율
		,		A.지급율
		,		A.성과수수료				생보성과수수료
		,		case when left(보험사코드,4) = 'ISR1' then
					 case when 납입회차 <> 1 then isnull(지급수수료계,0) else 0 end end	생보유지수수료
		,		case when left(보험사코드,4) = 'ISR1' then
					 case when 납입회차 = 1 then isnull(지급수수료계,0) else 0 end end	생보유지선지급
		,		case when left(보험사코드,4) = 'ISR2' then 
					 case when 납입회차 = 1 then isnull(지급수수료계,0) else 0 end end	손보성과수수료
		,		case when left(보험사코드,4) = 'ISR2' then 
					 case when 납입회차 <> 1 then isnull(지급수수료계,0) else 0 end end	손보유지수수료
		,		convert(numeric(18,0),0)	익월수수료총계
		FROM	PAY_증권번호별_환산기초  A (NOLOCK)
		INNER JOIN SY_HRCODE B (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01'
		INNER JOIN F_ORG_TopDown(@점포코드) C ON A.직상점포코드 = C.점포코드
		WHERE	A.업적년월 = @업적년월
		AND		(A.납입회차 = 1 OR A.계약상태 = 'C08' OR A.계약상태 = 'C09')
		AND A.증권번호 like @증권번호 + '%'
		AND A.보종코드 like @보종코드 + '%'
		AND A.사원코드 like @사원코드 + '%'
		AND CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
							 ELSE A.보험사코드 END
		AND A.계약상태 NOT IN ('CAR','C15')
	END
	ELSE IF (@구분 = '유지')
	BEGIN
		INSERT INTO #환산데이터(업적년월,사원코드,보험사구분,보험사코드,증권번호,계약상태,신계약건,보험료,생보원수사환산,손보원수사수정보험	
		,생보K환산,손보K환산		
		,생보정산환산,생보성과율,손보성과율,지급율,생보성과수수료,생보유지수수료,생보유지선지급,손보성과수수료,손보유지수수료,익월수수료총계		
		)
		SELECT	A.업적년월
		,		A.사원코드
		,		CASE LEFT(B.CD_CODE,4) WHEN 'ISR1' THEN '생보'
									   WHEN 'ISR2' THEN '손보'
									   END  보험사구분
		,		A.보험사코드
		,		A.증권번호
		,		CASE WHEN A.납입회차 = 1 THEN 'C01' ELSE A.계약상태 END 계약상태
		,		CASE WHEN A.납입회차 = 1 THEN 1 ELSE 0 END 신계약건
		,		보험료
		,		case when left(보험사코드,4) = 'ISR1' then isnull(초년도환산보험료,0) else 0 end		생보원수사환산
		,		case when left(보험사코드,4) = 'ISR2' then isnull(초년도환산보험료,0) else 0 end		손보원수사수정보험
		,		case when left(보험사코드,4) = 'ISR1' then isnull(정산성적,0) else 0 end	생보K환산
		,		case when left(보험사코드,4) = 'ISR2' then isnull(정산성적,0) else 0 end	손보K환산
		
		,		case when left(보험사코드,4) = 'ISR1' then isnull(정산성적,0) else 0 end	생보정산환산
		,		case when left(보험사코드,4) = 'ISR1'
					 then A.성과율	else 0.0 end				생보성과율
		,		case when left(보험사코드,4) = 'ISR2'
					 then CASE WHEN A.납입회차 = 1 THEN A.지급율	else 0.0 end end				손보성과율
		,		A.지급율
		,		A.성과수수료				생보성과수수료
		,		case when left(보험사코드,4) = 'ISR1' then
					 case when 납입회차 <> 1 then isnull(지급수수료계,0) else 0 end end	생보유지수수료
		,		case when left(보험사코드,4) = 'ISR1' then
					 case when 납입회차 = 1 then isnull(지급수수료계,0) else 0 end end	생보유지선지급
		,		case when left(보험사코드,4) = 'ISR2' then 
					 case when 납입회차 = 1 then isnull(지급수수료계,0) else 0 end end	손보성과수수료
		,		case when left(보험사코드,4) = 'ISR2' then 
					 case when 납입회차 <> 1 then isnull(지급수수료계,0) else 0 end end	손보유지수수료
		,		convert(numeric(18,0),0)	익월수수료총계
		FROM	PAY_증권번호별_환산기초  A (NOLOCK)
		INNER JOIN SY_HRCODE B (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01'
		INNER JOIN F_ORG_TopDown(@점포코드) C ON A.직상점포코드 = C.점포코드
		WHERE	A.업적년월 = @업적년월
		AND		A.납입회차 > 1
		AND		A.납입회차 <= @종료회차
		AND A.증권번호 like @증권번호 + '%'
		AND A.보종코드 like @보종코드 + '%'
		AND A.사원코드 like @사원코드 + '%'
		AND CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
							 ELSE A.보험사코드 END
		AND A.계약상태 = 'C02'
	END
	ELSE IF (@구분 = '환수')
	BEGIN
		INSERT INTO #환산데이터(업적년월,사원코드,보험사구분,보험사코드,증권번호,계약상태,신계약건,보험료,생보원수사환산,손보원수사수정보험	
		,생보K환산,손보K환산,생보환수환산,손보환수환산		
		,생보정산환산,생보성과율,손보성과율,지급율,생보성과수수료,생보유지수수료,생보유지선지급,손보성과수수료,손보유지수수료,익월수수료총계		
		)
		SELECT	A.업적년월
		,		A.사원코드
		,		CASE LEFT(B.CD_CODE,4) WHEN 'ISR1' THEN '생보'
									   WHEN 'ISR2' THEN '손보'
									   END  보험사구분
		,		A.보험사코드
		,		A.증권번호
		,		CASE WHEN A.납입회차 = 1 THEN 'C01' ELSE A.계약상태 END 계약상태
		,		CASE WHEN A.납입회차 = 1 THEN 1 ELSE 0 END 신계약건
		,		보험료
		,		case when left(보험사코드,4) = 'ISR1' then isnull(초년도환산보험료,0) else 0 end		생보원수사환산
		,		case when left(보험사코드,4) = 'ISR2' then isnull(초년도환산보험료,0) else 0 end		손보원수사수정보험
		,		case when left(보험사코드,4) = 'ISR1' then isnull(정산성적,0) else 0 end	생보K환산
		,		case when left(보험사코드,4) = 'ISR2' then isnull(정산성적,0) else 0 end	손보K환산
		,		case when left(보험사코드,4) = 'ISR1' 
					 then CASE WHEN 계약상태 = 'C08' THEN isnull(초년도환산보험료,0) else 0 end END		생보환수환산
		,		case when left(보험사코드,4) = 'ISR2' 
					 then CASE WHEN 계약상태 = 'C08' THEN isnull(초년도환산보험료,0) else 0 end END		손보환수환산
		
		,		case when left(보험사코드,4) = 'ISR1' then isnull(정산성적,0) else 0 end	생보정산환산
		,		case when left(보험사코드,4) = 'ISR1'
					 then A.성과율	else 0.0 end				생보성과율
		,		case when left(보험사코드,4) = 'ISR2'
					 then CASE WHEN A.납입회차 = 1 THEN A.지급율	else 0.0 end end				손보성과율
		,		A.지급율
		,		A.성과수수료				생보성과수수료
		,		case when left(보험사코드,4) = 'ISR1' then
					 case when 납입회차 <> 1 then isnull(지급수수료계,0) else 0 end end	생보유지수수료
		,		case when left(보험사코드,4) = 'ISR1' then
					 case when 납입회차 = 1 then isnull(지급수수료계,0) else 0 end end	생보유지선지급
		,		case when left(보험사코드,4) = 'ISR2' then 
					 case when 납입회차 = 1 then isnull(지급수수료계,0) else 0 end end	손보성과수수료
		,		case when left(보험사코드,4) = 'ISR2' then 
					 case when 납입회차 <> 1 then isnull(지급수수료계,0) else 0 end end	손보유지수수료
		,		convert(numeric(18,0),0)	익월수수료총계
		FROM	PAY_증권번호별_환산기초  A (NOLOCK)
		INNER JOIN SY_HRCODE B (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01'
		INNER JOIN F_ORG_TopDown(@점포코드) C ON A.직상점포코드 = C.점포코드
		WHERE	A.업적년월 = @업적년월
		AND		A.납입회차 >= @시작회차
		AND		A.납입회차 <= @종료회차
		AND A.증권번호 like @증권번호 + '%'
		AND A.보종코드 like @보종코드 + '%'
		AND A.사원코드 like @사원코드 + '%'
		AND CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
							 ELSE A.보험사코드 END
		AND A.계약상태 = 'C08'
	END
	ELSE IF (@구분 = '부활')
	BEGIN
		INSERT INTO #환산데이터(업적년월,사원코드,보험사구분,보험사코드,증권번호,계약상태,신계약건,보험료,생보원수사환산,손보원수사수정보험	
		,생보K환산,손보K환산,생보부활환산,손보부활환산	
		,생보정산환산,생보성과율,손보성과율,지급율,생보성과수수료,생보유지수수료,생보유지선지급,손보성과수수료,손보유지수수료,익월수수료총계		
		)
		SELECT	A.업적년월
		,		A.사원코드
		,		CASE LEFT(B.CD_CODE,4) WHEN 'ISR1' THEN '생보'
									   WHEN 'ISR2' THEN '손보'
									   END  보험사구분
		,		A.보험사코드
		,		A.증권번호
		,		CASE WHEN A.납입회차 = 1 THEN 'C01' ELSE A.계약상태 END 계약상태
		,		CASE WHEN A.납입회차 = 1 THEN 1 ELSE 0 END 신계약건
		,		보험료
		,		case when left(보험사코드,4) = 'ISR1' then isnull(초년도환산보험료,0) else 0 end		생보원수사환산
		,		case when left(보험사코드,4) = 'ISR2' then isnull(초년도환산보험료,0) else 0 end		손보원수사수정보험
		,		case when left(보험사코드,4) = 'ISR1' then isnull(정산성적,0) else 0 end	생보K환산
		,		case when left(보험사코드,4) = 'ISR2' then isnull(정산성적,0) else 0 end	손보K환산
		
		,		case when left(보험사코드,4) = 'ISR1' 
					 then CASE WHEN 계약상태 = 'C09' THEN isnull(초년도환산보험료,0) else 0 end END		생보부활환산
		,		case when left(보험사코드,4) = 'ISR2' 
					 then CASE WHEN 계약상태 = 'C09' THEN isnull(초년도환산보험료,0) else 0 end END		손보부활환산
		
		,		case when left(보험사코드,4) = 'ISR1' then isnull(정산성적,0) else 0 end	생보정산환산
		,		case when left(보험사코드,4) = 'ISR1'
					 then A.성과율	else 0.0 end				생보성과율
		,		case when left(보험사코드,4) = 'ISR2'
					 then CASE WHEN A.납입회차 = 1 THEN A.지급율	else 0.0 end end				손보성과율
		,		A.지급율
		,		A.성과수수료				생보성과수수료
		,		case when left(보험사코드,4) = 'ISR1' then
					 case when 납입회차 <> 1 then isnull(지급수수료계,0) else 0 end end	생보유지수수료
		,		case when left(보험사코드,4) = 'ISR1' then
					 case when 납입회차 = 1 then isnull(지급수수료계,0) else 0 end end	생보유지선지급
		,		case when left(보험사코드,4) = 'ISR2' then 
					 case when 납입회차 = 1 then isnull(지급수수료계,0) else 0 end end	손보성과수수료
		,		case when left(보험사코드,4) = 'ISR2' then 
					 case when 납입회차 <> 1 then isnull(지급수수료계,0) else 0 end end	손보유지수수료
		,		convert(numeric(18,0),0)	익월수수료총계
		FROM	PAY_증권번호별_환산기초  A (NOLOCK)
		INNER JOIN SY_HRCODE B (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01'
		INNER JOIN F_ORG_TopDown(@점포코드) C ON A.직상점포코드 = C.점포코드
		WHERE	A.업적년월 = @업적년월
		AND		A.납입회차 >= @시작회차
		AND		A.납입회차 <= @종료회차
		AND A.증권번호 like @증권번호 + '%'
		AND A.보종코드 like @보종코드 + '%'
		AND A.사원코드 like @사원코드 + '%'
		AND CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
							 ELSE A.보험사코드 END
		AND A.계약상태 = 'C09'
	END
	ELSE IF (@구분 = '감액')
	BEGIN
		INSERT INTO #환산데이터(업적년월,사원코드,보험사구분,보험사코드,증권번호,계약상태,신계약건,보험료,생보원수사환산,손보원수사수정보험	
		,생보K환산,손보K환산,생보감액환산,손보감액환산		
		,생보정산환산,생보성과율,손보성과율,지급율,생보성과수수료,생보유지수수료,생보유지선지급,손보성과수수료,손보유지수수료,익월수수료총계		
		)
		SELECT	A.업적년월
		,		A.사원코드
		,		CASE LEFT(B.CD_CODE,4) WHEN 'ISR1' THEN '생보'
									   WHEN 'ISR2' THEN '손보'
									   END  보험사구분
		,		A.보험사코드
		,		A.증권번호
		,		CASE WHEN A.납입회차 = 1 THEN 'C01' ELSE A.계약상태 END 계약상태
		,		CASE WHEN A.납입회차 = 1 THEN 1 ELSE 0 END 신계약건
		,		보험료
		,		case when left(보험사코드,4) = 'ISR1' then isnull(초년도환산보험료,0) else 0 end		생보원수사환산
		,		case when left(보험사코드,4) = 'ISR2' then isnull(초년도환산보험료,0) else 0 end		손보원수사수정보험
		,		case when left(보험사코드,4) = 'ISR1' then isnull(정산성적,0) else 0 end	생보K환산
		,		case when left(보험사코드,4) = 'ISR2' then isnull(정산성적,0) else 0 end	손보K환산
		
		,		case when left(보험사코드,4) = 'ISR1' 
					 then CASE WHEN 계약상태 = 'C10' THEN isnull(초년도환산보험료,0) else 0 end END		생보감액환산
		,		case when left(보험사코드,4) = 'ISR2' 
					 then CASE WHEN 계약상태 = 'C10' THEN isnull(초년도환산보험료,0) else 0 end END		손보감액환산
		
		,		case when left(보험사코드,4) = 'ISR1' then isnull(정산성적,0) else 0 end	생보정산환산
		,		case when left(보험사코드,4) = 'ISR1'
					 then A.성과율	else 0.0 end				생보성과율
		,		case when left(보험사코드,4) = 'ISR2'
					 then CASE WHEN A.납입회차 = 1 THEN A.지급율	else 0.0 end end				손보성과율
		,		A.지급율
		,		A.성과수수료				생보성과수수료
		,		case when left(보험사코드,4) = 'ISR1' then
					 case when 납입회차 <> 1 then isnull(지급수수료계,0) else 0 end end	생보유지수수료
		,		case when left(보험사코드,4) = 'ISR1' then
					 case when 납입회차 = 1 then isnull(지급수수료계,0) else 0 end end	생보유지선지급
		,		case when left(보험사코드,4) = 'ISR2' then 
					 case when 납입회차 = 1 then isnull(지급수수료계,0) else 0 end end	손보성과수수료
		,		case when left(보험사코드,4) = 'ISR2' then 
					 case when 납입회차 <> 1 then isnull(지급수수료계,0) else 0 end end	손보유지수수료
		,		convert(numeric(18,0),0)	익월수수료총계
		FROM	PAY_증권번호별_환산기초  A (NOLOCK)
		INNER JOIN SY_HRCODE B (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01'
		INNER JOIN F_ORG_TopDown(@점포코드) C ON A.직상점포코드 = C.점포코드
		WHERE	A.업적년월 = @업적년월
		AND		A.납입회차 >= @시작회차
		AND		A.납입회차 <= @종료회차
		AND A.증권번호 like @증권번호 + '%'
		AND A.보종코드 like @보종코드 + '%'
		AND A.사원코드 like @사원코드 + '%'
		AND CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
							 ELSE A.보험사코드 END
		AND A.계약상태 = 'C10'
	END
	ELSE IF (@구분 = '승환')
	BEGIN
		INSERT INTO #환산데이터(업적년월,사원코드,보험사구분,보험사코드,증권번호,계약상태,신계약건,보험료,생보원수사환산,손보원수사수정보험	
		,생보K환산,손보K환산,생보승환환산,손보승환환산		
		,생보정산환산,생보성과율,손보성과율,지급율,생보성과수수료,생보유지수수료,생보유지선지급,손보성과수수료,손보유지수수료,익월수수료총계		
		)
		SELECT	A.업적년월
		,		A.사원코드
		,		CASE LEFT(B.CD_CODE,4) WHEN 'ISR1' THEN '생보'
									   WHEN 'ISR2' THEN '손보'
									   END  보험사구분
		,		A.보험사코드
		,		A.증권번호
		,		CASE WHEN A.납입회차 = 1 THEN 'C01' ELSE A.계약상태 END 계약상태
		,		CASE WHEN A.납입회차 = 1 THEN 1 ELSE 0 END 신계약건
		,		보험료
		,		case when left(보험사코드,4) = 'ISR1' then isnull(초년도환산보험료,0) else 0 end		생보원수사환산
		,		case when left(보험사코드,4) = 'ISR2' then isnull(초년도환산보험료,0) else 0 end		손보원수사수정보험
		,		case when left(보험사코드,4) = 'ISR1' then isnull(정산성적,0) else 0 end	생보K환산
		,		case when left(보험사코드,4) = 'ISR2' then isnull(정산성적,0) else 0 end	손보K환산
		
		,		case when left(보험사코드,4) = 'ISR1' 
					 then CASE WHEN 계약상태 = 'C11' THEN isnull(초년도환산보험료,0) else 0 end END		생보승환환산
		,		case when left(보험사코드,4) = 'ISR2' 
					 then CASE WHEN 계약상태 = 'C11' THEN isnull(초년도환산보험료,0) else 0 end END		손보승환환산
		,		case when left(보험사코드,4) = 'ISR1' then isnull(정산성적,0) else 0 end	생보정산환산
		,		case when left(보험사코드,4) = 'ISR1'
					 then A.성과율	else 0.0 end				생보성과율
		,		case when left(보험사코드,4) = 'ISR2'
					 then CASE WHEN A.납입회차 = 1 THEN A.지급율	else 0.0 end end				손보성과율
		,		A.지급율
		,		A.성과수수료				생보성과수수료
		,		case when left(보험사코드,4) = 'ISR1' then
					 case when 납입회차 <> 1 then isnull(지급수수료계,0) else 0 end end	생보유지수수료
		,		case when left(보험사코드,4) = 'ISR1' then
					 case when 납입회차 = 1 then isnull(지급수수료계,0) else 0 end end	생보유지선지급
		,		case when left(보험사코드,4) = 'ISR2' then 
					 case when 납입회차 = 1 then isnull(지급수수료계,0) else 0 end end	손보성과수수료
		,		case when left(보험사코드,4) = 'ISR2' then 
					 case when 납입회차 <> 1 then isnull(지급수수료계,0) else 0 end end	손보유지수수료
		,		convert(numeric(18,0),0)	익월수수료총계
		FROM	PAY_증권번호별_환산기초  A (NOLOCK)
		INNER JOIN SY_HRCODE B (NOLOCK) ON A.보험사코드 = B.CD_CODE AND B.CL_CODE = 'IS01'
		INNER JOIN F_ORG_TopDown(@점포코드) C ON A.직상점포코드 = C.점포코드
		WHERE	A.업적년월 = @업적년월
		AND		A.납입회차 >= @시작회차
		AND		A.납입회차 <= @종료회차
		AND A.증권번호 like @증권번호 + '%'
		AND A.보종코드 like @보종코드 + '%'
		AND A.사원코드 like @사원코드 + '%'
		AND CASE @보험사코드 WHEN '' THEN '1'
							 WHEN 'ISR100' THEN LEFT(@보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(@보험사코드,4)
							 ELSE @보험사코드 END 
		  = CASE @보험사코드 WHEN '' THEN '1' 
							 WHEN 'ISR100' THEN LEFT(A.보험사코드,4)
							 WHEN 'ISR200' THEN LEFT(A.보험사코드,4)
							 ELSE A.보험사코드 END
		AND A.계약상태 = 'C11'
	END

	--사원별
	INSERT INTO #환산성적결과
	SELECT  A.업적년월
	,		A.사원코드
	,		B.사원명
	,		''		보험사구분
	,		''		보험사코드
	,		''		보험사명
	,		''		증권번호
	,		SUM(ISNULL(신계약건,0))				신계약건
	,		SUM(ISNULL(보험료,0))				보험료
	,		SUM(ISNULL(생보원수사환산,0))		생보원수사환산
	,		SUM(ISNULL(손보원수사수정보험,0))	손보원수사수정보험
	,		SUM(ISNULL(생보K환산,0))			생보K환산
	,		SUM(ISNULL(손보K환산,0))			손보K환산
	,		SUM(ISNULL(생보환수환산,0))			생보환수환산
	,		SUM(ISNULL(손보환수환산,0))			손보환수환산
	,		SUM(ISNULL(생보부활환산,0))			생보부활환산
	,		SUM(ISNULL(손보부활환산,0))			손보부활환산
	,		SUM(ISNULL(생보감액환산,0))			생보감액환산
	,		SUM(ISNULL(손보감액환산,0))			손보감액환산
	,		SUM(ISNULL(생보승환환산,0))			생보승환환산
	,		SUM(ISNULL(손보승환환산,0))			손보승환환산
	,		SUM(ISNULL(생보정산환산,0))			생보정산환산
	,		MAX(ISNULL(생보성과율,0))			생보성과율
	,		MAX(ISNULL(손보성과율,0))			손보성과율
	,		0.0 지급율
	,		SUM(ISNULL(생보성과수수료,0))		생보성과수수료
	,		SUM(ISNULL(생보유지선지급,0))		생보유지선지급
	,		SUM(ISNULL(생보유지수수료,0))		생보유지수수료
	,		SUM(ISNULL(손보성과수수료,0))		손보성과수수료
	,		SUM(ISNULL(손보유지수수료,0))		손보유지수수료
	,		CASE WHEN @구분 = '성과' THEN SUM(ISNULL(생보성과수수료,0)+ISNULL(생보유지선지급,0)+ISNULL(손보성과수수료,0))
				ELSE SUM(ISNULL(생보유지수수료,0)+ISNULL(손보유지수수료,0))
				END 		익월수수료총계
	FROM #환산데이터 A
		LEFT OUTER JOIN 사원마스터V B ON A.사원코드 = B.사원코드
	GROUP BY A.업적년월,A.사원코드, B.사원명
	ORDER BY A.사원코드
	
	

	--보험사구분별
	INSERT INTO #환산성적결과
	SELECT  A.업적년월
	,		A.사원코드
	,		B.사원명
	,		보험사구분
	,		''								AS 보험사코드
	,		''								AS 보험사명
	,		''								AS 증권번호
	,		SUM(ISNULL(신계약건,0))				신계약건
	,		SUM(ISNULL(보험료,0))				보험료
	,		SUM(ISNULL(생보원수사환산,0))		생보원수사환산
	,		SUM(ISNULL(손보원수사수정보험,0))	손보원수사수정보험
	,		SUM(ISNULL(생보K환산,0))			생보K환산
	,		SUM(ISNULL(손보K환산,0))			손보K환산
	,		SUM(ISNULL(생보환수환산,0))			생보환수환산
	,		SUM(ISNULL(손보환수환산,0))			손보환수환산
	,		SUM(ISNULL(생보부활환산,0))			생보부활환산
	,		SUM(ISNULL(손보부활환산,0))			손보부활환산
	,		SUM(ISNULL(생보감액환산,0))			생보감액환산
	,		SUM(ISNULL(손보감액환산,0))			손보감액환산
	,		SUM(ISNULL(생보승환환산,0))			생보승환환산
	,		SUM(ISNULL(손보승환환산,0))			손보승환환산
	,		SUM(ISNULL(생보정산환산,0))			생보정산환산
	,		MAX(ISNULL(생보성과율,0))			생보성과율
	,		MAX(ISNULL(손보성과율,0))			손보성과율
	,		0.0 지급율
	,		SUM(ISNULL(생보성과수수료,0))		생보성과수수료
	,		SUM(ISNULL(생보유지선지급,0))		생보유지선지급
	,		SUM(ISNULL(생보유지수수료,0))		생보유지수수료
	,		SUM(ISNULL(손보성과수수료,0))		손보성과수수료
	,		SUM(ISNULL(손보유지수수료,0))		손보유지수수료
	,		CASE WHEN @구분 = '성과' THEN SUM(ISNULL(생보성과수수료,0)+ISNULL(생보유지선지급,0)+ISNULL(손보성과수수료,0))
				ELSE SUM(ISNULL(생보유지수수료,0)+ISNULL(손보유지수수료,0))
				END 		익월수수료총계
	FROM #환산데이터 A
		LEFT OUTER JOIN 사원마스터V B ON A.사원코드 = B.사원코드
		LEFT OUTER JOIN SY_HRCODE C (NOLOCK) ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
	GROUP BY A.업적년월,A.사원코드, B.사원명,보험사구분
	ORDER BY A.사원코드,보험사구분

	--보험사별
	INSERT INTO #환산성적결과
	SELECT  A.업적년월
	,		A.사원코드
	,		B.사원명
	,		보험사구분
	,		A.보험사코드
	,		C.NM_CODE	AS 보험사명
	,		''		증권번호
	,		SUM(ISNULL(신계약건,0))				신계약건
	,		SUM(ISNULL(보험료,0))				보험료
	,		SUM(ISNULL(생보원수사환산,0))		생보원수사환산
	,		SUM(ISNULL(손보원수사수정보험,0))	손보원수사수정보험
	,		SUM(ISNULL(생보K환산,0))			생보K환산
	,		SUM(ISNULL(손보K환산,0))			손보K환산
	,		SUM(ISNULL(생보환수환산,0))			생보환수환산
	,		SUM(ISNULL(손보환수환산,0))			손보환수환산
	,		SUM(ISNULL(생보부활환산,0))			생보부활환산
	,		SUM(ISNULL(손보부활환산,0))			손보부활환산
	,		SUM(ISNULL(생보감액환산,0))			생보감액환산
	,		SUM(ISNULL(손보감액환산,0))			손보감액환산
	,		SUM(ISNULL(생보승환환산,0))			생보승환환산
	,		SUM(ISNULL(손보승환환산,0))			손보승환환산
	,		SUM(ISNULL(생보정산환산,0))			생보정산환산
	,		MAX(ISNULL(생보성과율,0))			생보성과율
	,		MAX(ISNULL(손보성과율,0))			손보성과율
	,		0.0 지급율
	,		SUM(ISNULL(생보성과수수료,0))		생보성과수수료
	,		SUM(ISNULL(생보유지선지급,0))		생보유지선지급
	,		SUM(ISNULL(생보유지수수료,0))		생보유지수수료
	,		SUM(ISNULL(손보성과수수료,0))		손보성과수수료
	,		SUM(ISNULL(손보유지수수료,0))		손보유지수수료
	,		CASE WHEN @구분 = '성과' THEN SUM(ISNULL(생보성과수수료,0)+ISNULL(생보유지선지급,0)+ISNULL(손보성과수수료,0))
				ELSE SUM(ISNULL(생보유지수수료,0)+ISNULL(손보유지수수료,0))
				END 		익월수수료총계
	FROM #환산데이터 A
		LEFT OUTER JOIN 사원마스터V B ON A.사원코드 = B.사원코드
		LEFT OUTER JOIN SY_HRCODE C (NOLOCK) ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
	GROUP BY A.업적년월,A.사원코드, B.사원명,보험사구분,보험사코드,C.NM_CODE
	ORDER BY A.사원코드,보험사구분,보험사코드

	-- 증권별
	INSERT INTO #환산성적결과
	SELECT  A.업적년월
	,		A.사원코드
	,		B.사원명
	,		보험사구분
	,		A.보험사코드
	,		C.NM_CODE	AS 보험사명
	,		A.증권번호
	,		SUM(ISNULL(신계약건,0))				신계약건
	,		SUM(ISNULL(보험료,0))				보험료
	,		SUM(ISNULL(생보원수사환산,0))		생보원수사환산
	,		SUM(ISNULL(손보원수사수정보험,0))	손보원수사수정보험
	,		SUM(ISNULL(생보K환산,0))			생보K환산
	,		SUM(ISNULL(손보K환산,0))			손보K환산
	,		SUM(ISNULL(생보환수환산,0))			생보환수환산
	,		SUM(ISNULL(손보환수환산,0))			손보환수환산
	,		SUM(ISNULL(생보부활환산,0))			생보부활환산
	,		SUM(ISNULL(손보부활환산,0))			손보부활환산
	,		SUM(ISNULL(생보감액환산,0))			생보감액환산
	,		SUM(ISNULL(손보감액환산,0))			손보감액환산
	,		SUM(ISNULL(생보승환환산,0))			생보승환환산
	,		SUM(ISNULL(손보승환환산,0))			손보승환환산
	,		SUM(ISNULL(생보정산환산,0))			생보정산환산
	,		MAX(ISNULL(생보성과율,0))			생보성과율
	,		MAX(ISNULL(손보성과율,0))			손보성과율
	,		MAX(ISNULL(지급율,0))				지급율
	,		SUM(ISNULL(생보성과수수료,0))		생보성과수수료
	,		SUM(ISNULL(생보유지선지급,0))		생보유지선지급
	,		SUM(ISNULL(생보유지수수료,0))		생보유지수수료
	,		SUM(ISNULL(손보성과수수료,0))		손보성과수수료
	,		SUM(ISNULL(손보유지수수료,0))		손보유지수수료
	,		CASE WHEN @구분 = '성과' THEN SUM(ISNULL(생보성과수수료,0)+ISNULL(생보유지선지급,0)+ISNULL(손보성과수수료,0))
				ELSE SUM(ISNULL(생보유지수수료,0)+ISNULL(손보유지수수료,0))
				END 		익월수수료총계
	FROM #환산데이터 A
		LEFT OUTER JOIN 사원마스터V B ON A.사원코드 = B.사원코드
		LEFT OUTER JOIN SY_HRCODE C (NOLOCK) ON A.보험사코드 = C.CD_CODE AND C.CL_CODE = 'IS01'
	GROUP BY A.업적년월,A.사원코드, B.사원명,보험사구분,보험사코드,C.NM_CODE, 증권번호
	ORDER BY A.사원코드,보험사구분,보험사코드, 증권번호


		SELECT	A.업적년월
		,		C.본부명
		,		C.지사명
		,		C.지점명
		,		C.팀명
		,		A.사원코드
		,		A.사원명
		,		A.보험사구분
		,		A.보험사명
		,		A.증권번호
		,		A.신계약건
		,		A.보험료
		,		A.생보원수사환산
		,		A.손보원수사수정보험
		,		A.생보K환산
		,		A.손보K환산
		,		A.생보환수환산
		,		A.손보환수환산
		,		A.생보부활환산
		,		A.손보부활환산
		,		A.생보감액환산
		,		A.손보감액환산
		,		A.생보승환환산
		,		A.손보승환환산
		,		A.생보정산환산
		,		A.생보성과율
		,		A.손보성과율
		,		A.지급율
		,		A.생보성과수수료
		,		A.생보유지선지급
		,		A.생보유지수수료
		,		A.손보성과수수료
		,		A.손보유지수수료
		,		A.익월수수료총계
		FROM	#환산성적결과 A
				INNER JOIN 사원마스터V B ON A.사원코드 = B.사원코드
				INNER JOIN 사원점포변경이력V C (NOLOCK) ON B.사원코드 = C.사원코드 AND A.업적년월 BETWEEN C.시작년월 AND C.종료년월
		--WHERE A.익월수수료총계 <> 0
		ORDER BY C.지점,C.팀, A.사원코드, A.보험사구분, A.보험사명, A.증권번호


END