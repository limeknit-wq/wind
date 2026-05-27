


/*******************************************************************************************
                                수당명세서 조회

--화면 : 수수료 > 수당명세서 > 수당명세서(사업단) (조직도기준 : 시점별(업적년월) 기준)

--참고사항
   1.해당 화면에서 조직도는 [시점별(업적년월)] 기준으로 조회를 함으로 [사원점포변경이력_시점별V] 기준으로 함	
	-- 단,화면에서 사용되는 조직도가 현재 조직기준이면 (수수료집계_사원현재조직v : 기준으로 해야 함)
     (※2020.06.17 백성흠)

-- 생성일자 : 2020.06.17 백성흠
-- 수정일자 : 

-- EXEC P_수수료리스트2_시점별 '202001','202005','0000000008','','','','','M610012','',''

-- EXEC P_수수료리스트2_시점별 '202103','202103','0000000003','','','','','재직','','M210004'
********************************************************************************************/

CREATE procedure [dbo].[P_수수료리스트2_시점별]
   @시작일자   VARCHAR(6) = ''
  ,@종료일자   VARCHAR(6) = ''
  ,@사업단코드 VARCHAR(10) = ''
  ,@본부코드   VARCHAR(10) = ''
  ,@지점코드   VARCHAR(10) = ''
  ,@센터코드   VARCHAR(10) = ''
  ,@팀코드	   VARCHAR(10) = ''
  ,@사원코드   VARCHAR(10) = ''
  ,@재직구분   VARCHAR(10) = '재직'    -- 재직여부 재직/퇴직
  ,@조회사원   VARCHAR(10) = ''
AS
BEGIN

SET NOCOUNT ON;

declare @조직권한 varchar(10) = '';
	
	SELECT	@조직권한 = CD_ORG_AUTHORITY
	FROM	sy_sysuser (NOLOCK) 
	WHERE	NO_EMP = @조회사원

	if	@조직권한 not in ('00','01') and -- 전체, 사업단 제외
		not exists (select 'x' 
					from	마감마스터 (nolock)
					where	마감년월 = @종료일자
					and		급여조직오픈일 <= convert(varchar(8),getdate(),112) 
					and		본부코드 = @사업단코드
	)begin
		RAISERROR('아직 수수료 작업중입니다. (조회일자를 변경해보세요) !',16, 1, '', '', '')
		RETURN
	end

	if	@조직권한 = '99' and  -- 개인
		not exists (select 'x' 
					from	마감마스터 (nolock)
					where	마감년월 = @종료일자
					and		급여개인오픈일 <= convert(varchar(8),getdate(),112) 
					and		본부코드 = @사업단코드
	)begin
		RAISERROR('아직 수수료 작업중입니다. (조회일자를 변경해보세요) !',16, 1, '', '', '')
		RETURN
	end


DECLARE  @기준년월        VARCHAR(6) = ''
		,@기준년월말일자  VARCHAR(8) = ''
		,@기준년월익일자  VARCHAR(8) = ''
		,@당월업적년월	  VARCHAR(6) = ''
		;

IF ISNULL(@사원코드,'') = '' SET @사원코드   = '' 
IF ISNULL(@재직구분,'') = '전체'  SET @재직구분 = '';

SET @기준년월 = LEFT(@시작일자,6);
SET @기준년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MM,1,@기준년월+'01')),112);  
SET @기준년월익일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MM,2,@기준년월+'01')),112);
SET @당월업적년월 = CONVERT(VARCHAR(6),DATEADD(DD,-1,CONVERT(VARCHAR(6),GETDATE(),112)+'01'),112);

