/*
[월말월초집중계약]
* 당월 총 보험료 (50)만원 이상자 중 생보 말일기준 직전 (5)일계약, 손보 말일기준 직전 (5)일 , 해당월초(5)일 계약 기준

* 보종코드 분류
  - 보장 : 생보장, 생정, 손보장, 손재
  - 저축 : 생변연, 생연, 생연저, 생변저, 생저, 손연, 손저
  - 종신 : 생종, 생 CI, 생변종
*/
/*
-- drop table 리스크_월말월초집중계약
create table 리스크_월말월초집중계약(
업적년월         varchar(6) not null,
사원코드         varchar(10) not null,
신계약건수       int default 0,
신계약보험료     numeric(18,0) default 0,

생보건수         int default 0,
생보보험료       numeric(18,0) default 0,
손보건수         int default 0,
손보보험료       numeric(18,0) default 0,
총건수           int default 0,
총보험료         numeric(18,0) default 0,
등록사원코드     varchar(10) not null,
등록일자         datetime not null default getdate(),
primary key(업적년월, 사원코드)
)
*/

-- P_리스크_월말월초집중계약_생성 '202001','admin'
/*
truncate table 리스크_월말월초집중계약

P_리스크_월말월초집중계약_생성 '201911','admin'
P_리스크_월말월초집중계약_생성 '201912','admin'
P_리스크_월말월초집중계약_생성 '202001','admin'
P_리스크_월말월초집중계약_생성 '202002','admin'

select * from 리스크_월말월초집중계약
*/
CREATE proc [dbo].[P_리스크_월말월초집중계약_생성]
@업적년월          varchar(6)  = '', 
@등록사원코드      varchar(10) = ''
as
 set nocount on;
 
 -- drop table #tmp_집중계약
create table #tmp_집중계약( 
사원코드         varchar(10) not null,
구분             varchar(20) null,
보험사코드       varchar(10) null,
보종코드         varchar(20) null,
신계약건수       int default 0,
신계약보험료     numeric(18,0) default 0,
생보건수         int default 0,
생보보험료       numeric(18,0) default 0,
손보건수         int default 0,
손보보험료       numeric(18,0) default 0,
총건수           int default 0,
총보험료         numeric(18,0) default 0 
)

 declare 
   @시작일자  varchar(8) ,
   @종료일자  varchar(8) ,
   @익월초일자 varchar(8)

	-- 당월말일자  
	SELECT @종료일자 = convert(varchar(8),DATEADD(s,-1,DATEADD(mm, DATEDIFF(m,0,@업적년월+'01')+1,0)),112)
	-- 당월 -5말일 
	SELECT  @시작일자 = convert(varchar(8),dateadd(d,-5, DATEADD(s,-1,DATEADD(mm, DATEDIFF(m,0,@업적년월+'01')+1,0))),112)
    -- 당월 +5말일 
	SELECT  @익월초일자 = convert(varchar(8),dateadd(d,5, DATEADD(s,-1,DATEADD(mm, DATEDIFF(m,0,@업적년월+'01')+1,0))),112)

-- 1.당월 신계약
 insert into #tmp_집중계약(사원코드, 구분, 신계약건수, 신계약보험료)
 select 수금사원코드,'신계약' 구분,
        count(*) as 신계약건수, sum(원보험료 ) as 신계약보험료 
   from 계약마스터_통계V a 
  --inner join F_ORG_TopDown('0000000000') b on a.수금_직상점포 = b.점포코드 
  where left(계약일자,6) =   @업적년월  --'201912'  
    and a.수금사원코드 <> ''
	and a.계약상태 not in ('C02','C04') -- 청약철회, 반송 제외.
   group by 수금사원코드 
    

-- 2.생보자료 월말건 추출
 insert into #tmp_집중계약(사원코드, 구분, 보험사코드, 보종코드, 생보건수, 생보보험료)
 select 수금사원코드, '집중' 구분, 보험사코드, 보종코드,
        count(*) as 생보건수, sum(원보험료 ) as 생보보험료 
   from 계약마스터_통계V a  
  where 계약일자 between @시작일자 and @종료일자 -- '20191226' and '20191231' 
    --and 원보험료 >= 500000
	and a.보종코드 in ('생보장', '생정', '손보장', '손재',
	                   '생변연', '생연', '생연저', '생변저', '생저', '손연', '손저',
					   '생종', '생CI', '생변종')
    and 보험사구분 = 'L'
	 and a.수금사원코드 <> ''
	 and a.계약상태 not in ('C02','C04') -- 청약철회, 반송 제외.
	group by 수금사원코드 ,보험사코드, 보종코드
	--having sum(원보험료 ) > 500000

	
-- 3. 손보자료 월말건 추출 ( 당월초 ~5일 )
 insert into #tmp_집중계약(사원코드,구분, 보험사코드, 보종코드, 손보건수, 손보보험료)
 select 수금사원코드, '집중' 구분, 보험사코드, 보종코드, 
        count(*) as 손보건수, sum(원보험료 ) as 손보보험료 
   from 계약마스터_통계V a  
  where 계약일자 between  @업적년월+'01' and @업적년월+'05'  --'20191226' and '20200105'
   -- and 원보험료 >= 500000
	and a.보종코드 in ('생보장', '생정', '손보장', '손재',
	                   '생변연', '생연', '생연저', '생변저', '생저', '손연', '손저',
					   '생종', '생CI', '생변종')
    and 보험사구분 = 'N'
	 and a.수금사원코드 <> ''
	 and a.계약상태 not in ('C02','C04') -- 청약철회, 반송 제외.
	group by 수금사원코드, 보험사코드, 보종코드 
	---having sum(원보험료 ) > 500000

