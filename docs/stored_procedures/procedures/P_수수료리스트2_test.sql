

 -- 신전산 MegaNet 반영 완료
-- P_수수료리스트2 '201911','201911','0000000003'

-- EXEC P_수수료리스트2 '201911','201912','0000000003','','','',NULL,NULL,'admin'
-- EXEC P_수수료리스트2 '201912',N'201912',N'0000000016',N'',N'',N'',NULL,NULL,N'M820001'
-- EXEC P_수수료리스트2 '202003',N'202003',N'0000000008',N'0000000834',N'0000000848',N'','','','',N''
-- EXEC P_수수료리스트2_Test '202104',N'202104',N'',N'',N'',N'',N'',N'M430904',N'재직',N'M430904',N'본인'
CREATE procedure [dbo].[P_수수료리스트2_test]
  @시작일자 varchar(6) = '',
  @종료일자 varchar(6) = '',
  @사업단코드 varchar(10) = '',
  @본부코드 varchar(10) = '',
  @지점코드 varchar(10) = '',
  @센터코드   varchar(10) = '',
  @팀코드	varchar(10) = '',
  @사원코드 varchar(10) = '',
  @재직구분 varchar(10) = '재직',    -- 재직여부 재직/퇴직
  @조회사원  varchar(10) = '',
  @조회화면구분 varchar(10) = '' -- 본인 :(수수료명세서(본인)) / '' :수수료명세서(본인) 외
as
begin

SET NOCOUNT ON;

	declare @조직권한 varchar(10) = ''
			,@n사업단코드 varchar(10) = '';
	
	SELECT	@조직권한 = 조직권한코드
			,@n사업단코드 = 사업단
	FROM	사원마스터v (NOLOCK) 
	WHERE	사원코드 = @조회사원

	--if	@조직권한 <> '00' and  -- 전체권한 제외
	--	not exists (	select *
	--				from	마감마스터 
	--				where	마감년월 = @종료일자
	--				and		수입수수료오픈일 <= convert(varchar(8),getdate(),112) 
	--				and		본부코드 = @n사업단코드
	--)begin
	--	RAISERROR('아직 수수료 작업중입니다. (조회일자를 변경해보세요) !',16, 1, '', '', '')
	--	RETURN
	--end

	if	@조직권한 not in ('00','01') and -- 전체, 사업단 제외
		not exists (select 'x' 
					from	마감마스터 
					where	마감년월 = @종료일자
					and		급여조직오픈일 <= convert(varchar(8),getdate(),112) 
					and		본부코드 = @n사업단코드
	)begin
		RAISERROR('아직 수수료 작업중입니다. (조회일자를 변경해보세요) !',16, 1, '', '', '')
		RETURN
	end

	if	@조직권한 = '99' and  -- 개인
		not exists (select 'x' 
					from	마감마스터 
					where	마감년월 = @종료일자
					and		급여개인오픈일 <= convert(varchar(8),getdate(),112) 
					and		본부코드 = @n사업단코드
	)begin
		RAISERROR('아직 수수료 작업중입니다. (조회일자를 변경해보세요) !',16, 1, '', '', '')
		RETURN
	end


if isnull(@사원코드,'') = '' set @사원코드   = '' 

IF ISNULL(@재직구분,'') = '전체'  SET @재직구분 = '';

SELECT @사원코드 = REPLACE(@사원코드,' ','')
SELECT @시작일자 = REPLACE(@시작일자,'-','')
SELECT @종료일자 = REPLACE(@종료일자,'-','')