-------------------------------------------------------------------//시작
 IF (ISNULL(@조회사원,'') <> '' and @기준년월 = @당월업적년월) BEGIN -- 현시점만...
    -- 혹시 , 화면에 조직에 문제가 생길때...팀
    SELECT @사원코드 = isnull(사원코드,'')
      FROM 사원마스터V (NOLOCK) 
     WHERE 사원코드 = @조회사원
      AND 조직권한코드 = '99' --IN ('개인','FC' )
 
    -- 혹시 , 화면에 조직에 문제가 생길때...팀
    --SELECT @사업단코드 = 본부코드, @본부코드 = 지사코드, @지점코드 = 지점코드 , @팀코드= 팀코드
    SELECT @사업단코드 = 사업단, @본부코드 = 본부, @지점코드 = 지점, @센터코드 = 센터, @팀코드 = 팀
      FROM 사원마스터V (NOLOCK)
     WHERE 사원코드 = @조회사원
       AND 조직권한코드 >= '06' --IN ('팀','팀스텝' )
    
	SELECT @사업단코드 = 사업단, @본부코드 = 본부, @지점코드 = 지점, @센터코드 = 센터
      FROM 사원마스터V (NOLOCK)
     WHERE 사원코드 = @조회사원
       AND 조직권한코드 = '05' --'센터(팀)' 

    -- 혹시 , 화면에 조직에 문제가 생길때...지점
    --select @사업단코드 = 본부코드, @본부코드 = 지사코드, @지점코드 = 지점코드 
    SELECT @사업단코드 = 사업단, @본부코드 = 본부, @지점코드 = 지점
      FROM 사원마스터V (NOLOCK)
     WHERE 사원코드 = @조회사원
       AND 조직권한코드 = '04' --IN ('지점','지점스텝')

    -- 혹시, 화면에 조직 문제가 생길때.. 본부레벨,,,	 
    --SELECT @사업단코드 = 본부코드, @본부코드 = 지사코드 --, @지점코드 = 지점코드 
	SELECT @사업단코드 = 사업단, @본부코드 = 본부
      FROM 사원마스터V  (NOLOCK) 
	 WHERE 사원코드 = @조회사원
	   AND 조직권한코드  = '02' --IN ('본부','본부스텝')
END
-------------------------------------------------------------------//끝
  
--임시테이블
-------------------------------------------------------------------//시작
CREATE TABLE #수수료_집계(
   IDX               INT IDENTITY
  ,업적년월          VARCHAR(10)
  ,지급기준일        VARCHAR(10)
  ,지급일자	         VARCHAR(10)
  ,사원코드	         VARCHAR(10)
  ,사원명            VARCHAR(50)
  ,신계약건수        NUMERIC(18,0) DEFAULT 0
  ,신계약보험료      NUMERIC(18,0) DEFAULT 0
  ,유지계약건수      NUMERIC(18,0) DEFAULT 0
  ,유지계약보험료    NUMERIC(18,0) DEFAULT 0
  ,해약건수          NUMERIC(18,0) DEFAULT 0
  ,지급수수료        NUMERIC(18,0) DEFAULT 0
  ,세전지급액        NUMERIC(18,0) DEFAULT 0  
  ,세금              NUMERIC(18,0) DEFAULT 0
  ,실지급액          NUMERIC(18,0) DEFAULT 0
  			    
  ,세후지급공제      NUMERIC(18,0) DEFAULT 0
  ,당월환수액        NUMERIC(18,0) DEFAULT 0
  ,당월미환수잔액    NUMERIC(18,0) DEFAULT 0
  ,재직구분          VARCHAR(10)
  ,기타공제세후_누적 NUMERIC(18,0) DEFAULT 0  --메가리치 사용 (2018.03.06 백성흠 추가)
  ,사업단코드		varchar(10) 
)  

CREATE TABLE #대상자( 
  업적년월          VARCHAR(8)
  ,사원코드	        VARCHAR(10)
)
-------------------------------------------------------------------//끝

