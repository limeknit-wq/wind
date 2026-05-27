
-- select * from Pay_수수료적립
-- exec P_수수료집계_사원2 '201801', '0000000007', 'ADMIN'   --코인스
-- 전략파트 지사장 제외 20180426
CREATE procedure [dbo].[P_수수료집계_사원2]
  @업적년월	 varchar(10) = '',
  @점포코드	 varchar(20) = '',
  @등록자    varchar(15) = ''
as

set nocount on

DECLARE @업적월말일 VARCHAR(8) = ''


SET @업적월말일 = CONVERT(NVARCHAR, DATEADD(MM,   1, CONVERT(DATETIME, @업적년월 + '01')), 112);
SET @업적월말일 = CONVERT(NVARCHAR, DATEADD(DD,   -1, CONVERT(DATETIME, @업적월말일)), 112);



CREATE TABLE #수수료집계(
	업적년월		varchar(10) NOT NULL,
	사원코드		varchar(15) NOT NULL,
	본부코드		varchar(15) NULL,
	지사코드		varchar(15) NULL,
	지점코드		varchar(15) NULL,
	팀코드			varchar(15) NULL,
	지급구분		varchar(20) NOT NULL,
	신계약건수		int NULL,
	신계약보험료	numeric(18, 0) NULL default 0,
	유지계약건수	int NULL default 0,
	유지계약보험료	numeric(18, 0) NULL default 0,
	해약건수		int NULL default 0,
	지급수수료		numeric(18, 0) NULL default 0,
	환수수수료		numeric(18, 0) NULL default 0,
	
	과표건수        int NULL default 0,
	과표금액        numeric(18, 0) NULL default 0,            
	비과표건수      int NULL default 0,
	비과표금액      numeric(18, 0) NULL default 0,
	원천세기공제    numeric(18, 0) NULL default 0,
	기지급공제      numeric(18, 0) NULL default 0,

	기타지급공제세전건수 numeric(18, 0) NULL default 0,
	기타지급세전	numeric(18, 0) NULL default 0,
	기타공제세전	numeric(18, 0) NULL default 0,
    기타지급세전물품 numeric(18, 0) NULL default 0,
	세전지급액		numeric(18, 0) NULL default 0,
	소득세			numeric(18, 0) NULL default 0,
	주민세			numeric(18, 0) NULL default 0,
	부가세			numeric(18, 0) NULL default 0,
	세후지급액		numeric(18, 0) NULL default 0,
	기타지급공제세후건수 numeric(18, 0) NULL default 0,
	기타지급세후	numeric(18, 0) NULL default 0,
	기타공제세후	numeric(18, 0) NULL default 0,
	지급보류액		numeric(18, 0) NULL default 0,
	보류지급액		numeric(18, 0) NULL default 0,
	실지급액		numeric(18, 0) NULL default 0,
	전월미환수잔액	numeric(18, 0) NULL default 0,
	당월환수금액	numeric(18, 0) NULL default 0,
	당월미환수잔액	numeric(18, 0) NULL default 0,
	등록자			varchar(15) NULL,
	비고			varchar(100) NULL,
	시스템일자		datetime NULL default getdate(),
    primary key (업적년월,사원코드,지급구분)
) 


--###########################################
-- 지사장 리스트
select	a.사원코드
into	#지사장
from	사원마스터V a (nolock)
		inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
		inner join F_ORG_TopDown(@점포코드) as c
				on b.직상점포코드 = c.점포코드 and c.본부 <> '0000000007'	-- 전략파트 지사장 제외
		inner join 점포_수수료지사장이력 d (nolock) 
						on c.지사 = d.점포코드 
						and @업적년월 between d.시작년월 and d.종료년월
						and b.사원코드 = d.사원코드
where	a.직책코드 = 'C00'
--and		isnull(a.수수료지사장여부,'F') = 'T'

--###########################################