-------------------------------------------------------------------//시작
 IF (ISNULL(@조회사원,'') <> '' ) BEGIN
    -- 혹시 , 화면에 조직에 문제가 생길때...팀
    SELECT @사원코드 = @사원코드
      FROM 사원마스터V (NOLOCK) 
     WHERE 사원코드 = @조회사원
      AND 권한명 IN ('개인','FC' )

	if isnull(@조회화면구분,'') <> '본인'
	begin
    -- 혹시 , 화면에 조직에 문제가 생길때...팀
    --SELECT @사업단코드 = 본부코드, @본부코드 = 지사코드, @지점코드 = 지점코드 , @팀코드= 팀코드
    SELECT @사업단코드 = 사업단, @본부코드 = 본부, @지점코드 = 지점, @센터코드 = 센터, @팀코드 = 팀
      FROM 사원마스터V (NOLOCK)
     WHERE 사원코드 = @조회사원
       AND 권한명 IN ('팀','팀스텝' )
    
    -- 혹시 , 화면에 조직에 문제가 생길때...지점
    --select @사업단코드 = 본부코드, @본부코드 = 지사코드, @지점코드 = 지점코드 
    SELECT @사업단코드 = 사업단, @본부코드 = 본부, @지점코드 = 지점
      FROM 사원마스터V (NOLOCK)
     WHERE 사원코드 = @조회사원
       AND 권한명 IN ('지점','지점스텝')

    -- 혹시, 화면에 조직 문제가 생길때.. 본부레벨,,,	 
    --SELECT @사업단코드 = 본부코드, @본부코드 = 지사코드 --, @지점코드 = 지점코드 
	SELECT @사업단코드 = 사업단, @본부코드 = 본부
      FROM 사원마스터V 
	 WHERE 사원코드 = @조회사원
	   AND 권한명 IN ('본부','본부스텝')
	end
END
-------------------------------------------------------------------//끝
  
CREATE TABLE #수수료_집계(
  IDX               INT IDENTITY,
  업적년월          VARCHAR(10),
  지급기준일        VARCHAR(10),
  지급일자	        VARCHAR(10),
  사원코드	        VARCHAR(10),
  사원명            VARCHAR(50),
  신계약건수        NUMERIC(18,0) DEFAULT 0,
  신계약보험료      NUMERIC(18,0) DEFAULT 0,
  유지계약건수      NUMERIC(18,0) DEFAULT 0,
  유지계약보험료    NUMERIC(18,0) DEFAULT 0,
  해약건수          NUMERIC(18,0) DEFAULT 0,
  지급수수료        NUMERIC(18,0) DEFAULT 0,
  세전지급액        NUMERIC(18,0) DEFAULT 0,  
  세금              NUMERIC(18,0) DEFAULT 0,
  실지급액          NUMERIC(18,0) DEFAULT 0,
  				    
  세후지급공제      NUMERIC(18,0) DEFAULT 0,
  당월환수액        NUMERIC(18,0) DEFAULT 0,
  당월미환수잔액    NUMERIC(18,0) DEFAULT 0,
  재직구분          VARCHAR(10),
  기타공제세후_누적 NUMERIC(18,0) DEFAULT 0  --메가리치 사용 (2018.03.06 백성흠 추가)
  ,사업단코드		varchar(10) 
)  

select @n사업단코드

IF @사업단코드 = '0000000010' OR @n사업단코드 = '0000000010'  --메가라이프 해당함.
BEGIN
	INSERT INTO #수수료_집계(업적년월, 지급기준일,지급일자,사원코드, 사원명,신계약건수,신계약보험료,유지계약건수, 유지계약보험료,
							 해약건수,지급수수료,세전지급액,세금,실지급액,재직구분,세후지급공제,당월환수액,당월미환수잔액
							 ,사업단코드)
	SELECT LEFT(업적년월,6) AS 업적년월, 
	       CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MONTH, 1, 업적년월+'01')),112) AS 지급기준일, --업적년월말일자
		   CONVERT(VARCHAR(8),DATEADD(MONTH, 1, 업적년월+'27'),112)  AS 지급일자,
		   A.사원코드, A.사원명, 
		   A.신계약건수, A.신계약보험료, A.유지계약건수, A.유지계약보험료
		   ,ISNULL(해약건수,0) 해약건수,지급수수료,세전지급액,소득세+주민세 AS 세금,실지급액
		   ,재직구분,

		   (기타지급세후 + 기타공제세후) AS 세후지급공제, 
		   A.당월환수금액 AS 당월환수액,
		   A.당월미환수잔액
		   ,a.본부코드 as 사업단코드
	  FROM 수수료집계_사원현재조직V_수정 A (NOLOCK)		--현사원의 본부와 집계데이터의 본부가 틀린경우 집계데이터를 기준으로 봄
	 WHERE LEFT(업적년월,6) BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
	   AND 본부코드 = @사업단코드    --본부(사업단) 기본 조회해야 함.
	   AND isnull(지사코드,'') LIKE @본부코드+'%'
	   AND isnull(지점코드,'') LIKE @지점코드+'%'
	   AND isnull(센터코드,'')   LIKE @센터코드+'%'
	   AND ISNULL(팀코드,'') LIKE @팀코드 +'%'
	   AND isnull(사원코드,'') LIKE @사원코드+'%'