--조회조건에 맞는 대상자 조회(검색 월별 조직 사원 저장)
------------------------------------------------------------------------//시작
IF @사업단코드 = '0000000003'  --메가리치 테이블 변경
BEGIN
    INSERT INTO #대상자(업적년월, 사원코드) 
	--1.수수료당월 조직 존재자
	SELECT	A.업적년월, A.사원코드
	FROM	수수료집계_사원_메가리치  A (NOLOCK)
	INNER JOIN 
			사원점포변경이력 B (NOLOCK)
	ON		A.사원코드 = B.사원코드 
	AND		@기준년월말일자 BETWEEN B.시작년월 AND B.종료년월
	AND		B.채널	= @사업단코드
	AND		B.본부	LIKE @본부코드+'%'
    AND		B.지사	LIKE @지점코드+'%'
    AND		B.지점	LIKE @센터코드+'%'
    AND		B.팀	LIKE @팀코드+'%'
	WHERE	A.업적년월	= @기준년월
	AND		A.사원코드	LIKE @사원코드 +'%'
	UNION ALL
	--2.수수료당월 조직 미존재자 : 익월(수당지급년월) 조직 적용
	SELECT	A.업적년월, A.사원코드
	FROM	수수료집계_사원_메가리치  A (NOLOCK)
	LEFT OUTER JOIN 
			사원점포변경이력 B (NOLOCK)
	ON		A.사원코드 = B.사원코드 
	AND		@기준년월말일자 BETWEEN B.시작년월 AND B.종료년월
	AND		B.채널	= @사업단코드
	AND		B.본부	LIKE @본부코드+'%'
    AND		B.지사	LIKE @지점코드+'%'
    AND		B.지점	LIKE @센터코드+'%'
    AND		B.팀	LIKE @팀코드+'%'
	INNER JOIN 
			사원점포변경이력 C (NOLOCK)
	ON		A.사원코드 = C.사원코드 
	AND		@기준년월익일자 BETWEEN C.시작년월 AND C.종료년월
	AND		C.채널	= @사업단코드
	AND		C.본부	LIKE @본부코드+'%'
    AND		C.지사	LIKE @지점코드+'%'
    AND		C.지점	LIKE @센터코드+'%'
    AND		C.팀	LIKE @팀코드+'%'
	WHERE	A.업적년월	= @기준년월
	AND		A.사원코드	LIKE @사원코드 +'%'
	AND		B.사원코드 IS NULL
END
ELSE IF @사업단코드 = '0000004683'  --메가에프, 2021-09-13 추가
BEGIN
    INSERT INTO #대상자(업적년월, 사원코드) 
	--1.수수료당월 조직 존재자
	SELECT	A.업적년월, A.사원코드
	FROM	수수료집계_사원_메가에프  A (NOLOCK)
	INNER JOIN 
			사원점포변경이력 B (NOLOCK)
	ON		A.사원코드 = B.사원코드 
	AND		@기준년월말일자 BETWEEN B.시작년월 AND B.종료년월
	AND		B.채널	= @사업단코드
	AND		B.본부	LIKE @본부코드+'%'
    AND		B.지사	LIKE @지점코드+'%'
    AND		B.지점	LIKE @센터코드+'%'
    AND		B.팀	LIKE @팀코드+'%'
	WHERE	A.업적년월	= @기준년월
	AND		A.사원코드	LIKE @사원코드 +'%'
	UNION ALL
	--2.수수료당월 조직 미존재자 : 익월(수당지급년월) 조직 적용
	SELECT	A.업적년월, A.사원코드
	FROM	수수료집계_사원_메가에프  A (NOLOCK)
	LEFT OUTER JOIN 
			사원점포변경이력 B (NOLOCK)
	ON		A.사원코드 = B.사원코드 
	AND		@기준년월말일자 BETWEEN B.시작년월 AND B.종료년월
	AND		B.채널	= @사업단코드
	AND		B.본부	LIKE @본부코드+'%'
    AND		B.지사	LIKE @지점코드+'%'
    AND		B.지점	LIKE @센터코드+'%'
    AND		B.팀	LIKE @팀코드+'%'
	INNER JOIN 
			사원점포변경이력 C (NOLOCK)
	ON		A.사원코드 = C.사원코드 
	AND		@기준년월익일자 BETWEEN C.시작년월 AND C.종료년월
	AND		C.채널	= @사업단코드
	AND		C.본부	LIKE @본부코드+'%'
    AND		C.지사	LIKE @지점코드+'%'
    AND		C.지점	LIKE @센터코드+'%'
    AND		C.팀	LIKE @팀코드+'%'
	WHERE	A.업적년월	= @기준년월
	AND		A.사원코드	LIKE @사원코드 +'%'
	AND		B.사원코드 IS NULL