select A.업적년월, A.사원코드, B.본부 AS 본부코드, B.지사 AS 지사코드, B.지점 AS 지점코드, B.팀 AS 팀코드, A.지급구분,
       isnull(case  when A.수수료명 in ('지급수수료','초회수수료','유지수수료','모집유지수수료','',
	                                    '성과수수료_관리자','유지수수료_관리자','오버라이드_관리자',
									    '조직육성수수료_관리자','기타수수료') 
						 and 지급구분 = '지급'															
					then sum(지급액) 
					else 0 
					end, 0)											as 지급수수료,

       isnull(case  when 지급구분 = '과표' AND 수수료명 <> '분담금'		
					then sum(지급액) 
					else 0 
					end, 0)											as 과표금액, 

       isnull(case  when 지급구분 = '환수'		    
					then sum(지급액) 
					else 0 
					end, 0)											as 환수수수료,

       isnull(case  when 지급구분 = '비과표'		
					then sum(지급액) 
					else 0 
					end, 0)											as 비과표금액

  into #수수료상세_임시       
  from 수수료상세_사원 A (NOLOCK)
		inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
		inner join F_ORG_TopDown(@점포코드) as c
				on b.직상점포코드 = c.점포코드
 where A.업적년월 = @업적년월
   --and 본부코드 = @본부코드
 group by A.업적년월, A.사원코드, B.본부, B.지사, B.지점, B.팀, A.지급구분, A.수수료명  


insert #수수료집계
       (업적년월,사원코드,지급구분, 
	    지급수수료, 환수수수료, 과표금액,비과표금액, 본부코드, 지사코드, 지점코드, 팀코드)
select 업적년월,사원코드,'지급',
        SUM(지급수수료), SUM(환수수수료), SUM(과표금액), sum(비과표금액)
		, 본부코드, 지사코드, 지점코드, 팀코드
  from #수수료상세_임시
 group by  업적년월,사원코드, 본부코드, 지사코드, 지점코드, 팀코드

 --업적없는 사원도 끌고오기
 if (@업적년월 > '201803')
 begin
     insert #수수료집계
       (업적년월,사원코드,지급구분, 지급수수료, 환수수수료, 과표금액, 비과표금액, 본부코드, 지사코드, 지점코드, 팀코드)
	 select @업적년월,a.사원코드,'지급', 
			convert(numeric(18,0),0) 지급수수료, 
			convert(numeric(18,0),0) 환수수수료, 
			convert(numeric(18,0),0) 과표금액,
			convert(numeric(18,0),0) 비과표금액
			, a.본부, a.지사, a.지점, a.팀
	 from 사원마스터_시점별V a
			left outer join #수수료집계 b on a.사원코드 = b.사원코드 
										 and a.본부  = b.본부코드 
										 and isnull(a.지사,'') = isnull(b.지사코드,'') 
										 and isnull(a.지점,'') = isnull(b.지점코드,'') 
										 and isnull(a.팀,'') = isnull(b.팀코드,'')
			inner join F_ORG_TopDown(@점포코드) as c
					on a.직상점포코드 = c.점포코드 and c.본부 <> '0000000007'
	 where b.사원코드 is null
	 and @업적년월 between a.시작년월 and a.종료년월
	 and a.본부 <> '0000000008'										-- 환산방식 제외
	 and not (a.본부 = '0000000006' and a.지사 = '0000000017')
 end

select A.*, 
       space(10) 본사코드, 
       space(10) as 본부장코드,     space(10) as 단장코드,     space(10) as 지점장코드,     space(10) as 팀장코드,
       space(10) as 본부장입사일자, space(10) as 단장입사일자, space(10) as 지점장입사일자, space(10) as 팀장입사일자,       
       (isnull(수수료합계,0))*0.96 as 수수료계,
       convert(numeric(18,0),0) 본부장지급액, 
       convert(numeric(18,0),0) 단장지급액, 
       convert(numeric(18,0),0) 지점장지급액, 
       convert(numeric(18,0),0) 팀장지급액, 
       convert(numeric(18,0),0) FC지급액
  into #증번별수수료 
  from Pay_증권번호별수수료V A (NOLOCK)
		inner join 사원마스터_시점별V b (nolock) on a.FP코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
		inner join F_ORG_TopDown(@점포코드) as c
				on b.직상점포코드 = c.점포코드
 where 업적년월 = @업적년월
   --and 본부코드 = @본부코드



