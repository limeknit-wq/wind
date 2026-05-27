

-- 신전산 MegaNet 반영 완료

-- =============================================
-- Author:		김종진
-- Create date: 2015.10.21
-- Description:	수수료집계_사원_솔로몬

-- exec P_수수료집계_사원_솔로몬 '20200228','0000000767','130001'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료집계_사원_솔로몬]
(
	 @지급일자	varchar(8)
	,@본부코드	varchar(10)
	,@등록자	varchar(15)
)
AS
BEGIN
	set nocount on

	DECLARE 
		 @전월미환수일자  VARCHAR(8) = ''
  	    ,@업적년월        VARCHAR(6) = ''
	    ,@업적년월말일자  VARCHAR(8) = ''

	SET @업적년월       = LEFT(@지급일자,6);
	SET @업적년월말일자 = CONVERT(VARCHAR(8),DATEADD(DD,-1,DATEADD(MM,1,@업적년월+'01')),112);

	--지급일자 (6자리: 마감년월) 화면에서 전달함으로... 마감년월 말일자로 설정
	SET @지급일자 = @업적년월말일자;

   --*************************** 임시테이블 생성 (시작) ***************************
	CREATE TABLE #수수료집계(
		업적년월			    varchar(8)
		,사원코드			    varchar(15)
		,본부코드			    varchar(10)
		,지사코드			    varchar(10)
		,지점코드			    varchar(10)
		,센터코드		        varchar(10)
		,팀코드				    varchar(10)
		,지급구분			    varchar(20)
		,신계약건수			    int default 0
		,신계약보험료		    numeric(18,0) default 0
		,유지계약건수		    int default 0
		,유지계약보험료		    numeric(18,0) default 0
		,해약건수			    int default 0
		,지급수수료			    numeric(18,0) default 0
		,환수수수료			    numeric(18,0) default 0
							    
		,과표건수			    int default 0
		,과표금액			    numeric(18,0) default 0
		,비과표건수			    int default 0
		,비과표금액			    numeric(18,0) default 0
		,원천세기공제		    numeric(18,0) default 0
		,기지급공제			    numeric(18,0) default 0

		,기타지급공제세전건수	numeric(18,0) default 0
		,기타지급세전			numeric(18,0) default 0
		,기타공제세전			numeric(18,0) default 0
	    ,기타지급세전물품		numeric(18,0) default 0
		,세전지급액				numeric(18,0) default 0
		,소득세					numeric(18,0) default 0
		,주민세					numeric(18,0) default 0
		,부가세					numeric(18,0) default 0
		,세후지급액				numeric(18,0) default 0
		,기타지급공제세후건수	numeric(18,0) default 0
		,기타지급세후			numeric(18,0) default 0
		,기타공제세후			numeric(18,0) default 0
		,지급보류액				numeric(18,0) default 0
		,보류지급액				numeric(18,0) default 0
		,실지급액				numeric(18,0) default 0
		,전월미환수잔액			numeric(18,0) default 0
		,전월세후미환수잔액		numeric(18,0) default 0
		,당월환수금액			numeric(18,0) default 0
		,당월미환수잔액			numeric(18,0) default 0
		,이행보증금액			numeric(18,0) default 0
		,적립금한도				numeric(18,0) default 0
		,적립금액				numeric(18,0) default 0
		,당월적립금액			numeric(18,0) default 0
		,세후미환수금액			numeric(18,0) default 0 -- 전월-세후미환수금액
		,당월세후미환수금액		numeric(18,0) default 0
		,당월발생미환수			numeric(18,0) default 0
		,당월발생차감환수		numeric(18,0) default 0
		,세전계산금액			numeric(18,0) default 0
		,당월세후추가금액		numeric(18,0) default 0
		,당월세후공제			numeric(18,0) default 0

		,당월세후차감금액		numeric(18,0) default 0
		,당월세후미환수잔액		numeric(18,0) default 0

		,적립대상금액			numeric(18,0) default 0
		,적립대상금액2			numeric(18,0) default 0
	    --primary key (지급일자,사원코드)
	) 
   --*************************** 임시테이블 생성 (끝) ***************************


	-- 1. 기초데이터 생성 --------------------------------------------------------------------------------------------------
	-- ⓐ 기초데이터:수수료상세_사원
	select * 
	  into #임시_수수료상세_사원 
	  from 수수료상세_사원 (nolock) 
	 where 업적년월 = @업적년월 
	   and 본부코드 = @본부코드

	select	 a.업적년월,a.사원코드,a.본부코드,a.지사코드,a.지점코드,a.센터코드,a.팀코드,a.지급구분
			,A.수수료명 as 수수료명, count(*) 건수, sum(지급액) 지급수수료
	into	#수수료상세_임시2
	from	#임시_수수료상세_사원 as a (nolock)
	       INNER JOIN SY_HRCODE AS B (NOLOCK) ON A.수수료명 = LTRIM(RTRIM(B.NM_CODE)) AND B.CL_CODE = 'IS895'			
	group by a.업적년월,a.사원코드,a.본부코드,a.지사코드,a.지점코드,a.센터코드,a.팀코드,a.지급구분, A.수수료명


	-- ⓑ 사원-집계 데이터 생성
	insert into #수수료집계(업적년월,사원코드,지급구분,본부코드,지사코드,지점코드,센터코드,팀코드,지급수수료,환수수수료,과표금액,비과표금액)
	select a.업적년월
	      ,a.사원코드
		  ,'지급'   AS 지급구분
	      ,B.사업단 AS 본부코드
		  ,ISNULL(B.본부,'') AS 지사코드
		  ,ISNULL(B.지점,'') AS 지점코드
		  ,ISNULL(B.센터,'') AS 센터코드
		  ,ISNULL(B.팀,'')   AS 팀코드
		  ,SUM(A.지급수수료),SUM(A.환수수수료),SUM(A.과표금액),SUM(A.비과표금액)
	from	(select 업적년월,사원코드,지급구분
					,isnull(sum(case when 지급구분 = '지급'	then 지급액 else 0 end),0) as 지급수수료
					,isnull(sum(case when 지급구분 = '과표'	then 지급액 else 0 end),0) as 과표금액
					,isnull(sum(case when 지급구분 = '환수'	then 지급액 else 0 end),0) as 환수수수료
					,isnull(sum(case when 지급구분 = '비과표'then 지급액 else 0 end),0) as 비과표금액 
			 from	#임시_수수료상세_사원
			 group by 업적년월,사원코드,지급구분 )as a
			 INNER JOIN 사원마스터V AS B (NOLOCK) ON A.사원코드 = B.사원코드
	group by a.업적년월,a.사원코드,b.사업단,ISNULL(B.본부,''),ISNULL(B.지점,''),ISNULL(B.센터,''),ISNULL(B.팀,'')

	-- ⓒ 건수 및 전월미환수잔액 
	update	a 
	   set	a.신계약건수			= isnull((select 건수       from #수수료상세_임시2 where 사원코드 = a.사원코드 and 수수료명 IN ('초회수수료','모집수수료')),0)
			,a.신계약보험료			= isnull((select 지급수수료 from #수수료상세_임시2 where 사원코드 = a.사원코드 and 수수료명 IN ('초회수수료','모집수수료')),0)
			,a.유지계약건수			= isnull((select 건수       from #수수료상세_임시2 where 사원코드 = a.사원코드 and 수수료명 IN ('유지수수료','계약관리수수료')),0)
			,a.유지계약보험료		= isnull((select 지급수수료 from #수수료상세_임시2 where 사원코드 = a.사원코드 and 수수료명 IN ('유지수수료','계약관리수수료')),0)
			,a.해약건수				= isnull((select 지급수수료 from #수수료상세_임시2 where 사원코드 = a.사원코드 and 수수료명 = '환수수수료'),0)
			,a.기타지급공제세전건수	= isnull((select 건수       from #수수료상세_임시2 where 사원코드 = a.사원코드 and 수수료명 in('기타공제세전','기타지급세전')),0)
			,a.기타지급공제세후건수	= isnull((select 건수       from #수수료상세_임시2 where 사원코드 = a.사원코드 and 수수료명 in('기타공제세후','기타지급세후')),0)
			
			,a.세전지급액			= (a.지급수수료 + a.과표금액 - ABS(a.환수수수료))
			
			,a.전월미환수잔액		= isnull((select top 1 당일금액 
			                                    from 미환수마스터_메가 b (nolock) 
			                                   where b.본부코드 = @본부코드
											     and b.사원코드 = a.사원코드 
												 and b.미환수일자 < @지급일자
												 and 업무구분 = '지급미환수' 
											   order by b.미환수일자 desc),0)
			
			,a.전월세후미환수잔액	= isnull((select top 1 당일금액 
			                                    from 미환수마스터_메가 b (nolock) 
											   where b.본부코드 = @본부코드
											     and b.사원코드 = a.사원코드 
												 and b.미환수일자 < @지급일자
												 and 업무구분 = '세후공제' 
											   order by b.미환수일자 desc),0)
	from	#수수료집계 as a

	--  원천세계산
    -- 원 단위 절사 로직 반영. 2020.02월 업적분부터 적용함(※2018.06.25 백성흠 수정)
    -----------------------------------------------------------------------------------------//시작
    IF @업적년월 <= '202001'
    BEGIN
	     update	#수수료집계 
	     set	소득세 = FLOOR((세전지급액)*1.0*3/1000)*10, 
	     		주민세 = FLOOR((세전지급액)*1.0*3/10000)*10
	     where	세전지급액 > 0
    END
    ELSE
    BEGIN
         --2.[2020.02월 ~ ] 업적부터 사용되는 로직(원 단위 절사)
         UPDATE #수수료집계 
            SET 소득세 = ROUND(((세전지급액) * 1.0 * 3/1000)  * 10,-1,1), 
    	        주민세 = ROUND(((세전지급액) * 1.0 * 3/10000) * 10,-1,1)
          WHERE	세전지급액 > 0
    END
    -----------------------------------------------------------------------------------------//끝
	-- 2024.08.20 주석 : 1000원 미만, 원천징수
	-- UPDATE #수수료집계 SET 소득세 = 0, 주민세 = 0  WHERE ABS(소득세) < 1000;
	UPDATE #수수료집계 SET 세전계산금액 = 세전지급액;

	-- 3. 결과 ----------------------------------------------------------------------------------------------------
	-- ⓑ 기공제금액
   -----------------------------------------------------------------------------------------//시작
    CREATE TABLE #tmp_원천세기공제(
       수금사원        VARCHAR(15) NULL
	  ,기지급공제액    NUMERIC(18, 0) DEFAULT 0
      ,원천세기공제액  NUMERIC(18, 0) DEFAULT 0
    )
		
    --1. 원천세기공제 자료 저장
    IF @업적년월 <= '202001'
    BEGIN
	     --1.기존 소스
	     INSERT #tmp_원천세기공제(수금사원, 기지급공제액, 원천세기공제액)
	     select	수금사원
	     		,ISNULL(SUM(ISNULL(지급액,0) - ISNULL(공제액,0)),0) AS 기지급공제액 
	     		,ISNULL(FLOOR(SUM(ISNULL(지급액,0) - ISNULL(공제액,0))*1.0*3/1000)*10 + FLOOR(SUM(ISNULL(지급액,0) - ISNULL(공제액,0))*1.0*3/10000)*10,0) AS 원천세기공제액
         from	Pay_수수료_예외처리2 (nolock)
	     where	업적년월 = @업적년월
		 AND	본부코드 = @본부코드
	     and	과표여부 = 'Y' 
	     and	원천세공제여부 = 'Y'
	     group by 수금사원
	END
    ELSE
    BEGIN
         --2.[2020.02월 ~ ] 업적부터 사용되는 로직(원 단위 절사)
         INSERT #tmp_원천세기공제(수금사원, 기지급공제액, 원천세기공제액)
         SELECT 수금사원
		       ,ISNULL(SUM(ISNULL(지급액,0) - ISNULL(공제액,0)),0) AS 기지급공제액 
		       ,ISNULL(ROUND((SUM(ISNULL(지급액,0) - ISNULL(공제액,0))*1.0*3/1000)*10,-1,1) + ROUND((SUM(ISNULL(지급액,0) - ISNULL(공제액,0))*1.0*3/10000)*10,-1,1),0) as 원천세기공제액  
           FROM Pay_수수료_예외처리2 (NOLOCK)
          WHERE 업적년월 = @업적년월
		    AND	본부코드 = @본부코드
            AND 과표여부 = 'Y' 
            AND 원천세공제여부 = 'Y'			
          GROUP BY 수금사원
    END
   -----------------------------------------------------------------------------------------//끝

	update	a 
	set		원천세기공제 = b.원천세기공제액 
			,기지급공제 = b.기지급공제액 
	from	#수수료집계 as a 
			inner join 
			#tmp_원천세기공제 as b 
			on a.사원코드 = b.수금사원

	update	a
	set		당월세후공제 = isnull(b.당월세후공제,0)
			,당월세후추가금액 = isnull(b.세후추가지급,0)
	from	#수수료집계 as a
			inner join
			(SELECT	수금사원, SUM(ABS(ISNULL(지급액,0))) AS 세후추가지급, SUM(ABS(ISNULL(공제액,0))) AS 당월세후공제 
			   from Pay_수수료_예외처리2 (nolock) 
			  where 업적년월 = @업적년월
			    AND	본부코드 = @본부코드
			    and 과표여부 = 'N' 
				and 원천세공제여부 = 'N' 
			  group by 수금사원) as b on a.사원코드 = b.수금사원


	update #수수료집계 set 기타지급세후 = 당월세후추가금액 - ABS(당월세후공제);

	update #수수료집계	set 비과표금액 = 비과표금액 + 세후미환수금액;
	update #수수료집계	set 세후지급액 = (case when 세전지급액 < 0 
	                                           then 0
											   else 세전지급액-소득세-주민세+원천세기공제 
										       end)

	update #수수료집계	set 실지급액 = 세후지급액 + 당월세후추가금액 - ABS(당월세후공제) - ABS(기지급공제);
	update #수수료집계	set 실지급액 = (convert(bigint,실지급액)/10) * 10;


   /*******************************************************************************************************
                                 지급수수료 결과 저장 (시작)
   ********************************************************************************************************/	
	--1.자료삭제
	DELETE FROM 수수료집계_사원 WHERE 업적년월 = @업적년월 AND 본부코드 = @본부코드;
	
	-- 명세서 : 세후지급액 = 기타지급세후
	insert into 수수료집계_사원
	      (업적년월 ,사원코드 ,본부코드 ,지사코드 ,지점코드 ,센터코드 ,팀코드 ,지급구분 ,신계약건수 ,신계약보험료 ,유지계약건수 ,유지계약보험료
          ,해약건수 ,지급수수료 ,환수수수료 ,기타지급공제세전건수 ,기타지급세전 ,기타공제세전 ,기타지급세전물품 ,세전지급액 
          ,소득세, 주민세 ,세후지급액 ,기타지급공제세후건수 ,기타공제세후 ,기타지급세후 ,지급보류액 ,보류지급액 ,실지급액
		  ,전월미환수잔액 ,당월환수금액 ,당월미환수잔액 ,등록자 ,시스템일자)
	select @업적년월
	      ,사원코드
		  ,@본부코드  --※본부코드 고정
		  ,지사코드 ,지점코드 ,센터코드, 팀코드 
		  ,지급구분
		  ,신계약건수 ,신계약보험료 ,유지계약건수 ,유지계약보험료 ,해약건수 ,지급수수료
		  ,환수수수료 ,기타지급공제세전건수
		  ,과표금액     --기타지급세전,
		  ,원천세기공제 -- 기타공제세전,
		  ,기지급공제   --기타지급세전물품, 
		  ,세전지급액 ,소득세 ,주민세 ,세후지급액 ,기타지급공제세후건수
		  ,비과표금액 --기타공제세후, 		
		  ,기타지급세후 ,지급보류액 ,보류지급액 ,실지급액 ,전월미환수잔액 ,당월발생차감환수 ,당월발생미환수
		  ,@등록자, GETDATE()
	from  #수수료집계
   /*******************************************************************************************************
                                 지급수수료 결과 저장 (끝)
   ********************************************************************************************************/
   		
	DROP TABLE #수수료집계;
	DROP TABLE #tmp_원천세기공제;
	DROP TABLE #임시_수수료상세_사원;
	DROP TABLE #수수료상세_임시2;
END