END
ELSE
BEGIN
	INSERT INTO #대상자(업적년월, 사원코드) 
	--1.수수료당월 조직 존재자
	SELECT	A.업적년월, A.사원코드
	FROM	수수료집계_사원  A (NOLOCK)
	INNER JOIN 
			사원점포변경이력 B (NOLOCK)
	ON		A.사원코드 = B.사원코드 
	AND		@기준년월말일자 BETWEEN B.시작년월 AND B.종료년월
	AND		B.채널	= @사업단코드
	AND		B.본부	LIKE @본부코드+'%'
    AND		B.지사	LIKE @지점코드+'%'
    AND		B.지점	LIKE @센터코드+'%'
    AND		B.팀	LIKE @팀코드+'%'
	WHERE	A.업적년월	= @기준년월
	AND		A.사원코드	LIKE @사원코드 +'%'
	UNION ALL
	--2.수수료당월 조직 미존재자 : 익월(수당지급년월) 조직 적용
	SELECT	A.업적년월, A.사원코드
	FROM	수수료집계_사원  A (NOLOCK)
	LEFT OUTER JOIN 
			사원점포변경이력 B (NOLOCK)
	ON		A.사원코드 = B.사원코드 
	AND		@기준년월말일자 BETWEEN B.시작년월 AND B.종료년월
	AND		B.채널	= @사업단코드
	AND		B.본부	LIKE @본부코드+'%'
    AND		B.지사	LIKE @지점코드+'%'
    AND		B.지점	LIKE @센터코드+'%'
    AND		B.팀	LIKE @팀코드+'%'
	INNER JOIN 
			사원점포변경이력 C (NOLOCK)
	ON		A.사원코드 = C.사원코드 
	AND		@기준년월익일자 BETWEEN C.시작년월 AND C.종료년월
	AND		C.채널	= @사업단코드
	AND		C.본부	LIKE @본부코드+'%'
    AND		C.지사	LIKE @지점코드+'%'
    AND		C.지점	LIKE @센터코드+'%'
    AND		C.팀	LIKE @팀코드+'%'
	WHERE	A.업적년월	= @기준년월
	AND		A.사원코드	LIKE @사원코드 +'%'
	AND		B.사원코드 IS NULL
END
------------------------------------------------------------------------//끝

IF @사업단코드 = '0000000010'  --메가라이프 해당함.
BEGIN
	INSERT INTO #수수료_집계
	       (업적년월, 지급기준일,지급일자,사원코드, 사원명,신계약건수,신계약보험료,유지계약건수, 유지계약보험료,
			해약건수,지급수수료,세전지급액,세금,실지급액,재직구분,세후지급공제,당월환수액,당월미환수잔액,사업단코드)
	SELECT LEFT(A.업적년월,6) AS 업적년월
	       ,CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MONTH, 1, A.업적년월+'01')),112) AS 지급기준일 --업적년월말일자
		   ,CONVERT(VARCHAR(8),DATEADD(MONTH, 1, A.업적년월+'27'),112)  AS 지급일자
		   ,A.사원코드, A.사원명 
		   ,A.신계약건수, A.신계약보험료, A.유지계약건수, A.유지계약보험료
		   ,ISNULL(A.해약건수,0) AS 해약건수,A.지급수수료,A.세전지급액,(A.소득세+A.주민세) AS 세금,실지급액
		   ,A.재직구분

		   ,(기타지급세후 + 기타공제세후) AS 세후지급공제

		   ,A.당월환수금액 AS 당월환수액
		   ,A.당월미환수잔액
		   ,A.본부코드 AS 사업단코드
	  FROM 수수료집계_사원현재조직V_수정 A (NOLOCK)		--현사원의 본부와 집계데이터의 본부가 틀린경우 집계데이터를 기준으로 봄
	       INNER JOIN #대상자 B ON A.사원코드 = B.사원코드 AND A.업적년월 = B.업적년월 
	 WHERE LEFT(A.업적년월,6) = LEFT(@시작일자,6) --BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
	   AND A.본부코드 = @사업단코드    --본부(사업단) 기본 조회해야 함.