update a 
   set a.신계약건수		= isnull((select COUNT(*) from #증번별수수료
                                   where FP코드 = a.사원코드 and 계약일자 like @업적년월+'%'),0),
       a.신계약보험료	= isnull((select SUM(보험료) from #증번별수수료
                                   where FP코드 = a.사원코드 and 계약일자 like @업적년월+'%'),0),
/*                            
       a.유지계약건수	= isnull((select COUNT(*) from #수수료상세 
                            where 사원코드 = a.사원코드 and 본부코드 = a.본부코드 and 지사코드 = a.지사코드
                              and 지점코드 = a.지점코드 and 팀코드   = a.팀코드   and 회차 > 1 and 수수료명 = '유지수수료_사원'),0),
       a.유지계약월부금	= isnull((select SUM(월부금) from #수수료상세 
                            where 사원코드 = a.사원코드 and 본부코드 = a.본부코드 and 지사코드 = a.지사코드
                              and 지점코드 = a.지점코드 and 팀코드   = a.팀코드   and 회차 > 1 and 수수료명 = '유지수수료_사원'),0),
       a.해약건수	    = isnull((select count(*) from #수수료상세 
                            where 사원코드 = a.사원코드 and 본부코드 = a.본부코드 and 지사코드 = a.지사코드
                              and 지점코드 = a.지점코드 and 팀코드   = a.팀코드   and 지급구분 = '환수' 
                              and 수수료명 in ('모집수수료_사원','유지수수료_사원')),0), 
  
       a.기타지급공제세전건수
                        = isnull((select count(*) from 수수료상세 
                                   where 업적년월 = @업적년월 and 사원코드 = a.사원코드 and 수수료명 in ('기타공제세전','기타지급세전')),0),      
       a.기타지급공제세후건수 
                        = isnull((select count(*) from 수수료상세 
                                   where 업적년월 = @업적년월 and 사원코드 = a.사원코드 and 수수료명 in ('기타공제세후','기타지급세후')),0),
*/				   
								   
       a.세전지급액     = (a.지급수수료 + a.과표금액 - ABS(a.환수수수료)),
       a.전월미환수잔액 = isnull((select top 1 당일금액 from Pay_미환수마스터 b(nolock) 
								   where b.사원코드 = a.사원코드 
									 and b.미환수일자 < @업적월말일
								   order by b.미환수일자 desc),0)
  from #수수료집계 a

  update a 
  set a.세전지급액 = a.세전지급액 + a.전월미환수잔액
  from #수수료집계 a
  where a.사원코드 NOT IN (select 사원코드 from #지사장)	--지사장제외
  
-- 실제 집계파일 -------------------------------------------------------------------------------------------------------------------
/*
update a set a.본부코드 = b.본부, a.지사코드 = b.지사, a.지점코드 = b.지점, a.팀코드 = b.팀
  from #수수료집계 a
  inner join 사원마스터_시점별V b on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
*/

-- delete Pay_수수료적립 where 적립일자 = @업적년월  --원본 소스
-- 적립금 계산
delete a 
from Pay_수수료적립 a
	inner join 사원마스터_시점별V b (nolock) on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
	inner join F_ORG_TopDown(@점포코드) as c
					on b.직상점포코드 = c.점포코드
where a.적립일자 = @업적월말일 


insert Pay_수수료적립
       (적립일자, 사원코드, 적립구분, 세전지급총액, 적립대상금액, 금액, 재지급일, 비고, 등록사원코드,등록일자,수정사원코드,수정일자)
select @업적월말일, a.사원코드, '적립', a.지급수수료, a.지급수수료, a.지급수수료*(case when isnull(b.적립율,0) = 0 then 0 else convert(numeric(18,0),b.적립율)/100 end ) , '', '세전 '+convert(varchar(10),b.적립율)+'% 적립', @등록자,getdate(), @등록자,getdate()
  from #수수료집계 a
  inner join (select 사원코드, max(isnull(적립율,0)) 적립율 from 지급_유지규정_표준_사원 where @업적년월 between left(시작일자,6) and left(종료일자,6) group by 사원코드) b on a.사원코드 = b.사원코드
 where a.지급수수료 > 0
   and a.지사코드 <> '0000000015'		-- 인큐-라이프앤라이프 select * from 점포마스터V where 점포코드 = '0000000015'
   and isnull(b.적립율,0) > 0


update #수수료집계 
   set 지급보류액 = isnull((select 금액 from Pay_수수료적립 where 사원코드 = #수수료집계.사원코드 and 적립일자 = @업적월말일 and 적립구분 = '적립'),0)
 where exists (select 'x' from Pay_수수료적립(nolock) where 사원코드 = #수수료집계.사원코드 and 적립일자 = @업적월말일) 
   and 지사코드 <> '0000000015'

/*
-- 이교연부장 
-- update #수수료집계  set 세전지급액 = 세전지급액 - 지급보류액 where 지사코드 = '00118'
*/

update #수수료집계 
   set 소득세=FLOOR((세전지급액)*1.0*3/1000)*10, 
	   주민세=FLOOR((세전지급액)*1.0*3/10000)*10

update #수수료집계 set 소득세=0, 주민세=0  where 소득세 < 1000
 
   -- 원천세 기공제
   select 수금사원,isnull(FLOOR(sum(지급액-공제액)*1.0*3/1000)*10 + FLOOR(sum(지급액-공제액)*1.0*3/10000)*10,0) 원천세기공제액
      into #tmp_원천세기공제
      from Pay_예외처리_수입V
	 where 업적년월 = @업적년월
	   --and 본부코드 = @본부코드
	   and 과표여부 ='Y' 
	   and 원천세공제여부 ='Y' --and 수금사원 ='131236'
   group by 수금사원
 
   update a set 원천세기공제 = b.원천세기공제액
     from #수수료집계 a, #tmp_원천세기공제 b
     where a.사원코드 = b.수금사원
   
   -- 기지급공제
    select 수금사원, isnull(sum(지급액 - 공제액),0) 기지급공제액 
	  into #tmp_기지급공제
	 from Pay_예외처리_수입V 
	where 업적년월 = @업적년월 
	  --and 본부코드 = @본부코드
	  and 과표여부 ='Y' 
	  and 기지급공제여부 ='Y' -- and 수금사원 ='131236'
	group by 수금사원

    update a set 기지급공제 = b.기지급공제액
     from #수수료집계 a, #tmp_기지급공제 b
     where a.사원코드 = b.수금사원
   -- 세후공제 (과표 = N)


update #수수료집계	set 세후지급액	= 세전지급액-소득세-주민세+원천세기공제

update #수수료집계	set 세후지급액	= 세후지급액-지급보류액 where 지사코드 not in ('0000000015')		--'00008')--,'00118')

update #수수료집계	set 실지급액	= 세후지급액- 기지급공제 + 비과표금액

-- 미환수 처리 ------------------------------------------------------------------------------------------------------------------------------
--delete 미환수마스터 where 미환수일자 = @업적년월  --원본소스
delete a 
from Pay_미환수마스터 a
	inner join 사원마스터_시점별V b on a.사원코드 = b.사원코드 and @업적년월 between b.시작년월 and b.종료년월
	inner join F_ORG_TopDown(@점포코드) c on b.직상점포코드 = c.점포코드
 where a.미환수일자 = @업적월말일
   and a.사원코드 NOT IN (select 사원코드 from #지사장)	--지사장제외
  
   --and b.본부코드 = @본부코드


select @업적년월 지급일자, 사원코드, 전월미환수잔액, 실지급액-전월미환수잔액 as 환수금액, 실지급액, '' 비고, @등록자 등록자, GETDATE() 시스템일자
  into #결과
  from #수수료집계
 where 실지급액 < 0  
union
select @업적년월, 사원코드, 전월미환수잔액, abs(전월미환수잔액), 0, '', @등록자, GETDATE()       
  from #수수료집계
 where 실지급액 >= 0  and 전월미환수잔액 < 0

insert Pay_미환수마스터
       (미환수일자, 사원코드, 전일금액, 환수금액, 당일금액, 비고, 등록사원코드, 등록일자)
select @업적월말일, 사원코드, SUM(전월미환수잔액), SUM(환수금액), SUM(전월미환수잔액)+SUM(환수금액), '지급집계반영', @등록자, GETDATE()
  from #결과
 where 사원코드 <> ''
 and   사원코드 NOT IN (select 사원코드 from #지사장)		--지사장 제외
 group by 지급일자, 사원코드     
 
update a 
set a.당월환수금액	= isnull((select 환수금액 from #결과 where #결과.사원코드 = a.사원코드),0)
from #수수료집계 a
where a.사원코드 NOT IN (select 사원코드 from #지사장)	--지사장 제외

update a
set a.당월미환수잔액 = a.전월미환수잔액 + a.당월환수금액
from #수수료집계 a
where a.사원코드 NOT IN (select 사원코드 from #지사장)	--지사장 제외

update #수수료집계 set 실지급액 = case when 실지급액 <= 0 then 0 else 실지급액 end
----------------------------------------------------------------------------------------------------------------------------------------
-- 데이터 실 테이블 반영-----------------------------------------------------------------------------------------------------------------
delete a
from 수수료집계_사원 a
		inner JOIN 사원마스터_시점별V B (NOLOCK) ON A.사원코드 = B.사원코드 AND @업적년월 BETWEEN B.시작년월 AND B.종료년월
		inner join F_ORG_TopDown(@점포코드) as c ON b.직상점포코드 = c.점포코드
where a.업적년월 = @업적년월
and   isnull(a.비고,'') <> '환산방식'



insert 수수료집계_사원
       (업적년월, 사원코드, 본부코드, 지사코드, 지점코드, 팀코드, 지급구분, 신계약건수, 신계약보험료, 유지계약건수, 유지계약보험료,
        해약건수, 지급수수료, 환수수수료, 기타지급공제세전건수, 
		기타지급세전, 
		기타공제세전, 기타지급세전물품, 세전지급액, 
        소득세, 주민세, 세후지급액, 기타지급공제세후건수, 기타공제세후, 기타지급세후, 지급보류액, 보류지급액, 실지급액, 전월미환수잔액, 당월환수금액, 당월미환수잔액,
        등록자, 시스템일자,수정자,수정일자)
select 업적년월, 사원코드, 본부코드, 지사코드, 지점코드, 팀코드, 지급구분, 신계약건수, 신계약보험료, 유지계약건수, 유지계약보험료,
        해약건수, 지급수수료, 환수수수료, 기타지급공제세전건수, 
		과표금액,     --기타지급세전,
		원천세기공제, -- 기타공제세전,
		기지급공제,	  --기타지급세전물품, 
		세전지급액, 
        소득세, 주민세, 세후지급액, 기타지급공제세후건수, 
		비과표금액, --기타공제세후, 		
		기타지급세후, 지급보류액, 보류지급액, 실지급액, 전월미환수잔액, 당월환수금액, 당월미환수잔액,
        @등록자, GETDATE(),@등록자,GETDATE()
  from #수수료집계
 where 업적년월 = @업적년월
   
-----------------------------------------------------------------------------------------------------------------------------------------
/*

select *
into 수수료집계_사원_1801
from 수수료집계_사원
where 업적년월 = '201801'

*/

