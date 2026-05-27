-- =============================================
-- Author:		IC,Kim
-- Create date: 2021.10.22
-- Description:	연체율 조회

-- drop proc P_리스크_연체율_조회
-- EXEC P_리스크_연체율_조회 '202109', '0000000000', '',  '' 
-- EXEC P_리스크_연체율_조회 '202109', '0000000000', 'M430522',''

-- P_계약_유지율_02_상세내역
-- 인덱스 재생성
-- ALTER INDEX ALL ON dbo.계약_유지율_02_보험사항목별  REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90) 
-- 통계처리..
-- UPDATE STATISTICS dbo.계약_유지율_02_보험사항목별 
 
-- =============================================
CREATE PROCEDURE [dbo].[P_리스크_연체율_조회](
     @산출년월		VARCHAR(6)	= ''
	,@점포코드		VARCHAR(10)	= ''
	,@사원코드		VARCHAR(10)	= ''
	,@보험사코드	VARCHAR(10)	= ''   -- 생보/손보/각보험사 
)

AS
BEGIN
	SET NOCOUNT ON;
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SET	@점포코드	= (CASE WHEN ISNULL(@점포코드, '') = '' THEN '0000000000' ELSE @점포코드 END)
	SET	@사원코드	= ISNULL(@사원코드, '') 
	--SET @재직구분	= ISNULL(@재직구분, '')
	 
    --SET	@산출년월	= CONVERT(VARCHAR(6), DATEADD(MONTH, -1, @산출년월 + '01'), 112)
	 	
	if @보험사코드 ='' set @보험사코드 ='ISR000'  -- 전체
	set @사원코드 = isnull(@사원코드,'')
	if @사원코드 <> '' 
	   select @점포코드 = 직상점포코드 from 사원마스터v where 사원코드 = @사원코드 
		 