END
ELSE IF @사업단코드 = '0000000003'  --메가리치 테이블 변경
BEGIN
    INSERT INTO #수수료_집계
	        (업적년월, 지급기준일,지급일자,사원코드, 사원명,신계약건수,신계약보험료,유지계약건수, 유지계약보험료,
			  해약건수,지급수수료,세전지급액,세금,실지급액,재직구분,세후지급공제,당월환수액,당월미환수잔액,사업단코드)
	SELECT LEFT(A.업적년월,6) AS 업적년월
	       ,CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MONTH, 1, A.업적년월+'01')),112) AS 지급기준일 --업적년월말일자 
		   ,CONVERT(VARCHAR(8),DATEADD(MONTH, 1, A.업적년월+'27'),112)  AS 지급일자
		   ,A.사원코드, A.사원명
		   ,A.신계약건수, A.신계약보험료, A.유지계약건수, A.유지계약보험료,ISNULL(해약건수,0) 해약건수,지급수수료,세전지급액,소득세+주민세 AS 세금,실지급액,재직구분

		   ,(기타지급세후 + 기타공제세후) AS 세후지급공제
		   ,A.당월환수금액 AS 당월환수액
		   ,A.당월미환수잔액
		   ,A.본부코드 AS 사업단코드
	  FROM 수수료집계_사원_메가리치현재조직v_수정 A (NOLOCK)
	       INNER JOIN #대상자 B ON A.사원코드 = B.사원코드 AND A.업적년월 = B.업적년월 
	 WHERE LEFT(A.업적년월,6)  = LEFT(@시작일자,6) --BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
	   AND A.본부코드 = @사업단코드    --본부(사업단) 기본 조회해야 함.
END
ELSE IF @사업단코드 = '0000004683'  --메가에프, 2021-09-13 추가
BEGIN
    INSERT INTO #수수료_집계
	        (업적년월, 지급기준일,지급일자,사원코드, 사원명,신계약건수,신계약보험료,유지계약건수, 유지계약보험료,
			  해약건수,지급수수료,세전지급액,세금,실지급액,재직구분,세후지급공제,당월환수액,당월미환수잔액,사업단코드)
	SELECT LEFT(A.업적년월,6) AS 업적년월
	       ,CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MONTH, 1, A.업적년월+'01')),112) AS 지급기준일 --업적년월말일자 
		   ,CONVERT(VARCHAR(8),DATEADD(MONTH, 1, A.업적년월+'27'),112)  AS 지급일자
		   ,A.사원코드, A.사원명
		   ,A.신계약건수, A.신계약보험료, A.유지계약건수, A.유지계약보험료,ISNULL(해약건수,0) 해약건수,지급수수료,세전지급액,소득세+주민세 AS 세금,실지급액,재직구분

		   ,(기타지급세후 + 기타공제세후) AS 세후지급공제
		   ,A.당월환수금액 AS 당월환수액
		   ,A.당월미환수잔액
		   ,A.본부코드 AS 사업단코드
	  FROM 수수료집계_사원_메가에프현재조직v_수정 A (NOLOCK)
	       INNER JOIN #대상자 B ON A.사원코드 = B.사원코드 AND A.업적년월 = B.업적년월 
	 WHERE LEFT(A.업적년월,6)  = LEFT(@시작일자,6) --BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
	   AND A.본부코드 = @사업단코드    --본부(사업단) 기본 조회해야 함.