-- 3.1 손보자료 월말건 추출 ( 말일 5일전 ~ 당월말)
 insert into #tmp_집중계약(사원코드,구분, 보험사코드, 보종코드, 손보건수, 손보보험료)
 select 수금사원코드, '집중' 구분, 보험사코드, 보종코드, 
        count(*) as 손보건수, sum(원보험료 ) as 손보보험료 
   from 계약마스터_통계V a  
  where 계약일자 between  @시작일자 and @종료일자 
   -- and 원보험료 >= 500000
	and a.보종코드 in ('생보장', '생정', '손보장', '손재',
	                   '생변연', '생연', '생연저', '생변저', '생저', '손연', '손저',
					   '생종', '생CI', '생변종')
    and 보험사구분 = 'N'
	 and a.수금사원코드 <> ''
	 and a.계약상태 not in ('C02','C04') -- 청약철회, 반송 제외.
	group by 수금사원코드, 보험사코드, 보종코드 
	--having sum(원보험료 ) > 500000 
	
    select 사원코드, sum(생보보험료) + sum(손보보험료) as 총보험료
      into #tmp_총보험료
      from #tmp_집중계약 a
	 group by 사원코드 

    update a set 총보험료 = b.총보험료 
      from #tmp_집중계약 a
     inner join #tmp_총보험료 b on a.사원코드 = b.사원코드  

-- drop table #tmp_결과	
  select 사원코드, 구분, 보험사코드, 보종코드, sum(신계약건수) 신계약건수,sum(신계약보험료) 신계약보험료,
         sum(생보건수) 생보건수, sum(생보보험료) 생보보험료,
		 sum(손보건수) 손보건수, sum(손보보험료) 손보보험료
  into #tmp_결과
  from #tmp_집중계약
  where 총보험료 > 500000  -- 합이 50만이상되는 사람만 대상...
  group by 사원코드 ,구분, 보험사코드, 보종코드 


  delete 리스크_월말월초집중계약 where 업적년월 = @업적년월

  insert into 리스크_월말월초집중계약(업적년월, 구분, 사원코드, 보험사코드, 보종코드, 신계약건수, 신계약보험료, 
                                      생보건수, 생보보험료, 손보건수, 손보보험료, 총건수, 총보험료 , 등록사원코드) 
  select @업적년월, 구분, 사원코드, 보험사코드, 보종코드, 신계약건수, 신계약보험료 
         --,case when 신계약건수 > 0 then ((생보건수+손보건수)*1.0 / 신계약건수*1.0)*100.0 else 0 end
         --,case when 신계약보험료 > 0 then ((생보보험료+손보보험료) / 신계약보험료)*100.0 else 0 end
         ,생보건수, 생보보험료, 손보건수, 손보보험료  
         ,생보건수+손보건수 , 생보보험료+손보보험료 ,@등록사원코드 
  from #tmp_결과
  where 구분 ='집중' and ( 생보건수 > 0 or 손보건수 > 0 )

  insert into 리스크_월말월초집중계약(업적년월, 구분, 사원코드, 보험사코드, 보종코드, 신계약건수, 신계약보험료, 
                                      생보건수, 생보보험료, 손보건수, 손보보험료, 총건수, 총보험료 , 등록사원코드) 
  select @업적년월, 구분, 사원코드, '1' 보험사코드, '1' 보종코드, 신계약건수, 신계약보험료 
         --,case when 신계약건수 > 0 then ((생보건수+손보건수)*1.0 / 신계약건수*1.0)*100.0 else 0 end
         --,case when 신계약보험료 > 0 then ((생보보험료+손보보험료) / 신계약보험료)*100.0 else 0 end
         ,생보건수, 생보보험료, 손보건수, 손보보험료  
         ,생보건수+손보건수 , 생보보험료+손보보험료 ,@등록사원코드 
    from #tmp_결과 a
   where 사원코드 in (select distinct 사원코드 from #tmp_결과  where 구분 ='집중' and ( 생보건수 > 0 or 손보건수 > 0 ))
     and 구분 ='신계약'  

  
   -- drop table #tmp_임시결과
	select  
		    A.사원코드 
			, convert(numeric(6,1),0) 전전월건수비율
			, convert(numeric(6,1),0) 전전월보험료비율
			, convert(numeric(6,1),0) 전월건수비율 
			, convert(numeric(6,1),0) 전월보험료비율 
			, convert(numeric(6,1),0) 건수비율
			, convert(numeric(6,1),0) 보험료비율
			, convert(int,0) 신계약건수
			, convert(numeric(18,0),0) 신계약보험료
			, sum(A.생보건수  )  생보건수
			, sum(A.생보보험료)  생보보험료
			, sum(A.손보건수  )  손보건수
			, sum(A.손보보험료)  손보보험료
			, sum(A.총건수	  )  총건수
			, sum(A.총보험료  )  총보험료 
	 into #tmp_임시결과
     from 리스크_월말월초집중계약 AS A(nolock)		  
	where a.업적년월 =   @업적년월 
	group by   A.사원코드 

	 -- 신계약 및 비율 셋팅
	 update b set --신계약건수 = b.신계약건수 , 신계약보험료 = b.신계약보험료 
	          건수비율   = case when b.신계약건수 > 0 then ((a.총건수)*1.0 / b.신계약건수*1.0)*100.0 else 0 end
            , 보험료비율 = case when b.신계약보험료 > 0 then ((a.총보험료) / b.신계약보험료)*100.0 else 0 end
	   from #tmp_임시결과 a
	   inner join 리스크_월말월초집중계약 b(nolock) on a.사원코드 = b.사원코드 and b.업적년월 = @업적년월 and b.구분 ='신계약'

	   -- select * from 리스크_월말월초집중계약 where 업적년월 ='202011' and 사원코드 ='M000139'


 --  select * from 리스크_월말월초집중계약