END
ELSE IF @사업단코드 = '0000000003' OR @n사업단코드 = '0000000003'  --메가리치 테이블 분리
BEGIN
	INSERT INTO #수수료_집계(업적년월, 지급기준일,지급일자,사원코드, 사원명,신계약건수,신계약보험료,유지계약건수, 유지계약보험료,
							 해약건수,지급수수료,세전지급액,세금,실지급액,재직구분,세후지급공제,당월환수액,당월미환수잔액
							 ,사업단코드)
	SELECT LEFT(업적년월,6) AS 업적년월, 
	       CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MONTH, 1, 업적년월+'01')),112) AS 지급기준일, --업적년월말일자 
		   CONVERT(VARCHAR(8),DATEADD(MONTH, 1, 업적년월+'27'),112)  AS 지급일자,
		   A.사원코드, A.사원명, 
		   A.신계약건수, A.신계약보험료, A.유지계약건수, A.유지계약보험료,ISNULL(해약건수,0) 해약건수,지급수수료,세전지급액,소득세+주민세 AS 세금,실지급액,재직구분,

		   (기타지급세후 + 기타공제세후) AS 세후지급공제, 
		   A.당월환수금액 AS 당월환수액,
		   A.당월미환수잔액
		   ,a.본부코드 as 사업단코드
	  FROM 수수료집계_사원_메가리치현재조직v A (NOLOCK)
	 WHERE LEFT(업적년월,6) BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
	   AND 본부코드 like @사업단코드 +'%'    --본부(사업단) 기본 조회해야 함.
       AND ISNULL(지사코드,'') LIKE @본부코드+'%'
	   AND ISNULL(지점코드,'') LIKE @지점코드+'%'
	   AND ISNULL(센터코드,'') LIKE @센터코드+'%'
	   AND ISNULL(팀코드,'')   LIKE @팀코드 +'%'
	   AND isnull(사원코드,'') LIKE @사원코드+'%'
END
ELSE
BEGIN
	INSERT INTO #수수료_집계(업적년월, 지급기준일,지급일자,사원코드, 사원명,신계약건수,신계약보험료,유지계약건수, 유지계약보험료,
							 해약건수,지급수수료,세전지급액,세금,실지급액,재직구분,세후지급공제,당월환수액,당월미환수잔액
							 ,사업단코드)
	SELECT LEFT(업적년월,6) AS 업적년월, 
	       CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MONTH, 1, 업적년월+'01')),112) AS 지급기준일, --업적년월말일자 
		   CONVERT(VARCHAR(8),DATEADD(MONTH, 1, 업적년월+'27'),112)  AS 지급일자,
		   A.사원코드, A.사원명, 
		   A.신계약건수, A.신계약보험료, A.유지계약건수, A.유지계약보험료,ISNULL(해약건수,0) 해약건수,지급수수료,세전지급액,소득세+주민세 AS 세금,실지급액,재직구분,

		   (CASE WHEN 본부코드 = '0000000767'  --0000000767	메가솔로몬
		         THEN 기타지급세후
				 ELSE (기타지급세후 + 기타공제세후)
				 END) AS 세후지급공제, 
		   A.당월환수금액 AS 당월환수액,
		   A.당월미환수잔액
		   ,a.본부코드 as 사업단코드
	  FROM 수수료집계_사원현재조직V A (NOLOCK)
	 WHERE LEFT(업적년월,6) BETWEEN LEFT(@시작일자,6) AND LEFT(@종료일자,6)
	   AND 본부코드 like @사업단코드 +'%'    --본부(사업단) 기본 조회해야 함.
       AND ISNULL(지사코드,'') LIKE @본부코드+'%'
	   AND ISNULL(지점코드,'') LIKE @지점코드+'%'
	   AND ISNULL(센터코드,'') LIKE @센터코드+'%'
	   AND ISNULL(팀코드,'')   LIKE @팀코드 +'%'
	   AND isnull(사원코드,'') LIKE @사원코드+'%'
END

select * from #수수료_집계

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
          AND   A.수수료명 = '초회수수료'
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
			    AND A.수수료명 = '초회수수료'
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
