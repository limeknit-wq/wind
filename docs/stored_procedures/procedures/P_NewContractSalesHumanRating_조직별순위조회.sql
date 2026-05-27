
  /*
  DESC : 조직별 마감 순위...
  IC,Kim  2019.04.17
  */

-- P_NewContractSalesHumanRating_조직별순위조회 '201906', '2', '','0000000001','팀'   
CREATE proc [dbo].[P_NewContractSalesHumanRating_조직별순위조회]
 @업적년월    varchar(6)='', 
 @순위조건    varchar(10)='',   -- 1: MC , 2: 월납, 3 : 건수 
 @생손보      varchar(10)='',   -- '': 전체, L : 생보, N : 손보
 @점포코드    varchar(10)='',
 @조직단위    varchar(10)=''    -- 팀, 지점
 as
  set nocount on;

  declare @접수상태      varchar(20) = '정산'
         ,@이전업적년월  VARCHAR(6) = '';

  SELECT @이전업적년월 = CONVERT(VARCHAR(6),DATEADD(DD,-1,@업적년월+'01'),112);
  
 create table #tmp_조직별마감결과(
  본부명      varchar(80) ,
  지점명      varchar(80) ,
  지점코드    varchar(10) ,
  팀명        varchar(80) ,
  팀코드      varchar(10) ,
  
  직상점포    varchar(10) ,
  소속장      varchar(80) ,
  건수        float default 0,
  메트MC      float default 0,
  신인C       float default 0,
  MC          float default 0,  --메트MC+신인C
  전월MC      float default 0,
  월납        float default 0,
  비월납      float default 0,
  일시납	  float default 0,
 )

  --업적년월 자료 임시 저장
  ---------------------------------------------------------------//시작
  --1.업적년월 자료 저장
  select 사원코드
        ,sum(a.계약건수) AS 계약건수
		,SUM(CASE WHEN A.보험사코드 =  'ISR112' THEN MC  ELSE 0 END) AS 메트MC
		,SUM(CASE WHEN (A.보험사코드 <> 'ISR112' AND C.STR_RELATION2 = 'L') THEN MC  ELSE 0 END) AS 신인C  -- 타생손보.
        ,SUM(MC)         AS MC      --전체MC(메트MC + 신인C)
		,sum(a.월납P)    AS 월납P
		,sum(a.비월납)   AS 비월납
		,sum(a.환수성적) AS 환수성적
		,sum(a.일시납)   AS 일시납
		,CONVERT(FLOAT,0) AS 전월MC
   into #tmp_조직별마감순위
   from 계약_랭킹성적재마감 a(nolock) 
        inner join sy_hrcode c(nolock) on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.STR_RELATION2 like @생손보+'%' -- 'L' -- 생보만.  --and c.yn_use = 'T' --
   where a.산출년월 =   @업적년월 
   group by a.사원코드 

  --2.전월 자료 저장
  select 사원코드
  		,SUM(CASE WHEN A.보험사코드 =  'ISR112' THEN MC  ELSE 0 END) AS 메트MC
		,SUM(CASE WHEN (A.보험사코드 <> 'ISR112' AND C.STR_RELATION2 = 'L') THEN MC  ELSE 0 END) AS 신인C  -- 타생손보.
        ,SUM(MC) AS MC  --전체MC(메트MC + 신인C)
   into #tmp_전월MC
   from 계약_랭킹성적재마감 a(nolock) 
        inner join sy_hrcode c(nolock) on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.STR_RELATION2 like @생손보+'%' -- 'L' -- 생보만.  --and c.yn_use = 'T' --
   where a.산출년월 = @이전업적년월
   group by a.사원코드 

   --3.전월MC 설정
   update a 
      set 전월MC = b.MC   --전체MC(메트MC + 신인C)
     from #tmp_조직별마감순위 a
          inner join #tmp_전월MC b on a.사원코드 = b.사원코드

   DROP TABLE #tmp_전월MC;
  ---------------------------------------------------------------//끝
     
   
  --조직별 SUM 처리
  ---------------------------------------------------------------//시작
  if @조직단위 = '팀' begin
	 insert into #tmp_조직별마감결과 (본부명, 지점명,지점코드, 팀명,팀코드,직상점포,  건수, MC, 전월MC, 월납, 비월납, 일시납, 메트MC, 신인C)
	 select hu.본부명, hu.지점명,hu.지점, hu.팀명, hu.팀 , hu.팀, 
	 	    sum(a.계약건수), sum(a.MC), sum(a.전월MC) , sum(a.월납P), sum(a.비월납), sum(a.일시납), sum(a.메트MC), sum(a.신인C)
	   from #tmp_조직별마감순위 a
			inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
			inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드
	  --where (a.월납P+a.비월납+a.일시납) > 0 
	  group by hu.본부명, hu.지점명,hu.지점, hu.팀명, hu.팀

			 
	 update a set 소속장 =  hu.사원명 
	   from #tmp_조직별마감결과 a
	        left outer join 점포_수수료지사장이력 b on a.팀코드 = b.점포코드
			              and  b.종료년월 = (select max(종료년월) from 점포_수수료지사장이력 (NOLOCK) where 점포코드 = b.점포코드)
             left outer join 사원마스터 hu (NOLOCK) on b.사원코드 = hu.사원코드 
  end
  else if @조직단위 = '지점' begin
	  insert into #tmp_조직별마감결과 (본부명, 지점명,지점코드, 직상점포, 건수, MC, 전월MC, 월납, 비월납, 일시납, 메트MC, 신인C)
	  select hu.본부명, hu.지점명, hu.지점, hu.지점,  
		     sum(a.계약건수), sum(a.MC), sum(a.전월MC) , sum(a.월납P), sum(a.비월납), sum(a.일시납), sum(a.메트MC), sum(a.신인C)
	    from #tmp_조직별마감순위 a
			 inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
			 inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드
	    --where (월납+비월납+일시납) > 0 
		group by  hu.본부명, hu.지점명 ,hu.지점 
			
		update a set 소속장 =  hu.사원명 
		  from #tmp_조직별마감결과 a
		       left outer join 점포_수수료지사장이력 b on a.지점코드 = b.점포코드
				                and  b.종료년월 = (select max(종료년월) from 점포_수수료지사장이력 (NOLOCK) where 점포코드 = b.점포코드)
               left outer join 사원마스터 hu (NOLOCK) on b.사원코드 = hu.사원코드 
   end
   ---------------------------------------------------------------//끝

   -- 1: MC , 2: 월납, 3 : 건수, 4:MC+신인C
   if (@순위조건 = '1' )
       select  a.*, (a.MC - a.전월MC) as 전월대비
	    from #tmp_조직별마감결과 a 
		inner join F_ORG_TopDown(@점포코드) OG on a.직상점포 = OG.점포코드
		--where (월납+비월납+일시납) > 0 
		order by a.메트MC desc

	 if (@순위조건 = '2' )
       select a.*, (a.MC - a.전월MC) as 전월대비
	    from #tmp_조직별마감결과 a 
		inner join F_ORG_TopDown(@점포코드) OG on a.직상점포 = OG.점포코드
		--where (월납+비월납+일시납) > 0 
		order by a.월납 desc

	 if (@순위조건 = '3' )
       select a.*, (a.MC - a.전월MC) as 전월대비
	    from #tmp_조직별마감결과 a 
		inner join F_ORG_TopDown(@점포코드) OG on a.직상점포 = OG.점포코드
		--where (월납+비월납+일시납) > 0 
		order by a.건수 desc

   if (@순위조건 = '4' )
       select  a.*, (a.MC - a.전월MC) as 전월대비
	    from #tmp_조직별마감결과 a 
		     inner join F_ORG_TopDown(@점포코드) OG on a.직상점포 = OG.점포코드		
		order by a.MC  desc