END
ELSE
BEGIN
	INSERT INTO #수수료_집계
	        (업적년월, 지급기준일,지급일자,사원코드, 사원명,신계약건수,신계약보험료,유지계약건수, 유지계약보험료,
			  해약건수,지급수수료,세전지급액,세금,실지급액,재직구분,세후지급공제,당월환수액,당월미환수잔액,사업단코드)
	SELECT LEFT(A.업적년월,6) AS 업적년월
	       ,CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MONTH, 1, A.업적년월+'01')),112) AS 지급기준일 --업적년월말일자 
		   ,CONVERT(VARCHAR(8),DATEADD(MONTH, 1, A.업적년월+'27'),112)  AS 지급일자
		   ,A.사원코드, A.사원명
		   ,A.신계약건수, A.신계약보험료, A.유지계약건수, A.유지계약보험료,ISNULL(해약건수,0) 해약건수,지급수수료,세전지급액,소득세+주민세 AS 세금,실지급액,재직구분

		   ,(CASE WHEN 본부코드 = '0000000767'  --0000000767	메가솔로몬
		         THEN 기타지급세후
				 ELSE (기타지급세후 + 기타공제세후)
				 END) AS 세후지급공제
		   ,A.당월환수금액 AS 당월환수액
		   ,A.당월미환수잔액
		   ,A.본부코드 AS 사업단코드
	  FROM 수수료집계_사원현재조직V A (NOLOCK)
	       INNER JOIN #대상자 B ON A.사원코드 = B.사원코드 AND A.업적년월 = B.업적년월 
	 WHERE LEFT(A.업적년월,6)  = LEFT(@시작일자,6) --BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
	   AND A.본부코드 = @사업단코드    --본부(사업단) 기본 조회해야 함.
END

-- 사원코드로 조회시 본부코드값이 공백이므로 
IF (@사업단코드 = '' AND @사원코드 <> '') BEGIN
   --SELECT @사업단코드 = ISNULL(본부코드,'') FROM 사원마스터V (NOLOCK) WHERE 사원코드 = @사원코드;
   SELECT @사업단코드 = ISNULL(사업단,'') FROM 사원마스터V (NOLOCK) WHERE 사원코드 = @사원코드;
END


/*************************************************************************
             현대해상(자동차) : 자동차인 경우에는 SUM 처리 (시작)
-- 현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
-- ※사업단별로 [수수료집계_사원]테이블의 신계약보험료/유지계약보험료가 수수료 금액인 사업단 있으므로 
     우선적으로 메가라이프(0000000010), 메가금융서비스:메가부산(0000000006) 적용
**************************************************************************/
IF (@사업단코드 IN ('0000000006','0000000010'))  --메가금융서비스(메가부산),메가라이프
BEGIN
       --1.현대해상(자동차) 제외 자료
        SELECT   A.사원코드
		        ,A.업적년월
		        ,COUNT(*) AS 건수
				,SUM(ISNULL(A.납입보험료,0)) AS 보험료
                ,SUM(ISNULL(A.환산보험료,0)) AS 환산보험료
                ,SUM(ISNULL(A.지급액,0))     AS 수수료 
        INTO    #수수료건수금액 
        FROM    수수료상세_사원 A (NOLOCK)
		        INNER JOIN #수수료_집계 B (NOLOCK) ON A.사원코드 = B.사원코드 AND A.업적년월 = B.업적년월
        WHERE   LEFT(A.업적년월,6) BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
          AND   A.수수료명 IN ('초회수수료','모집수수료')
		  AND   NOT(제휴사 = 'ISR207' AND ISNULL(상품종류,'') = '자동차')    --※고정 
        GROUP BY A.사원코드,A.업적년월

       --1.현대해상(자동차) : 자동차인 경우에는 SUM 처리 할것(※MEGA GA 조하나 과장 요청 : 2020.06.11)
		INSERT #수수료건수금액(사원코드,업적년월,건수,보험료,환산보험료,수수료)
		SELECT AA.사원코드
		      ,AA.업적년월
              ,COUNT(*) AS 건수
              ,SUM(ISNULL(AA.납입보험료,0)) AS 보험료
              ,SUM(ISNULL(AA.환산보험료,0)) AS 환산보험료
              ,SUM(ISNULL(AA.지급액,0))     AS 수수료 
		FROM (
		      SELECT A.사원코드
		            ,A.업적년월
			        ,A.제휴사
		           
					,A.증권번호, A.회차
			        ,MAX(ISNULL(A.납입보험료,0)) AS 납입보험료
			        ,MAX(ISNULL(A.환산보험료,0)) AS 환산보험료
			        ,SUM(A.지급액) AS 지급액  
			        ,A.지급구분 
					,MAX(A.상품종류) AS 상품종류
               FROM 수수료상세_사원 A (NOLOCK)
				    INNER JOIN #수수료_집계 B (NOLOCK) ON A.사원코드 = B.사원코드 AND A.업적년월 = B.업적년월
              WHERE LEFT(A.업적년월,6) BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
			    AND   A.수수료명 IN ('초회수수료','모집수수료')
				AND A.지급액 <> 0
				AND A.제휴사 = 'ISR207'      --※고정             
		        AND ISNULL(상품종류,'') = '자동차'    --※고정
		       GROUP BY A.사원코드,A.업적년월,A.제휴사,A.증권번호,A.회차,A.지급구분
			  ) AA
	      GROUP BY AA.사원코드,AA.업적년월

        --3.전체 SUM 처리
		SELECT 사원코드
		      ,업적년월
		      ,SUM(건수)   AS 건수
			  ,SUM(보험료)     AS 보험료
              ,SUM(환산보험료) AS 환산보험료
              ,SUM(수수료)     AS 수수료
        INTO #수수료건수금액합계
		FROM #수수료건수금액
       GROUP BY 사원코드,업적년월

        --4.신계약 건수/보험료 설정(유지계약 건수/보험료 계산하지 않음)
        UPDATE A
	       SET A.신계약건수   = B.건수
		      ,A.신계약보험료 = B.보험료
          FROM #수수료_집계 A
		       INNER JOIN #수수료건수금액합계 B ON A.사원코드 = B.사원코드 AND A.업적년월 = B.업적년월

       DROP TABLE #수수료건수금액;
       DROP TABLE #수수료건수금액합계;