--   select * from 계약_유지율_03_보험사별  where 산출년월 = '202001'
--     select * from 리스크_연체율_월별 a    where 기준년월 ='202109'

    
	-- drop table #연체율
	CREATE TABLE #연체율(
		 사업단	    	VARCHAR(10)
		,본부    		VARCHAR(10)
		,지점   		VARCHAR(10)
		,센터           varchar(10)
		,팀             varchar(10)
		,사업단명		VARCHAR(80)
		,본부명			VARCHAR(80)
		,지점명			VARCHAR(80)
		,센터명         varchar(80)
		,팀명           varchar(80)

		,사원코드		VARCHAR(10)
		,사원명			VARCHAR(50) 
		,직책명			VARCHAR(50) 
		,입사일자       varchar(8)
		,퇴사일자       varchar(8)
		,직상점포코드   varchar(10)

		,모집고00		    NUMERIC(18, 0)	DEFAULT 0 
		,연체유지고00		NUMERIC(18, 0)	DEFAULT 0 
		,연체율00           numeric(5,1)    default 0
		,모집고01		    NUMERIC(18, 0)	DEFAULT 0 
		,연체유지고01		NUMERIC(18, 0)	DEFAULT 0 
		,연체율01           numeric(5,1)    default 0
		,모집고02		    NUMERIC(18, 0)	DEFAULT 0 
		,연체유지고02		NUMERIC(18, 0)	DEFAULT 0 
		,연체율02           numeric(5,1)    default 0
		,모집고03		    NUMERIC(18, 0)	DEFAULT 0 
		,연체유지고03		NUMERIC(18, 0)	DEFAULT 0 
		,연체율03           numeric(5,1)    default 0
		,모집고04		    NUMERIC(18, 0)	DEFAULT 0 
		,연체유지고04		NUMERIC(18, 0)	DEFAULT 0 
		,연체율04           numeric(5,1)    default 0
		,모집고05		    NUMERIC(18, 0)	DEFAULT 0 
		,연체유지고05		NUMERIC(18, 0)	DEFAULT 0 
		,연체율05           numeric(5,1)    default 0		 

		,순서3			NUMERIC(18, 0)	DEFAULT 0
		,순서4			NUMERIC(18, 0)	DEFAULT 0
	)

	-- drop table #연체율_결과
		CREATE TABLE #연체율_결과(
		 사업단	    	VARCHAR(10)
		,본부    		VARCHAR(10)
		,지점   		VARCHAR(10)
		,센터           varchar(10)
		,팀             varchar(10)
		,사업단명		VARCHAR(80)
		,본부명			VARCHAR(80)
		,지점명			VARCHAR(80)
		,센터명         varchar(80)
		,팀명           varchar(80)

		,사원코드		VARCHAR(10)
		,사원명			VARCHAR(50) 
		,직책명			VARCHAR(50) 
		,입사일자       varchar(8)
		,퇴사일자       varchar(8)
		,직상점포코드   varchar(10)

		,모집고00		    NUMERIC(18, 0)	DEFAULT 0 
		,연체유지고00		NUMERIC(18, 0)	DEFAULT 0 
		,연체율00           numeric(5,1)    default 0
		,모집고01		    NUMERIC(18, 0)	DEFAULT 0 
		,연체유지고01		NUMERIC(18, 0)	DEFAULT 0 
		,연체율01           numeric(5,1)    default 0
		,모집고02		    NUMERIC(18, 0)	DEFAULT 0 
		,연체유지고02		NUMERIC(18, 0)	DEFAULT 0 
		,연체율02           numeric(5,1)    default 0
		,모집고03		    NUMERIC(18, 0)	DEFAULT 0 
		,연체유지고03		NUMERIC(18, 0)	DEFAULT 0 
		,연체율03           numeric(5,1)    default 0
		,모집고04		    NUMERIC(18, 0)	DEFAULT 0 
		,연체유지고04		NUMERIC(18, 0)	DEFAULT 0 
		,연체율04           numeric(5,1)    default 0
		,모집고05		    NUMERIC(18, 0)	DEFAULT 0 
		,연체유지고05		NUMERIC(18, 0)	DEFAULT 0 
		,연체율05           numeric(5,1)    default 0		 

		,순서3			NUMERIC(18, 0)	DEFAULT 0
		,순서4			NUMERIC(18, 0)	DEFAULT 0
	)

	-- 점포 부분 집계
	SELECT	점포코드, 순서3
	INTO	#점포
	FROM	F_ORG_TopDown(@점포코드)
	--ORDER BY 순서3
	
	CREATE NONCLUSTERED INDEX idx_#점포_001 on #점포(점포코드);

	-- 사원 기초 데이터 집계
	INSERT INTO #연체율(사업단, 본부, 지점,센터,팀, 사업단명, 본부명, 지점명,센터명,팀명, 사원코드, 사원명,  직책명, 입사일자, 퇴사일자, 직상점포코드, 순서3, 순서4)
	SELECT	 A.사업단
			,A.본부
			,A.지점
			,A.센터
			,A.팀
			,A.사업단명
			,A.본부명
			,A.지점명 
			,A.센터명 
			,A.팀명
			,A.사원코드
			,A.사원명 
			,A.직급명_new AS 직책명
			,A.입사일자
			,A.퇴직일자 as 퇴사일자
			,A.직상점포코드 
			,ORG.순서3
			,10 AS 순서4 
	FROM	사원마스터v AS A(nolock)
	  INNER JOIN	#점포 AS ORG ON	A.직상점포코드 = ORG.점포코드
	where  (isnull(A.퇴직일자,'') = '' or A.퇴직일자 >= convert(varchar(6), dateadd(month,1,@산출년월+'01'),112)+'01' )
	 and 사원코드 not in ('130003','99990','99999','admin','AMEGA','COCEO')
	 

  -- select top 100 * from 계약_유지율_03_보험사별  where 산출년월 = '202001'
     
   -- 2.사원별 유지율 기본자료 생성...
   --update a 
   --  set 
    
	-- 사원,회차별 집계
	-- drop table #tmp_월별_연체율
	select 기준년월, 사원코드 ,  sum(모집고) 모집고,  sum(연체유지고) 유지고  
	into #tmp_월별_연체율
	from 리스크_연체율_월별 b(nolock)
    where b.기준년월 between CONVERT(VARCHAR(6), DATEADD(MONTH, -5, @산출년월 + '01'), 112) and @산출년월  
	         and ( case  @보험사코드
			           when ''       then  @보험사코드
					   when 'ISR000' then  @보험사코드
					   when 'ISR100' then left(b.보험사코드,4)
					   when 'ISR200' then left(b.보험사코드,4)					 
			       else  ''
				   end ) =  @보험사코드 
    group by  기준년월, 사원코드 

	-- select distinct 사원코드  from #tmp_월별_연체율
	
	CREATE NONCLUSTERED INDEX idx_#tmp_월별_연체율
	ON [dbo].[#tmp_월별_연체율] ([기준년월])
	INCLUDE ([사원코드],[모집고],[유지고])
 


	-- 당월
	update a 
	   set 모집고00 = b.모집고, 연체유지고00 = b.유지고  
	  from #연체율 a
	  inner join #tmp_월별_연체율 b on a.사원코드 = b.사원코드  
	 where b.기준년월 = @산출년월
    -- M-1
	 update a 
	   set 모집고01 = b.모집고, 연체유지고01 = b.유지고  
	  from #연체율 a
	  inner join #tmp_월별_연체율 b on a.사원코드 = b.사원코드  
	 where b.기준년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, -1, @산출년월 + '01'), 112)
    -- M-2
	 update a 
	   set 모집고02 = b.모집고, 연체유지고02 = b.유지고  
	  from #연체율 a
	  inner join #tmp_월별_연체율 b on a.사원코드 = b.사원코드  
	 where b.기준년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, -2, @산출년월 + '01'), 112)

	  -- M-3
	 update a 
	   set 모집고03 = b.모집고, 연체유지고03 = b.유지고  
	  from #연체율 a
	  inner join #tmp_월별_연체율 b on a.사원코드 = b.사원코드  
	 where b.기준년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, -3, @산출년월 + '01'), 112)

	  -- M-4
	 update a 
	   set 모집고04 = b.모집고, 연체유지고04 = b.유지고  
	  from #연체율 a
	  inner join #tmp_월별_연체율 b on a.사원코드 = b.사원코드  
	 where b.기준년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, -4, @산출년월 + '01'), 112)

	  -- M-5
	 update a 
	   set 모집고05 = b.모집고, 연체유지고05 = b.유지고  
	  from #연체율 a
	  inner join #tmp_월별_연체율 b on a.사원코드 = b.사원코드  
	 where b.기준년월 = CONVERT(VARCHAR(6), DATEADD(MONTH, -5, @산출년월 + '01'), 112)
	   
	 
   --  truncate table #유지율_결과
	-- 3. 회사전체 집계 (점포코드 검색 값만 무시한 전체 집계임..)

	insert into #연체율_결과
	SELECT	'' AS 사업단, '' AS 본부, '' AS 지점, '' 센터, '' 팀, '회사전체' AS 사업단명, '' as 본부명, '' AS 지점명,'' 센터명, '' 팀명, '' AS 사원코드, '' AS 사원명
	  ,  '전체합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
	  ,sum(모집고00), sum(연체유지고00)
	  ,연체율00 =	(CASE WHEN sum(모집고00) = 0 OR sum(연체유지고00) = 0 THEN 0 ELSE ROUND(((sum(연체유지고00) / 1000) / (sum(모집고00) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고01), sum(연체유지고01)
	  ,연체율01 =	(CASE WHEN sum(모집고01) = 0 OR sum(연체유지고01) = 0 THEN 0 ELSE ROUND(((sum(연체유지고01) / 1000) / (sum(모집고01) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고02), sum(연체유지고02)
	  ,연체율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(연체유지고02) = 0 THEN 0 ELSE ROUND(((sum(연체유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고03), sum(연체유지고03)
	  ,연체율03 =	(CASE WHEN sum(모집고03) = 0 OR sum(연체유지고03) = 0 THEN 0 ELSE ROUND(((sum(연체유지고03) / 1000) / (sum(모집고03) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고04), sum(연체유지고04)
	  ,연체율04 =	(CASE WHEN sum(모집고04) = 0 OR sum(연체유지고04) = 0 THEN 0 ELSE ROUND(((sum(연체유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고05), sum(연체유지고05)
	  ,연체율05 =	(CASE WHEN sum(모집고05) = 0 OR sum(연체유지고05) = 0 THEN 0 ELSE ROUND(((sum(연체유지고05) / 1000) / (sum(모집고05) / 1000)) * 100, 1, 1) END) 
	  ,1 AS 순서3, 0 AS 순서4 
	FROM	#연체율 
	  
	
	
	-- 4. 사업단별 집계  ------------------------------------------------------------------
	insert into #연체율_결과
	SELECT	a.사업단, '' AS 본부, '' AS 지점, '' 센터, '' 팀, a.사업단명, '' as 본부명, '' AS 지점명,'' 센터명, '' 팀명, '' AS 사원코드, '' AS 사원명
	  ,  '사업단합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
	  ,sum(모집고00), sum(연체유지고00)
	  ,연체율00 =	(CASE WHEN sum(모집고00) = 0 OR sum(연체유지고00) = 0 THEN 0 ELSE ROUND(((sum(연체유지고00) / 1000) / (sum(모집고00) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고01), sum(연체유지고01)
	  ,연체율01 =	(CASE WHEN sum(모집고01) = 0 OR sum(연체유지고01) = 0 THEN 0 ELSE ROUND(((sum(연체유지고01) / 1000) / (sum(모집고01) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고02), sum(연체유지고02)
	  ,연체율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(연체유지고02) = 0 THEN 0 ELSE ROUND(((sum(연체유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고03), sum(연체유지고03)
	  ,연체율03 =	(CASE WHEN sum(모집고03) = 0 OR sum(연체유지고03) = 0 THEN 0 ELSE ROUND(((sum(연체유지고03) / 1000) / (sum(모집고03) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고04), sum(연체유지고04)
	  ,연체율04 =	(CASE WHEN sum(모집고04) = 0 OR sum(연체유지고04) = 0 THEN 0 ELSE ROUND(((sum(연체유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고05), sum(연체유지고05)
	  ,연체율05 =	(CASE WHEN sum(모집고05) = 0 OR sum(연체유지고05) = 0 THEN 0 ELSE ROUND(((sum(연체유지고05) / 1000) / (sum(모집고05) / 1000)) * 100, 1, 1) END)
	  
	 ,CONVERT(NUMERIC(18, 0),0) AS 순서3, 1 AS 순서4
	FROM	#연체율 a 
	  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
	group by a.사업단, a.사업단명
	 
	update A
	  set 순서3 = B.순서3
	from  #연체율_결과 A
	INNER JOIN
			#점포 AS B
	ON		A.사업단 = B.점포코드 and 순서4=1

	 

	 
	-- 5. 본부별 집계  ------------------------------------------------------------------
	insert into #연체율_결과
	SELECT	a.사업단, a.본부, '' AS 지점, '' 센터, '' 팀, a.사업단명, a.본부명, '' AS 지점명,'' 센터명, '' 팀명, '' AS 사원코드, '' AS 사원명
	  ,  '본부합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
	  ,sum(모집고00), sum(연체유지고00)
	  ,연체율00 =	(CASE WHEN sum(모집고00) = 0 OR sum(연체유지고00) = 0 THEN 0 ELSE ROUND(((sum(연체유지고00) / 1000) / (sum(모집고00) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고01), sum(연체유지고01)
	  ,연체율01 =	(CASE WHEN sum(모집고01) = 0 OR sum(연체유지고01) = 0 THEN 0 ELSE ROUND(((sum(연체유지고01) / 1000) / (sum(모집고01) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고02), sum(연체유지고02)
	  ,연체율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(연체유지고02) = 0 THEN 0 ELSE ROUND(((sum(연체유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고03), sum(연체유지고03)
	  ,연체율03 =	(CASE WHEN sum(모집고03) = 0 OR sum(연체유지고03) = 0 THEN 0 ELSE ROUND(((sum(연체유지고03) / 1000) / (sum(모집고03) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고04), sum(연체유지고04)
	  ,연체율04 =	(CASE WHEN sum(모집고04) = 0 OR sum(연체유지고04) = 0 THEN 0 ELSE ROUND(((sum(연체유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고05), sum(연체유지고05)
	  ,연체율05 =	(CASE WHEN sum(모집고05) = 0 OR sum(연체유지고05) = 0 THEN 0 ELSE ROUND(((sum(연체유지고05) / 1000) / (sum(모집고05) / 1000)) * 100, 1, 1) END)
	  
	  ,CONVERT(NUMERIC(18, 0),0) AS 순서3, 2 AS 순서4
	--INTO	#본부  -- drop table #본부
	FROM	#연체율 a
	  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
	where isnull(a.본부,'') <> ''
	group by a.사업단,a.사업단명,a.본부,a.본부명 

	update A
	  set 순서3 = B.순서3
	from  #연체율_결과 A
	INNER JOIN	#점포 AS B ON A.본부 = B.점포코드 and A.순서4=2

	 
	  

	-- 6. 지점별 집계  ------------------------------------------------------------------
	insert into #연체율_결과
	SELECT	a.사업단, a.본부, a.지점, '' 센터, '' 팀, a.사업단명, a.본부명, a.지점명,'' 센터명, '' 팀명, '' AS 사원코드, '' AS 사원명
	  ,  '지점합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
	  ,sum(모집고00), sum(연체유지고00)
	  ,연체율00 =	(CASE WHEN sum(모집고00) = 0 OR sum(연체유지고00) = 0 THEN 0 ELSE ROUND(((sum(연체유지고00) / 1000) / (sum(모집고00) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고01), sum(연체유지고01)
	  ,연체율01 =	(CASE WHEN sum(모집고01) = 0 OR sum(연체유지고01) = 0 THEN 0 ELSE ROUND(((sum(연체유지고01) / 1000) / (sum(모집고01) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고02), sum(연체유지고02)
	  ,연체율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(연체유지고02) = 0 THEN 0 ELSE ROUND(((sum(연체유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고03), sum(연체유지고03)
	  ,연체율03 =	(CASE WHEN sum(모집고03) = 0 OR sum(연체유지고03) = 0 THEN 0 ELSE ROUND(((sum(연체유지고03) / 1000) / (sum(모집고03) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고04), sum(연체유지고04)
	  ,연체율04 =	(CASE WHEN sum(모집고04) = 0 OR sum(연체유지고04) = 0 THEN 0 ELSE ROUND(((sum(연체유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고05), sum(연체유지고05)
	  ,연체율05 =	(CASE WHEN sum(모집고05) = 0 OR sum(연체유지고05) = 0 THEN 0 ELSE ROUND(((sum(연체유지고05) / 1000) / (sum(모집고05) / 1000)) * 100, 1, 1) END)
	  
	 ,CONVERT(NUMERIC(18, 0),0) AS 순서3, 3 AS 순서4 
	FROM	#연체율 a
	  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
	where isnull(a.지점,'') <> ''
	group by a.사업단,a.사업단명,a.본부,a.본부명 ,a.지점,a.지점명

	update A
	  set 순서3 = B.순서3
	from  #연체율_결과 A
	INNER JOIN	#점포 AS B ON A.지점 = B.점포코드 and A.순서4=3


	-- 7.센터별...---------------------------------------------------------------------
	insert into #연체율_결과
	SELECT	a.사업단, a.본부, a.지점, a.센터, '' 팀, a.사업단명, a.본부명, a.지점명, a.센터명, '' 팀명, '' AS 사원코드, '' AS 사원명
	  ,  '센터합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
	  ,sum(모집고00), sum(연체유지고00)
	  ,연체율00 =	(CASE WHEN sum(모집고00) = 0 OR sum(연체유지고00) = 0 THEN 0 ELSE ROUND(((sum(연체유지고00) / 1000) / (sum(모집고00) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고01), sum(연체유지고01)
	  ,연체율01 =	(CASE WHEN sum(모집고01) = 0 OR sum(연체유지고01) = 0 THEN 0 ELSE ROUND(((sum(연체유지고01) / 1000) / (sum(모집고01) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고02), sum(연체유지고02)
	  ,연체율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(연체유지고02) = 0 THEN 0 ELSE ROUND(((sum(연체유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고03), sum(연체유지고03)
	  ,연체율03 =	(CASE WHEN sum(모집고03) = 0 OR sum(연체유지고03) = 0 THEN 0 ELSE ROUND(((sum(연체유지고03) / 1000) / (sum(모집고03) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고04), sum(연체유지고04)
	  ,연체율04 =	(CASE WHEN sum(모집고04) = 0 OR sum(연체유지고04) = 0 THEN 0 ELSE ROUND(((sum(연체유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고05), sum(연체유지고05)
	  ,연체율05 =	(CASE WHEN sum(모집고05) = 0 OR sum(연체유지고05) = 0 THEN 0 ELSE ROUND(((sum(연체유지고05) / 1000) / (sum(모집고05) / 1000)) * 100, 1, 1) END)
	  
	  ,CONVERT(NUMERIC(18, 0),0) AS 순서3, 4 AS 순서4 
	FROM	#연체율 a
	  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
	where isnull(a.센터,'') <> ''
	group by a.사업단,a.사업단명,a.본부,a.본부명 ,a.지점,a.지점명, a.센터, a.센터명

	update A
	  set 순서3 = B.순서3
	from  #연체율_결과 A
	INNER JOIN	#점포 AS B ON A.센터 = B.점포코드 and A.순서4 = 4


	-- 8. 팀별.집계..-------------------------------------------------------------
	insert into #연체율_결과
	SELECT	a.사업단, a.본부, a.지점, a.센터, a.팀, a.사업단명, a.본부명, a.지점명, a.센터명, a.팀명, '' AS 사원코드, '' AS 사원명
	  ,  '센터합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
	  ,sum(모집고00), sum(연체유지고00)
	  ,연체율00 =	(CASE WHEN sum(모집고00) = 0 OR sum(연체유지고00) = 0 THEN 0 ELSE ROUND(((sum(연체유지고00) / 1000) / (sum(모집고00) / 1000)) * 100, 1, 1) END)	
	  ,sum(모집고01), sum(연체유지고01)
	  ,연체율01 =	(CASE WHEN sum(모집고01) = 0 OR sum(연체유지고01) = 0 THEN 0 ELSE ROUND(((sum(연체유지고01) / 1000) / (sum(모집고01) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고02), sum(연체유지고02)
	  ,연체율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(연체유지고02) = 0 THEN 0 ELSE ROUND(((sum(연체유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고03), sum(연체유지고03)
	  ,연체율03 =	(CASE WHEN sum(모집고03) = 0 OR sum(연체유지고03) = 0 THEN 0 ELSE ROUND(((sum(연체유지고03) / 1000) / (sum(모집고03) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고04), sum(연체유지고04)
	  ,연체율04 =	(CASE WHEN sum(모집고04) = 0 OR sum(연체유지고04) = 0 THEN 0 ELSE ROUND(((sum(연체유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)
	  ,sum(모집고05), sum(연체유지고05)
	  ,연체율05 =	(CASE WHEN sum(모집고05) = 0 OR sum(연체유지고05) = 0 THEN 0 ELSE ROUND(((sum(연체유지고05) / 1000) / (sum(모집고05) / 1000)) * 100, 1, 1) END)
	  ,CONVERT(NUMERIC(18, 0),0) AS 순서3, 5 AS 순서4 
	FROM	#연체율 a
	  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
	where isnull(a.팀,'') <> ''
	group by a.사업단,a.사업단명,a.본부,a.본부명 ,a.지점,a.지점명, a.센터, a.센터명, a.팀, a.팀명 

	update A
	  set 순서3 = B.순서3
	from  #연체율_결과 A
	INNER JOIN	#점포 AS B ON A.팀 = B.점포코드 and A.순서4=5
	 

	-- select * from #연체율

  -- 설계사 인별 ---------------------------------------------------
	insert into #연체율_결과
	SELECT	a.사업단, a.본부, a.지점, a.센터, a.팀, a.사업단명, a.본부명, a.지점명, a.센터명, a.팀명, a.사원코드, a.사원명
	  , a.직책명 ,a.입사일자, a.퇴사일자, a.직상점포코드
	  , 모집고00, 연체유지고00
	  ,연체율00 =	(CASE WHEN 모집고00 = 0 OR 연체유지고00 = 0 THEN 0 ELSE ROUND(((연체유지고00 / 1000) / (모집고00 / 1000)) * 100, 1, 1) END)	
	  ,모집고01, 연체유지고01
	  ,연체율01 =	(CASE WHEN (모집고01) = 0 OR (연체유지고01) = 0 THEN 0 ELSE ROUND((((연체유지고01) / 1000) / ((모집고01) / 1000)) * 100, 1, 1) END)
	  ,(모집고02), (연체유지고02)
	  ,연체율02 =	(CASE WHEN (모집고02) = 0 OR (연체유지고02) = 0 THEN 0 ELSE ROUND((((연체유지고02) / 1000) / ((모집고02) / 1000)) * 100, 1, 1) END)
	  ,(모집고03), (연체유지고03)
	  ,연체율03 =	(CASE WHEN (모집고03) = 0 OR (연체유지고03) = 0 THEN 0 ELSE ROUND((((연체유지고03) / 1000) / ((모집고03) / 1000)) * 100, 1, 1) END)
	  ,(모집고04), (연체유지고04)
	  ,연체율04 =	(CASE WHEN (모집고04) = 0 OR (연체유지고04) = 0 THEN 0 ELSE ROUND((((연체유지고04) / 1000) / ((모집고04) / 1000)) * 100, 1, 1) END)
	  ,(모집고05), (연체유지고05)
	  ,연체율05 =	(CASE WHEN (모집고05) = 0 OR (연체유지고05) = 0 THEN 0 ELSE ROUND((((연체유지고05) / 1000) / ((모집고05) / 1000)) * 100, 1, 1) END)
	  , a.순서3, 1000 AS 순서4 
   from #연체율 a
     inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
				  where a.사원코드 like  @사원코드 +'%'

 

	-- 결과출력  
	SELECT	@산출년월 as 산출년월, @보험사코드 as 보험사코드,*, '0' sup_사업단, '0' sup_본부, '0' sup_지점,'0' sup_센터, '0' sup_팀
	FROM	#연체율_결과  
	WHERE	순서3 <> 0
	ORDER BY 순서3, 순서4
 
	--DROP TABLE #사원마스터;
	--DROP TABLE #회사;
	--DROP TABLE #본부;
	--DROP TABLE #지점;
	--DROP TABLE #사업단;
	--DROP TABLE #유지율;
	--drop table #유지율_전체;

	--SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
