-- =============================================
-- Author:		IC,Kim
-- Create date: 2020.02.03
-- Description:	유지율(확정) 조회

-- drop proc P_계약_유지율_01_조회
-- EXEC P_계약_유지율_01_조회 '202001', '0000000001', '',  '' 
-- EXEC P_계약_유지율_01_조회 '202001', '0000000000', 'M240259',''

-- 인덱스 재생성
--ALTER INDEX ALL ON dbo.계약_유지율_03_보험사별  REBUILD WITH (PAD_INDEX = ON, FILLFACTOR = 90) 
-- 통계처리..
--UPDATE STATISTICS dbo.계약_유지율_03_보험사별 
 
-- =============================================
CREATE PROCEDURE [dbo].[P_계약_유지율_01_조회](
     @산출년월		VARCHAR(6)	= ''
	,@점포코드		VARCHAR(10)	= ''
	,@사원코드		VARCHAR(10)	= ''
	,@보험사코드	VARCHAR(10)	= ''   -- 생보/손보/각보험사
	--,@재직구분		VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SET	@점포코드	= (CASE WHEN ISNULL(@점포코드, '') = '' THEN '0000000000' ELSE @점포코드 END)
	SET	@사원코드	= ISNULL(@사원코드, '') 
	--SET @재직구분	= ISNULL(@재직구분, '')
	 
	-- SET	@산출년월	= CONVERT(VARCHAR(6), DATEADD(MONTH, -1, @산출년월 + '01'), 112)
	 	
	if @보험사코드 ='' set @보험사코드 ='ISR000'  -- 전체
	set @사원코드 = isnull(@사원코드,'')
	if @사원코드 <> '' 
	   select @점포코드 = 직상점포코드 from 사원마스터v where 사원코드 = @사원코드 
		 
--   select * from 계약_유지율_03_보험사별  where 산출년월 = '202001'

    
	-- drop table #유지율
	CREATE TABLE #유지율(
		 사업단	    	VARCHAR(10)
		,본부    		VARCHAR(10)
		,지점   		VARCHAR(10)
		,사업단명		VARCHAR(50)
		,본부명			VARCHAR(50)
		,지점명			VARCHAR(50)

		,사원코드		VARCHAR(10)
		,사원명			VARCHAR(50)
		--,재직구분명		VARCHAR(100)
		,직책명			VARCHAR(50) 
		,입사일자       varchar(8)
		,퇴사일자       varchar(8)
		,직상점포코드   varchar(10)

		,모집고02		NUMERIC(18, 0)	DEFAULT 0
		,유지고02		NUMERIC(18, 0)	DEFAULT 0
		,유지율02		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고04		NUMERIC(18, 0)	DEFAULT 0
		,유지고04		NUMERIC(18, 0)	DEFAULT 0
		,유지율04		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고07		NUMERIC(18, 0)	DEFAULT 0
		,유지고07		NUMERIC(18, 0)	DEFAULT 0
		,유지율07		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고13		NUMERIC(18, 0)	DEFAULT 0
		,유지고13		NUMERIC(18, 0)	DEFAULT 0
		,유지율13		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고14		NUMERIC(18, 0)	DEFAULT 0
		,유지고14		NUMERIC(18, 0)	DEFAULT 0
		,유지율14		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고18		NUMERIC(18, 0)	DEFAULT 0
		,유지고18		NUMERIC(18, 0)	DEFAULT 0
		,유지율18		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고19		NUMERIC(18, 0)	DEFAULT 0
		,유지고19		NUMERIC(18, 0)	DEFAULT 0
		,유지율19		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고24		NUMERIC(18, 0)	DEFAULT 0
		,유지고24		NUMERIC(18, 0)	DEFAULT 0
		,유지율24		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고25		NUMERIC(18, 0)	DEFAULT 0
		,유지고25		NUMERIC(18, 0)	DEFAULT 0
		,유지율25		NUMERIC(18, 1)	DEFAULT 0.0

	    ,낙폭_13_14	    NUMERIC(18, 1)	DEFAULT 0.0
	    ,낙폭_18_19	    NUMERIC(18, 1)	DEFAULT 0.0
	    ,낙폭_24_25     NUMERIC(18, 1)	DEFAULT 0.0

		,모집고2_6		NUMERIC(18, 0)	DEFAULT 0
		,유지고2_6		NUMERIC(18, 0)	DEFAULT 0
		,유지율2_6		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고2_13		NUMERIC(18, 0)	DEFAULT 0
		,유지고2_13		NUMERIC(18, 0)	DEFAULT 0
		,유지율2_13		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고2_19		NUMERIC(18, 0)	DEFAULT 0
		,유지고2_19		NUMERIC(18, 0)	DEFAULT 0
		,유지율2_19		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고2_25		NUMERIC(18, 0)	DEFAULT 0
		,유지고2_25		NUMERIC(18, 0)	DEFAULT 0
		,유지율2_25		NUMERIC(18, 1)	DEFAULT 0.0
		,순서3			NUMERIC(18, 0)	DEFAULT 0
		,순서4			NUMERIC(18, 0)	DEFAULT 0
	)

	
	-- drop table #유지율_전체
	CREATE TABLE #유지율_전체(
		 사업단	    	VARCHAR(10)
		,본부    		VARCHAR(10)
		,지점   		VARCHAR(10)
		,사업단명		VARCHAR(50)
		,본부명			VARCHAR(50)
		,지점명			VARCHAR(50)

		,사원코드		VARCHAR(10)
		,사원명			VARCHAR(50)
		--,재직구분명		VARCHAR(100)
		,직책명			VARCHAR(50) 
		,입사일자       varchar(8)
		,퇴사일자       varchar(8)
		,직상점포코드   varchar(10)

		,모집고02		NUMERIC(18, 0)	DEFAULT 0
		,유지고02		NUMERIC(18, 0)	DEFAULT 0
		,유지율02		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고04		NUMERIC(18, 0)	DEFAULT 0
		,유지고04		NUMERIC(18, 0)	DEFAULT 0
		,유지율04		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고07		NUMERIC(18, 0)	DEFAULT 0
		,유지고07		NUMERIC(18, 0)	DEFAULT 0
		,유지율07		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고13		NUMERIC(18, 0)	DEFAULT 0
		,유지고13		NUMERIC(18, 0)	DEFAULT 0
		,유지율13		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고14		NUMERIC(18, 0)	DEFAULT 0
		,유지고14		NUMERIC(18, 0)	DEFAULT 0
		,유지율14		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고18		NUMERIC(18, 0)	DEFAULT 0
		,유지고18		NUMERIC(18, 0)	DEFAULT 0
		,유지율18		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고19		NUMERIC(18, 0)	DEFAULT 0
		,유지고19		NUMERIC(18, 0)	DEFAULT 0
		,유지율19		NUMERIC(18, 1)	DEFAULT 0.0 
		,모집고24		NUMERIC(18, 0)	DEFAULT 0
		,유지고24		NUMERIC(18, 0)	DEFAULT 0
		,유지율24		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고25		NUMERIC(18, 0)	DEFAULT 0
		,유지고25		NUMERIC(18, 0)	DEFAULT 0
		,유지율25		NUMERIC(18, 1)	DEFAULT 0.0

	    ,낙폭_13_14	    NUMERIC(18, 1)	DEFAULT 0.0
	    ,낙폭_18_19	    NUMERIC(18, 1)	DEFAULT 0.0
	    ,낙폭_24_25     NUMERIC(18, 1)	DEFAULT 0.0

		,모집고2_6		NUMERIC(18, 0)	DEFAULT 0
		,유지고2_6		NUMERIC(18, 0)	DEFAULT 0
		,유지율2_6		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고2_13		NUMERIC(18, 0)	DEFAULT 0
		,유지고2_13		NUMERIC(18, 0)	DEFAULT 0
		,유지율2_13		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고2_19		NUMERIC(18, 0)	DEFAULT 0
		,유지고2_19		NUMERIC(18, 0)	DEFAULT 0
		,유지율2_19		NUMERIC(18, 1)	DEFAULT 0.0
		,모집고2_25		NUMERIC(18, 0)	DEFAULT 0
		,유지고2_25		NUMERIC(18, 0)	DEFAULT 0
		,유지율2_25		NUMERIC(18, 1)	DEFAULT 0.0
		,순서3			NUMERIC(18, 0)	DEFAULT 0
		,순서4			NUMERIC(18, 0)	DEFAULT 0
	)
	 
	-- 점포 부분 집계
	SELECT	점포코드, 순서3
	INTO	#점포
	FROM	F_ORG_TopDown('0000000000')
	--ORDER BY 순서3
	
	CREATE NONCLUSTERED INDEX idx_#점포_001 on #점포(점포코드);

	-- 사원 기초 데이터 집계
	INSERT INTO #유지율(사업단, 본부, 지점, 사업단명, 본부명, 지점명, 사원코드, 사원명,  직책명, 입사일자, 퇴사일자, 직상점포코드, 순서3, 순서4)
	SELECT	 A.사업단
			,A.본부
			,A.지점
			,A.사업단명
			,A.본부명
			,A.지점명 
			,A.사원코드
			,A.사원명
			--,ISNULL(A.사원구분, '') AS 사원구분
			--,ISNULL(A.재직구분, '') AS 재직구분
			--,ISNULL(A.재직상세, '') AS 재직상세
			--,DBO.UFN_GET_NMCODE('HU212', A.재직상세) AS 재직상세명
			--,'' 재직상세명
			--,A.직책코드_new AS 직책코드
			--,'' 직책코드
			,A.직급명_new AS 직책명
			,A.입사일자
			,A.퇴직일자 as 퇴사일자
			,A.직상점포코드
			--,dbo.UFN_GET_위촉차월수(A.사원코드, @산출년월 + '01') AS 위촉차월수
			,ORG.순서3
			,10 AS 순서4
	--INTO	#사원마스터 -- drop table #사원마스터
	FROM	사원마스터v AS A(nolock)
	  INNER JOIN	#점포 AS ORG ON	A.직상점포코드 = ORG.점포코드
	where  (isnull(A.퇴직일자,'') = '' or A.퇴직일자 >= convert(varchar(6), dateadd(month,1,@산출년월+'01'),112)+'01' )


	--  INNER JOIN	DBO.F_재적기준('0000000000', @산출년월) AS E ON	A.사원코드 = E.사원코드	 AND E.집계대상 = 'Y'
	--WHERE	ISNULL(A.사업단, '') <> ''
	--AND		(CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드 END)
	--=		(CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드 END)
	--AND		(CASE WHEN @재직구분 = '' THEN '1' ELSE ISNULL(A.재직상세, '') END)
	--=		(CASE WHEN @재직구분 = '' THEN '1' ELSE @재직구분 END)
	 
	--1.재적인원수 기준 자료 저장
	-----------------------------------------------------------------------//시작	
	--INSERT INTO #유지율(사업단, 본부, 지점, 사업단명, 본부명, 지점명, 사원코드, 사원명,  직책명, 입사일자, 퇴사일자, 직상점포코드, 순서3, 순서4)
	--SELECT	사업단, 본부, 지점, 사업단명, 본부명, 지점명, 사원코드, 사원명,  직책명, 입사일자, 퇴사일자, 직상점포코드 ,순서3, 순서4
	--FROM	#사원마스터

	
	-----------------------------------------------------------------------//끝
	

  -- select top 100 * from 계약_유지율_03_보험사별  where 산출년월 = '202001'
     
   -- 2.사원별 유지율 기본자료 생성...
   --update a 
   --  set 
    

     select 
	  a.사업단, 본부, 지점, 사업단명, 본부명, 지점명, 사원코드, 사원명,  직책명, 입사일자, 퇴사일자, 직상점포코드
	  , 모집고02	= b.확정2_모집고
	  ,유지고02	= b.확정2_유지고
	  ,유지율02	= b.확정2_유지율 
	  ,모집고04	= b.확정4_모집고 
	  ,유지고04	= b.확정4_유지고 
	  ,유지율04	= b.확정4_유지율
	  ,모집고07	= b.확정7_모집고
	  ,유지고07	= b.확정7_유지고
	  ,유지율07	= b.확정7_유지율  
	  ,모집고13	= b.확정13_모집고 
	  ,유지고13	= b.확정13_유지고 
	  ,유지율13	= b.확정13_유지율 
	  ,모집고14	= b.확정14_모집고 
	  ,유지고14	= b.확정14_유지고 
	  ,유지율14	= b.확정14_유지율  
	  ,모집고18	= b.확정18_모집고
	  ,유지고18	= b.확정18_유지고
	  ,유지율18	= b.확정18_유지율 
	  ,모집고19	= b.확정19_모집고 
	  ,유지고19	= b.확정19_유지고 
	  ,유지율19	= b.확정19_유지율 
	  ,모집고24	= b.확정24_모집고 
	  ,유지고24	= b.확정24_유지고 
	  ,유지율24	= b.확정24_유지율 
	  ,모집고25	= b.확정25_모집고 
	  ,유지고25	= b.확정25_유지고 
	  ,유지율25	= b.확정25_유지율  
	  
	  ,convert(numeric(18,1),0) as 낙폭_13_14
	  ,convert(numeric(18,1),0) as 낙폭_18_19
	  ,convert(numeric(18,1),0) as 낙폭_24_25

	  ,모집고2_6  = b.확정2_6_모집고
	  ,유지고2_6  = b.확정2_6_유지고 
	  ,유지율2_6  = b.확정2_6_유지율 
	  ,모집고2_13 = b.확정2_13_모집고
	  ,유지고2_13 = b.확정2_13_유지고
	  ,유지율2_13 = b.확정2_13_유지율
	  ,모집고2_19 = b.확정2_19_모집고 
	  ,유지고2_19 = b.확정2_19_유지고
	  ,유지율2_19 = b.확정2_19_유지율 
	  ,모집고2_25 = b.확정2_25_모집고 
	  ,유지고2_25 = b.확정2_25_유지고 
	  ,유지율2_25 = b.확정2_25_유지율  
	  ,순서3, 순서4

	  into #유지율_기본자료
    
	from #유지율 a 
      inner join 계약_유지율_03_보험사별 b(nolock) on b.산출년월 = @산출년월 and b.보험사코드 = @보험사코드 and a.사원코드 = b.모집사원코드 

	  -- 낙폭차 처리....  전월집계자료와 비교..
	   /*
	  202009월의 13회차가 202010월에는 14회차가 되는 것이기 때문에 
      13-14낙폭은 '202010의 14회차-202009의 13회차'
      */
	  update a set 
	     낙폭_13_14 = a.유지율14 - b.확정13_유지율, 
		 낙폭_18_19 = a.유지율19 - b.확정18_유지율, 
		 낙폭_24_25 = a.유지율25 - b.확정24_유지율
	    from #유지율_기본자료 a
	     inner join 계약_유지율_03_보험사별 b(nolock) on b.산출년월 =  convert(varchar(6),dateadd(m,-1,@산출년월+'01'),112) 
		                                                 and b.보험사코드 = @보험사코드 and a.사원코드 = b.모집사원코드   


	  CREATE NONCLUSTERED INDEX idx_#유지율_001 on #유지율_기본자료(직상점포코드);

	-- select * from #유지율 

	-- 유지 항목이 존재하지 않는 데이터는 삭제
	/*
	DELETE	A
	FROM	#유지율 AS A
	LEFT OUTER JOIN
			#보험사별_유지율 AS B
	ON		A.사원코드 = B.사원코드
	WHERE	ISNULL(B.사원코드, '') = ''
	*/
	 

	-- 3. 회사전체 집계 (점포코드 검색 값만 무시한 전체 집계임..)
	insert into #유지율_전체
	SELECT	'' AS 사업단, '' AS 본부, '' AS 지점, '회사전체' AS 사업단명, '' as 본부명, '' AS 지점명, '' AS 사원코드, '' AS 사원명,  '전체합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
			,sum(모집고02) as 모집고02		
			,sum(유지고02) as 유지고02		
			,유지율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(유지고02) = 0 THEN 0 ELSE ROUND(((sum(유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)	
			,sum(모집고04) as 모집고04		
			,sum(유지고04) as 유지고04		
			,유지율04 = (CASE WHEN sum(모집고04) = 0 OR sum(유지고04) = 0 THEN 0 ELSE ROUND(((sum(유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)			
			,sum(모집고07) as 모집고07		
			,sum(유지고07) as 유지고07		
			,유지율07 = (CASE WHEN sum(모집고07) = 0 OR sum(유지고07) = 0 THEN 0 ELSE ROUND(((sum(유지고07) / 1000) / (sum(모집고07) / 1000)) * 100, 1, 1) END)				
			,sum(모집고13) as 모집고13		
			,sum(유지고13) as 유지고13		
			,유지율13 = (CASE WHEN sum(모집고13) = 0 OR sum(유지고13) = 0 THEN 0 ELSE ROUND(((sum(유지고13) / 1000) / (sum(모집고13) / 1000)) * 100, 1, 1) END)			
			,sum(모집고14) as 모집고14		
			,sum(유지고14) as 유지고14		
			,유지율14 = (CASE WHEN sum(모집고14) = 0 OR sum(유지고14) = 0 THEN 0 ELSE ROUND(((sum(유지고14) / 1000) / (sum(모집고14) / 1000)) * 100, 1, 1) END)			
			,sum(모집고18) as 모집고18		
			,sum(유지고18) as 유지고18		
			,유지율18 = (CASE WHEN sum(모집고18) = 0 OR sum(유지고18) = 0 THEN 0 ELSE ROUND(((sum(유지고18) / 1000) / (sum(모집고18) / 1000)) * 100, 1, 1) END)			
			,sum(모집고19) as 모집고19		
			,sum(유지고19) as 유지고19		
			,유지율19 = (CASE WHEN sum(모집고19) = 0 OR sum(유지고19) = 0 THEN 0 ELSE ROUND(((sum(유지고19) / 1000) / (sum(모집고19) / 1000)) * 100, 1, 1) END)			
			,sum(모집고24) as 모집고24		
			,sum(유지고24) as 유지고24		
			,유지율24 = (CASE WHEN sum(모집고24) = 0 OR sum(유지고24) = 0 THEN 0 ELSE ROUND(((sum(유지고24) / 1000) / (sum(모집고24) / 1000)) * 100, 1, 1) END)			
			,sum(모집고25) as 모집고25		
			,sum(유지고25) as 유지고25		
			,유지율25 = (CASE WHEN sum(모집고25) = 0 OR sum(유지고25) = 0 THEN 0 ELSE ROUND(((sum(유지고25) / 1000) / (sum(모집고25) / 1000)) * 100, 1, 1) END)			
			
			,낙폭_13_14  = avg(낙폭_13_14)
			,낙폭_18_19  = avg(낙폭_18_19)
			,낙폭_24_25  = avg(낙폭_24_25)
			
			,sum(모집고2_6)  as 모집고2_6	
			,sum(유지고2_6)  as 유지고2_6	
			,유지율2_6 = (CASE WHEN sum(모집고2_6) = 0 OR sum(유지고2_6) = 0 THEN 0 ELSE ROUND(((sum(유지고2_6) / 1000) / (sum(모집고2_6) / 1000)) * 100, 1, 1) END)	
			,sum(모집고2_13) as 모집고2_13
			,sum(유지고2_13) as 유지고2_13
			,유지율2_13 = (CASE WHEN sum(모집고2_13) = 0 OR sum(유지고2_13) = 0 THEN 0 ELSE ROUND(((sum(유지고2_13) / 1000) / (sum(모집고2_13) / 1000)) * 100, 1, 1) END)	
			,sum(모집고2_19) as 모집고2_19
			,sum(유지고2_19) as 유지고2_19
			,유지율2_19 = (CASE WHEN sum(모집고2_19) = 0 OR sum(유지고2_19) = 0 THEN 0 ELSE ROUND(((sum(유지고2_19) / 1000) / (sum(모집고2_19) / 1000)) * 100, 1, 1) END)	
			,sum(모집고2_25) as 모집고2_25
			,sum(유지고2_25) as 유지고2_25
			,유지율2_25 = (CASE WHEN sum(모집고2_25) = 0 OR sum(유지고2_25) = 0 THEN 0 ELSE ROUND(((sum(유지고2_25) / 1000) / (sum(모집고2_25) / 1000)) * 100, 1, 1) END)				 
			 
			,1 AS 순서3, 0 AS 순서4
	--INTO	#회사  -- drop table #회사
	FROM	#유지율_기본자료

	
	  -- 0: 회사전체 => 낙폭차 처리....  전월집계자료와 비교..
	   /*
	  202009월의 13회차가 202010월에는 14회차가 되는 것이기 때문에 
      13-14낙폭은 '202010의 14회차-202009의 13회차'
      */
	  update a set 
	     낙폭_13_14 = a.유지율14 - b.확정13_유지율, 
		 낙폭_18_19 = a.유지율19 - b.확정18_유지율, 
		 낙폭_24_25 = a.유지율25 - b.확정24_유지율
	    from #유지율_전체 a
	     inner join ( select (CASE WHEN sum(확정13_모집고) = 0 OR sum(확정13_유지고) = 0 THEN 0 ELSE ROUND(((sum(확정13_유지고) / 1000) / (sum(확정13_모집고) / 1000)) * 100, 1, 1) END) as 확정13_유지율
		                    ,(CASE WHEN sum(확정18_모집고) = 0 OR sum(확정18_유지고) = 0 THEN 0 ELSE ROUND(((sum(확정18_유지고) / 1000) / (sum(확정18_모집고) / 1000)) * 100, 1, 1) END) as 확정18_유지율
							,(CASE WHEN sum(확정24_모집고) = 0 OR sum(확정24_유지고) = 0 THEN 0 ELSE ROUND(((sum(확정24_유지고) / 1000) / (sum(확정24_모집고) / 1000)) * 100, 1, 1) END) as 확정24_유지율
							,1 as 순서3
		     from 계약_유지율_03_보험사별 b(nolock) where 산출년월 =  convert(varchar(6),dateadd(m,-1,@산출년월+'01'),112) 
		  ) b on a.순서3 = b.순서3
		 where a.순서4 = 0
		  


	-- select * from #회사 
	
	
	-- 4. 사업단별 집계  ------------------------------------------------------------------
	insert into #유지율_전체
	SELECT 
			a.사업단, '' AS 본부, '' AS 지점, a.사업단명, '' as 본부명, '' AS 지점명, '' AS 사원코드, '' AS 사원명,  '사업단합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
			,sum(모집고02) as 모집고02		
			,sum(유지고02) as 유지고02		
			,유지율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(유지고02) = 0 THEN 0 ELSE ROUND(((sum(유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)	
			,sum(모집고04) as 모집고04		
			,sum(유지고04) as 유지고04		
			,유지율04 = (CASE WHEN sum(모집고04) = 0 OR sum(유지고04) = 0 THEN 0 ELSE ROUND(((sum(유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)			
			,sum(모집고07) as 모집고07		
			,sum(유지고07) as 유지고07		
			,유지율07 = (CASE WHEN sum(모집고07) = 0 OR sum(유지고07) = 0 THEN 0 ELSE ROUND(((sum(유지고07) / 1000) / (sum(모집고07) / 1000)) * 100, 1, 1) END)				
			,sum(모집고13) as 모집고13		
			,sum(유지고13) as 유지고13		
			,유지율13 = (CASE WHEN sum(모집고13) = 0 OR sum(유지고13) = 0 THEN 0 ELSE ROUND(((sum(유지고13) / 1000) / (sum(모집고13) / 1000)) * 100, 1, 1) END)			
			,sum(모집고14) as 모집고14		
			,sum(유지고14) as 유지고14		
			,유지율14 = (CASE WHEN sum(모집고14) = 0 OR sum(유지고14) = 0 THEN 0 ELSE ROUND(((sum(유지고14) / 1000) / (sum(모집고14) / 1000)) * 100, 1, 1) END)			
			,sum(모집고18) as 모집고18		
			,sum(유지고18) as 유지고18		
			,유지율18 = (CASE WHEN sum(모집고18) = 0 OR sum(유지고18) = 0 THEN 0 ELSE ROUND(((sum(유지고18) / 1000) / (sum(모집고18) / 1000)) * 100, 1, 1) END)			
			,sum(모집고19) as 모집고19		
			,sum(유지고19) as 유지고19		
			,유지율19 = (CASE WHEN sum(모집고19) = 0 OR sum(유지고19) = 0 THEN 0 ELSE ROUND(((sum(유지고19) / 1000) / (sum(모집고19) / 1000)) * 100, 1, 1) END)			
			,sum(모집고24) as 모집고24		
			,sum(유지고24) as 유지고24		
			,유지율24 = (CASE WHEN sum(모집고24) = 0 OR sum(유지고24) = 0 THEN 0 ELSE ROUND(((sum(유지고24) / 1000) / (sum(모집고24) / 1000)) * 100, 1, 1) END)			
			,sum(모집고25) as 모집고25		
			,sum(유지고25) as 유지고25		
			,유지율25 = (CASE WHEN sum(모집고25) = 0 OR sum(유지고25) = 0 THEN 0 ELSE ROUND(((sum(유지고25) / 1000) / (sum(모집고25) / 1000)) * 100, 1, 1) END)			
			
			,낙폭_13_14   = 0 --avg(낙폭_13_14)
			,낙폭_18_19   = 0 --avg(낙폭_18_19)
			,낙폭_24_25   = 0 -- avg(낙폭_24_25)
			
			,sum(모집고2_6)  as 모집고2_6	
			,sum(유지고2_6)  as 유지고2_6	
			,유지율2_6 = (CASE WHEN sum(모집고2_6) = 0 OR sum(유지고2_6) = 0 THEN 0 ELSE ROUND(((sum(유지고2_6) / 1000) / (sum(모집고2_6) / 1000)) * 100, 1, 1) END)	
			,sum(모집고2_13) as 모집고2_13
			,sum(유지고2_13) as 유지고2_13
			,유지율2_13 = (CASE WHEN sum(모집고2_13) = 0 OR sum(유지고2_13) = 0 THEN 0 ELSE ROUND(((sum(유지고2_13) / 1000) / (sum(모집고2_13) / 1000)) * 100, 1, 1) END)	
			,sum(모집고2_19) as 모집고2_19
			,sum(유지고2_19) as 유지고2_19
			,유지율2_19 = (CASE WHEN sum(모집고2_19) = 0 OR sum(유지고2_19) = 0 THEN 0 ELSE ROUND(((sum(유지고2_19) / 1000) / (sum(모집고2_19) / 1000)) * 100, 1, 1) END)	
			,sum(모집고2_25) as 모집고2_25
			,sum(유지고2_25) as 유지고2_25
			,유지율2_25 = (CASE WHEN sum(모집고2_25) = 0 OR sum(유지고2_25) = 0 THEN 0 ELSE ROUND(((sum(유지고2_25) / 1000) / (sum(모집고2_25) / 1000)) * 100, 1, 1) END)				 
			 
			,CONVERT(NUMERIC(18, 0),0) AS 순서3, 1 AS 순서4
	--INTO	#사업단  -- drop table #사업단
	FROM	#유지율_기본자료 a
	  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
	group by a.사업단, a.사업단명

	-- select * from #사업단 
	update A
	  set 순서3 = B.순서3
	from  #유지율_전체 A
	INNER JOIN
			#점포 AS B
	ON		A.사업단 = B.점포코드 and 순서4=1
	 
	 
	   -- 0: 사업단. => 낙폭차 처리....  전월집계자료와 비교.. 
	  update a set 
	     낙폭_13_14 = a.유지율14 - b.확정13_유지율, 
		 낙폭_18_19 = a.유지율19 - b.확정18_유지율, 
		 낙폭_24_25 = a.유지율25 - b.확정24_유지율
	    from #유지율_전체 a
	     inner join ( select hu.사업단
		                    ,(CASE WHEN sum(확정13_모집고) = 0 OR sum(확정13_유지고) = 0 THEN 0 ELSE ROUND(((sum(확정13_유지고) / 1000) / (sum(확정13_모집고) / 1000)) * 100, 1, 1) END) as 확정13_유지율
		                    ,(CASE WHEN sum(확정18_모집고) = 0 OR sum(확정18_유지고) = 0 THEN 0 ELSE ROUND(((sum(확정18_유지고) / 1000) / (sum(확정18_모집고) / 1000)) * 100, 1, 1) END) as 확정18_유지율
							,(CASE WHEN sum(확정24_모집고) = 0 OR sum(확정24_유지고) = 0 THEN 0 ELSE ROUND(((sum(확정24_유지고) / 1000) / (sum(확정24_모집고) / 1000)) * 100, 1, 1) END) as 확정24_유지율							 
		     from 계약_유지율_03_보험사별 b(nolock) 
			   inner join #유지율 hu on b.모집사원코드 = hu.사원코드  --and convert(varchar(8),dateadd(d,-day(@산출년월+'01'),@산출년월+'01'),112)  between hu.시작년월  and  hu.종료년월 
			 where 산출년월 =  convert(varchar(6),dateadd(m,-1,@산출년월+'01'),112) 
			 group by hu.사업단
		  ) b on a.사업단 = b.사업단 
		 where a.순서4 = 1
		  
		  
		  	  
	-- 사업단 순서 UPDATE
	/*UPDATE	A
	SET	    순서3 = B.순서3
	FROM	#사업단 AS A
	INNER JOIN
			#점포 AS B
	ON		A.사업단 = B.점포코드
	*/
	--- 사업단 집계 종료 ---------------------------------------------------------------------------------------------------------------

	
	-- 5. 본부별 집계  ------------------------------------------------------------------
	insert into #유지율_전체
	SELECT 
			a.사업단, a.본부, '' AS 지점, a.사업단명, a.본부명, '' AS 지점명, '' AS 사원코드, '' AS 사원명, '본부합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
			,sum(모집고02) as 모집고02		
			,sum(유지고02) as 유지고02		
			,유지율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(유지고02) = 0 THEN 0 ELSE ROUND(((sum(유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)	
			,sum(모집고04) as 모집고04		
			,sum(유지고04) as 유지고04		
			,유지율04 = (CASE WHEN sum(모집고04) = 0 OR sum(유지고04) = 0 THEN 0 ELSE ROUND(((sum(유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)			
			,sum(모집고07) as 모집고07		
			,sum(유지고07) as 유지고07		
			,유지율07 = (CASE WHEN sum(모집고07) = 0 OR sum(유지고07) = 0 THEN 0 ELSE ROUND(((sum(유지고07) / 1000) / (sum(모집고07) / 1000)) * 100, 1, 1) END)				
			,sum(모집고13) as 모집고13		
			,sum(유지고13) as 유지고13		
			,유지율13 = (CASE WHEN sum(모집고13) = 0 OR sum(유지고13) = 0 THEN 0 ELSE ROUND(((sum(유지고13) / 1000) / (sum(모집고13) / 1000)) * 100, 1, 1) END)			
			,sum(모집고14) as 모집고14		
			,sum(유지고14) as 유지고14		
			,유지율14 = (CASE WHEN sum(모집고14) = 0 OR sum(유지고14) = 0 THEN 0 ELSE ROUND(((sum(유지고14) / 1000) / (sum(모집고14) / 1000)) * 100, 1, 1) END)			
			,sum(모집고18) as 모집고18		
			,sum(유지고18) as 유지고18		
			,유지율18 = (CASE WHEN sum(모집고18) = 0 OR sum(유지고18) = 0 THEN 0 ELSE ROUND(((sum(유지고18) / 1000) / (sum(모집고18) / 1000)) * 100, 1, 1) END)			
			,sum(모집고19) as 모집고19		
			,sum(유지고19) as 유지고19		
			,유지율19 = (CASE WHEN sum(모집고19) = 0 OR sum(유지고19) = 0 THEN 0 ELSE ROUND(((sum(유지고19) / 1000) / (sum(모집고19) / 1000)) * 100, 1, 1) END)			
			,sum(모집고24) as 모집고24		
			,sum(유지고24) as 유지고24		
			,유지율24 = (CASE WHEN sum(모집고24) = 0 OR sum(유지고24) = 0 THEN 0 ELSE ROUND(((sum(유지고24) / 1000) / (sum(모집고24) / 1000)) * 100, 1, 1) END)			
			,sum(모집고25) as 모집고25		
			,sum(유지고25) as 유지고25		
			,유지율25 = (CASE WHEN sum(모집고25) = 0 OR sum(유지고25) = 0 THEN 0 ELSE ROUND(((sum(유지고25) / 1000) / (sum(모집고25) / 1000)) * 100, 1, 1) END)			
			
			,낙폭_13_14  = 0 --avg(낙폭_13_14)
			,낙폭_18_19  = 0 --avg(낙폭_18_19)
			,낙폭_24_25  = 0 --avg(낙폭_24_25)
			
			,sum(모집고2_6)  as 모집고2_6	
			,sum(유지고2_6)  as 유지고2_6	
			,유지율2_6 = (CASE WHEN sum(모집고2_6) = 0 OR sum(유지고2_6) = 0 THEN 0 ELSE ROUND(((sum(유지고2_6) / 1000) / (sum(모집고2_6) / 1000)) * 100, 1, 1) END)	
			,sum(모집고2_13) as 모집고2_13
			,sum(유지고2_13) as 유지고2_13
			,유지율2_13 = (CASE WHEN sum(모집고2_13) = 0 OR sum(유지고2_13) = 0 THEN 0 ELSE ROUND(((sum(유지고2_13) / 1000) / (sum(모집고2_13) / 1000)) * 100, 1, 1) END)	
			,sum(모집고2_19) as 모집고2_19
			,sum(유지고2_19) as 유지고2_19
			,유지율2_19 = (CASE WHEN sum(모집고2_19) = 0 OR sum(유지고2_19) = 0 THEN 0 ELSE ROUND(((sum(유지고2_19) / 1000) / (sum(모집고2_19) / 1000)) * 100, 1, 1) END)	
			,sum(모집고2_25) as 모집고2_25
			,sum(유지고2_25) as 유지고2_25
			,유지율2_25 = (CASE WHEN sum(모집고2_25) = 0 OR sum(유지고2_25) = 0 THEN 0 ELSE ROUND(((sum(유지고2_25) / 1000) / (sum(모집고2_25) / 1000)) * 100, 1, 1) END)				 
			 
			,CONVERT(NUMERIC(18, 0),0) AS 순서3, 2 AS 순서4
	--INTO	#본부  -- drop table #본부
	FROM	#유지율_기본자료 a
	  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
	where isnull(a.본부,'') <> ''
	group by a.사업단,a.사업단명,a.본부,a.본부명 

	update A
	  set 순서3 = B.순서3
	from  #유지율_전체 A
	INNER JOIN	#점포 AS B ON A.본부 = B.점포코드 and A.순서4=2


	  -- 0: 본부. => 낙폭차 처리....  전월집계자료와 비교.. 
	  update a set 
	     낙폭_13_14 = a.유지율14 - b.확정13_유지율, 
		 낙폭_18_19 = a.유지율19 - b.확정18_유지율, 
		 낙폭_24_25 = a.유지율25 - b.확정24_유지율
	    from #유지율_전체 a
	     inner join ( select hu.본부
		                    ,(CASE WHEN sum(확정13_모집고) = 0 OR sum(확정13_유지고) = 0 THEN 0 ELSE ROUND(((sum(확정13_유지고) / 1000) / (sum(확정13_모집고) / 1000)) * 100, 1, 1) END) as 확정13_유지율
		                    ,(CASE WHEN sum(확정18_모집고) = 0 OR sum(확정18_유지고) = 0 THEN 0 ELSE ROUND(((sum(확정18_유지고) / 1000) / (sum(확정18_모집고) / 1000)) * 100, 1, 1) END) as 확정18_유지율
							,(CASE WHEN sum(확정24_모집고) = 0 OR sum(확정24_유지고) = 0 THEN 0 ELSE ROUND(((sum(확정24_유지고) / 1000) / (sum(확정24_모집고) / 1000)) * 100, 1, 1) END) as 확정24_유지율							 
		     from 계약_유지율_03_보험사별 b(nolock) 
			   inner join #유지율 hu on b.모집사원코드 = hu.사원코드  --and convert(varchar(8),dateadd(d,-day(@산출년월+'01'),@산출년월+'01'),112)  between hu.시작년월  and  hu.종료년월 
			 where 산출년월 =  convert(varchar(6),dateadd(m,-1,@산출년월+'01'),112) 
			 group by hu.본부
		  ) b on a.본부 = b.본부 
	   where a.순서4 = 2
		 

	-- select * from #본부 
	 	  
	--  순서 UPDATE
	/*UPDATE	A
	SET	    순서3 = B.순서3
	FROM	#본부  AS A
	INNER JOIN
			#점포 AS B
	ON		A.본부 = B.점포코드*/
	--- 본부 집계 종료 ---------------------------------------------------------------------------------------------------------------



	-- 6. 지점별 집계  ------------------------------------------------------------------
	insert into #유지율_전체
	SELECT 
			a.사업단, a.본부, a.지점, a.사업단명, a.본부명, a.지점명, '' AS 사원코드, '' AS 사원명, '지점합계' AS 직책명 ,'' 입사일자, '' 퇴사일자, '' 직상점포코드
			,sum(모집고02) as 모집고02		
			,sum(유지고02) as 유지고02		
			,유지율02 =	(CASE WHEN sum(모집고02) = 0 OR sum(유지고02) = 0 THEN 0 ELSE ROUND(((sum(유지고02) / 1000) / (sum(모집고02) / 1000)) * 100, 1, 1) END)	
			,sum(모집고04) as 모집고04		
			,sum(유지고04) as 유지고04		
			,유지율04 = (CASE WHEN sum(모집고04) = 0 OR sum(유지고04) = 0 THEN 0 ELSE ROUND(((sum(유지고04) / 1000) / (sum(모집고04) / 1000)) * 100, 1, 1) END)			
			,sum(모집고07) as 모집고07		
			,sum(유지고07) as 유지고07		
			,유지율07 = (CASE WHEN sum(모집고07) = 0 OR sum(유지고07) = 0 THEN 0 ELSE ROUND(((sum(유지고07) / 1000) / (sum(모집고07) / 1000)) * 100, 1, 1) END)				
			,sum(모집고13) as 모집고13		
			,sum(유지고13) as 유지고13		
			,유지율13 = (CASE WHEN sum(모집고13) = 0 OR sum(유지고13) = 0 THEN 0 ELSE ROUND(((sum(유지고13) / 1000) / (sum(모집고13) / 1000)) * 100, 1, 1) END)			
			,sum(모집고14) as 모집고14		
			,sum(유지고14) as 유지고14		
			,유지율14 = (CASE WHEN sum(모집고14) = 0 OR sum(유지고14) = 0 THEN 0 ELSE ROUND(((sum(유지고14) / 1000) / (sum(모집고14) / 1000)) * 100, 1, 1) END)			
			,sum(모집고18) as 모집고18		
			,sum(유지고18) as 유지고18		
			,유지율18 = (CASE WHEN sum(모집고18) = 0 OR sum(유지고18) = 0 THEN 0 ELSE ROUND(((sum(유지고18) / 1000) / (sum(모집고18) / 1000)) * 100, 1, 1) END)			
			,sum(모집고19) as 모집고19		
			,sum(유지고19) as 유지고19		
			,유지율19 = (CASE WHEN sum(모집고19) = 0 OR sum(유지고19) = 0 THEN 0 ELSE ROUND(((sum(유지고19) / 1000) / (sum(모집고19) / 1000)) * 100, 1, 1) END)			
			,sum(모집고24) as 모집고24		
			,sum(유지고24) as 유지고24		
			,유지율24 = (CASE WHEN sum(모집고24) = 0 OR sum(유지고24) = 0 THEN 0 ELSE ROUND(((sum(유지고24) / 1000) / (sum(모집고24) / 1000)) * 100, 1, 1) END)			
			,sum(모집고25) as 모집고25		
			,sum(유지고25) as 유지고25		
			,유지율25 = (CASE WHEN sum(모집고25) = 0 OR sum(유지고25) = 0 THEN 0 ELSE ROUND(((sum(유지고25) / 1000) / (sum(모집고25) / 1000)) * 100, 1, 1) END)			
			
			,낙폭_13_14  = 0 --avg(낙폭_13_14)
			,낙폭_18_19  = 0 --avg(낙폭_18_19)
			,낙폭_24_25  = 0 --avg(낙폭_24_25)
			
			,sum(모집고2_6)  as 모집고2_6	
			,sum(유지고2_6)  as 유지고2_6	
			,유지율2_6 = (CASE WHEN sum(모집고2_6) = 0 OR sum(유지고2_6) = 0 THEN 0 ELSE ROUND(((sum(유지고2_6) / 1000) / (sum(모집고2_6) / 1000)) * 100, 1, 1) END)	
			,sum(모집고2_13) as 모집고2_13
			,sum(유지고2_13) as 유지고2_13
			,유지율2_13 = (CASE WHEN sum(모집고2_13) = 0 OR sum(유지고2_13) = 0 THEN 0 ELSE ROUND(((sum(유지고2_13) / 1000) / (sum(모집고2_13) / 1000)) * 100, 1, 1) END)	
			,sum(모집고2_19) as 모집고2_19
			,sum(유지고2_19) as 유지고2_19
			,유지율2_19 = (CASE WHEN sum(모집고2_19) = 0 OR sum(유지고2_19) = 0 THEN 0 ELSE ROUND(((sum(유지고2_19) / 1000) / (sum(모집고2_19) / 1000)) * 100, 1, 1) END)	
			,sum(모집고2_25) as 모집고2_25
			,sum(유지고2_25) as 유지고2_25
			,유지율2_25 = (CASE WHEN sum(모집고2_25) = 0 OR sum(유지고2_25) = 0 THEN 0 ELSE ROUND(((sum(유지고2_25) / 1000) / (sum(모집고2_25) / 1000)) * 100, 1, 1) END)				 
			 
			,CONVERT(NUMERIC(18, 0),0) AS 순서3, 3 AS 순서4
	--INTO	#지점  -- drop table #지점
	FROM	#유지율_기본자료 a
	  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
	where isnull(a.지점,'') <> ''
	group by a.사업단,a.사업단명,a.본부,a.본부명 ,a.지점,a.지점명

	update A
	  set 순서3 = B.순서3
	from  #유지율_전체 A
	INNER JOIN	#점포 AS B ON A.지점 = B.점포코드 and A.순서4=3

	  -- 2: 지점. => 낙폭차 처리....  전월집계자료와 비교.. 
	  update a set 
	     낙폭_13_14 = a.유지율14 - b.확정13_유지율, 
		 낙폭_18_19 = a.유지율19 - b.확정18_유지율, 
		 낙폭_24_25 = a.유지율25 - b.확정24_유지율
	    from #유지율_전체 a
	     inner join ( select hu.지점
		                    ,(CASE WHEN sum(확정13_모집고) = 0 OR sum(확정13_유지고) = 0 THEN 0 ELSE ROUND(((sum(확정13_유지고) / 1000) / (sum(확정13_모집고) / 1000)) * 100, 1, 1) END) as 확정13_유지율
		                    ,(CASE WHEN sum(확정18_모집고) = 0 OR sum(확정18_유지고) = 0 THEN 0 ELSE ROUND(((sum(확정18_유지고) / 1000) / (sum(확정18_모집고) / 1000)) * 100, 1, 1) END) as 확정18_유지율
							,(CASE WHEN sum(확정24_모집고) = 0 OR sum(확정24_유지고) = 0 THEN 0 ELSE ROUND(((sum(확정24_유지고) / 1000) / (sum(확정24_모집고) / 1000)) * 100, 1, 1) END) as 확정24_유지율							 
		     from 계약_유지율_03_보험사별 b(nolock) 
			   inner join #유지율 hu on b.모집사원코드 = hu.사원코드  --and convert(varchar(8),dateadd(d,-day(@산출년월+'01'),@산출년월+'01'),112)  between hu.시작년월  and  hu.종료년월 
			 where 산출년월 =  convert(varchar(6),dateadd(m,-1,@산출년월+'01'),112) 
			 group by hu.지점
		  ) b on a.지점 = b.지점 
		  where a.순서4 = 3


	-- select * from #지점
	 	  
	--  순서 UPDATE
	/*UPDATE	A
	SET	    순서3 = B.순서3
	FROM	#지점  AS A
	INNER JOIN
			#점포 AS B
	ON		A.지점 = B.점포코드*/
	--- 지점 집계 종료 ---------------------------------------------------------------------------------------------------------------
	 
 -- CREATE NONCLUSTERED INDEX  idx_tmp_##유지율_전체_001  ON  #유지율_전체 (순서3) 
	


	-- 결과출력  
	SELECT	@산출년월 as 산출년월, @보험사코드 as 보험사코드,*, '0' sup_사업단, '0' sup_본부, '0' sup_지점
	FROM	(
				SELECT	*
				FROM	#유지율_전체 
				UNION ALL
				SELECT	a.*
				FROM	#유지율_기본자료 a
				  inner join dbo.F_ORG_TopDown(@점포코드) b on a.직상점포코드 = b.점포코드 
				  where a.사원코드 like  @사원코드 +'%'
			) AS A
	WHERE	순서3 <> 0
	ORDER BY 순서3, 순서4
 
	--DROP TABLE #사원마스터;
	--DROP TABLE #회사;
	--DROP TABLE #본부;
	--DROP TABLE #지점;
	--DROP TABLE #사업단;
	DROP TABLE #유지율;
	drop table #유지율_전체;

	--SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