END
/*************************************************************************
             현대해상(자동차) : 자동차인 경우에는 SUM 처리 (끝)
**************************************************************************/

/*************************************************************************
             메가리치 -- 세후지급공제 누적값 계산 (시작)
-- (2018.03.06 백성흠 추가)
**************************************************************************/
IF @사업단코드 = '0000000003'  --메가리치만 해당함.
BEGIN
    --1.[당월환수금액]이 있는 사원자료 조회
    SELECT B.기준_업적년월, A.지급기준일, A.사원코드
      INTO #임시_대상자
      FROM #수수료_집계 A
           LEFT OUTER JOIN (SELECT 사원코드, MAX(업적년월) AS 기준_업적년월
    	                      FROM 수수료집계_사원_메가리치 (NOLOCK)
    						 WHERE 업적년월 <= LEFT(@종료일자,6)
    						   AND 전월미환수잔액 = 0
    						   AND 당월환수금액 <> 0							 
    						 GROUP BY 사원코드) B ON B.사원코드 = A.사원코드     
	 WHERE A.당월환수액 <> 0
	   AND A.업적년월 >= B.기준_업적년월

    --2.세후지급공제 금액 임시 저장
    SELECT A.업적년월, A.수금사원 AS 사원코드, ISNULL(A.지급액,0)-ISNULL(A.공제액,0) AS 기타공제세후
      INTO #임시_기타공제세후
      FROM PAY_수수료_예외처리2 A (NOLOCK)
     WHERE A.업적년월 <= LEFT(@종료일자,6)
       AND A.본부코드 = @사업단코드    --메가리치(0000000003)
       AND A.예외처리구분 = '지급'      
       AND A.과표여부 = 'N'
	   AND EXISTS(SELECT 'X' FROM #수수료_집계 WHERE 사원코드 = A.수금사원)

    --3.월별 세후지급공제 누계액 저장
    SELECT A.지급기준일, A.사원코드, SUM(ISNULL(B.기타공제세후,0)) AS 기타공제세후_누적
	  INTO #임시_누적값
      FROM #임시_대상자 A
	       LEFT OUTER JOIN #임시_기타공제세후 B ON A.사원코드 = B.사원코드 
		                                      AND (B.업적년월 BETWEEN A.기준_업적년월 AND LEFT(A.지급기준일,6))
	 GROUP BY A.지급기준일, A.사원코드

	--4.누적값 설정
	UPDATE A 
	   SET A.기타공제세후_누적 = B.기타공제세후_누적
	  FROM #수수료_집계 A
	       INNER JOIN #임시_누적값 B ON A.사원코드 = B.사원코드 AND A.지급기준일 = B.지급기준일 AND B.기타공제세후_누적 <> 0

    DROP TABLE #임시_대상자;
    DROP TABLE #임시_기타공제세후;
    DROP TABLE #임시_누적값;
END
/*************************************************************************
             메가리치 -- 세후지급공제 누적값 계산 (끝)
**************************************************************************/

/*************************************************************************
             메가에프 -- 세후지급공제 누적값 계산 (시작)
-- 2021-09-13 추가, 임준용
**************************************************************************/
IF @사업단코드 = '0000004683'  --메가에프만 해당함.
BEGIN
    --1.[당월환수금액]이 있는 사원자료 조회
    SELECT B.기준_업적년월, A.지급기준일, A.사원코드
      INTO #임시_대상자_메가에프
      FROM #수수료_집계 A
           LEFT OUTER JOIN (SELECT 사원코드, MAX(업적년월) AS 기준_업적년월
    	                      FROM 수수료집계_사원_메가에프 (NOLOCK)
    						 WHERE 업적년월 <= LEFT(@종료일자,6)
    						   AND 전월미환수잔액 = 0
    						   AND 당월환수금액 <> 0							 
    						 GROUP BY 사원코드) B ON B.사원코드 = A.사원코드     
	 WHERE A.당월환수액 <> 0
	   AND A.업적년월 >= B.기준_업적년월

    --2.세후지급공제 금액 임시 저장
    SELECT A.업적년월, A.수금사원 AS 사원코드, ISNULL(A.지급액,0)-ISNULL(A.공제액,0) AS 기타공제세후
      INTO #임시_기타공제세후_메가에프
      FROM PAY_수수료_예외처리2 A (NOLOCK)
     WHERE A.업적년월 <= LEFT(@종료일자,6)
       AND A.본부코드 = @사업단코드    --메가리치(0000000003)
       AND A.예외처리구분 = '지급'      
       AND A.과표여부 = 'N'
	   AND EXISTS(SELECT 'X' FROM #수수료_집계 WHERE 사원코드 = A.수금사원)

    --3.월별 세후지급공제 누계액 저장
    SELECT A.지급기준일, A.사원코드, SUM(ISNULL(B.기타공제세후,0)) AS 기타공제세후_누적
	  INTO #임시_누적값_메가에프
      FROM #임시_대상자_메가에프 A
	       LEFT OUTER JOIN #임시_기타공제세후_메가에프 B ON A.사원코드 = B.사원코드 
		                                      AND (B.업적년월 BETWEEN A.기준_업적년월 AND LEFT(A.지급기준일,6))
	 GROUP BY A.지급기준일, A.사원코드

	--4.누적값 설정
	UPDATE A 
	   SET A.기타공제세후_누적 = B.기타공제세후_누적
	  FROM #수수료_집계 A
	       INNER JOIN #임시_누적값_메가에프 B ON A.사원코드 = B.사원코드 AND A.지급기준일 = B.지급기준일 AND B.기타공제세후_누적 <> 0

    DROP TABLE #임시_대상자_메가에프;
    DROP TABLE #임시_기타공제세후_메가에프;
    DROP TABLE #임시_누적값_메가에프;
END
/*************************************************************************
             메가에프 -- 세후지급공제 누적값 계산 (끝)
**************************************************************************/


 IF @사원코드 <> ''   
    SELECT A.*,사원명+' ('+ (SELECT 직책 FROM 사원마스터V (NOLOCK) WHERE 사원코드 = A.사원코드)+')' AS 직책명 
      FROM #수수료_집계 A 
	 WHERE 재직구분 LIKE @재직구분+'%'  
	 ORDER BY 지급일자 DESC, 사원코드
 ELSE
    SELECT A.*,사원명+' ('+ (SELECT 직책 FROM 사원마스터V (NOLOCK) WHERE 사원코드 = A.사원코드)+')' AS 직책명 
	 FROM #수수료_집계 A 
	WHERE 재직구분 LIKE @재직구분+'%'
	ORDER BY 사원코드

END
