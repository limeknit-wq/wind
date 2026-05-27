



 CREATE proc [dbo].[P_Promotion_w_주차별집계_test]
  @기준_시작일자     varchar(8),
  @기준_종료일자     varchar(8)
 as
  set nocount on;
  SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


 -- W-Challenge 집계  /////////////////////////////////////////////////////////////////////////////////////
 
 	--DELETE Promotion_w_Daily_인정계약
	--DROP TABLE Promotion_w_기준일자
	--DROP TABLE Promotion_w_기준일자별계약
	--DELETE Promotion_w_계약집계
	--DELETE Promotion_w_평가현황
	
  -- 1. 입사자는 모두 해당. ( 2017.12 월부터 도전 시작으로..)

   select 사원코드, 위촉일자, 직급코드_new, 직급명_new, 직책명_new
     into #W_대상자 
    from 사원마스터v where 사원구분 ='001' and 재직구분 ='001' and 직급코드_new = 'F01'
   -- 692 명 

    select b.사원코드,b.위촉일자, a.증권번호, a.보험사코드, a.계약일자, a.계약상태,a.월납P,월납환산P,환산P_1차년도,a.납입주기,a.본인계약정보 
	 into #tmp_wchg_대상자 -- drop table #tmp_wchg_대상자
	 from 계약마스터v a
	  inner join #W_대상자 b on a.모집사원코드 = b.사원코드 
	where --a.계약상태 = 'C01' --계약상태 not in ('C04','C02','C12') --  ( 반송, 청약철회, 마감후철회 만 제외됨... )  -- 정상
		  a.본인계약정보 = '0' -- 1:본인계약
	  --and a.월납P >= 25000    -- 보험료...

	  -- 대상 계약 등록.
	  insert into Promotion_w_Daily_인정계약(모집사원코드, 계약일자, 보험사, 증권번호, 계약상태, 월납P)
	  select 사원코드, 계약일자, 보험사코드, 증권번호,계약상태,월납P from #tmp_wchg_대상자 
	  
	 --select * from Promotion_w_Daily_인정계약

	  -- 1. 집계기간 : 월 ~ 일요일
	  -- => 기본 집계테이블 필요...  
	   --drop table Promotion_wchg_기준일자 
	  create table Promotion_w_기준일자(
	   SEQ             int identity(1,1) not null,
	   시작일자        varchar(8) not null,
	   종료일자        varchar(8) not null,
	   유예기간_여부   varchar(1) null default 'F',  -- T: 집계에서 빠짐, 실적이 없더라도 카운트 안됨.
	   유예기간_사유   varchar(200) null,
	   등록사원코드    varchar(10) not null default 'admin',
	   등록일자        datetime not null default getdate()
	  ) 

 -- 2017.12.04 월요일부터....
insert into Promotion_w_기준일자(시작일자, 종료일자)
select A.USEDATE as 시작일자, convert(varchar(8), dateadd(d,6,A.USEDATE),112) 종료일자 
 from (
	SELECT CONVERT(varchar(8), DATEADD(D, NUMBER, '20171204'),112) AS USEDATE ,  
		   DATEPART(w, CONVERT(varchar(8), DATEADD(D, NUMBER, '20171204'),112)) w
	FROM MASTER..SPT_VALUES WITH(NOLOCK)
	WHERE TYPE = 'P'
	AND CONVERT(CHAR(10), DATEADD(D, NUMBER, '20171204'), 112) < '20221128' -- getdate() 
) A
 where A.w in ('2')
 order by USEDATE

 --  select * from Promotion_w_기준일자



 -- 최초계약일자을 기준으로 wchg 시작일 셋팅
 select 사원코드, min(계약일자) 최초계약일자
   into #tmp_wchg_시작일
   from #tmp_wchg_대상자  -- where 사원코드 ='000852'
    group by 사원코드 

 -- 기본 일정에 맞는 계약건수 셋팅
  create table Promotion_w_기준일자별계약(
  사원코드          varchar(10) not null,
  SEQ               int         not null,   -- Promotion_w_기준일자..SEQ
  시작일자          varchar(8)  not null,
  종료일자          varchar(8)  not null,
  유예기간_여부     varchar(1)  not null default 'F' ,
  계약건수          int default 0,
  등록사원코드      varchar(10) not null default 'admin',
  등록일자          datetime not null default getdate(),
  수정사원코드      varchar(10)  null  ,
  수정일자          datetime null,
  primary key(사원코드, SEQ,시작일자,종료일자)
  ) 

 -- 최초시작일등록
 -- truncate table Promotion_w_기준일자별계약
 insert into Promotion_w_기준일자별계약(사원코드,SEQ,시작일자,종료일자,유예기간_여부)
 select a.사원코드, b.SEQ, b.시작일자, b.종료일자, b.유예기간_여부
   from #tmp_wchg_시작일 a
   left outer join Promotion_w_기준일자 b on  a.최초계약일자 between b.시작일자 and b.종료일자 
   WHERE ISNULL(B.SEQ,'') != ''
  -- where 사원코드 ='000360'

  -- 최초일 이후 자료 등록  
  insert into Promotion_w_기준일자별계약(사원코드,SEQ,시작일자,종료일자,유예기간_여부)
  select a.사원코드, b.SEQ, b.시작일자, b.종료일자, b.유예기간_여부
    from Promotion_w_기준일자별계약 a
   left outer join Promotion_w_기준일자 b on a.SEQ < b.SEQ
   where b.SEQ is not null
   order by a.사원코드,b.seq

 --  select * from Promotion_w_기준일자별계약 order by 사원코드 , SEQ 


     select a.사원코드, a.SEQ,  count(*) 건수
	   into #tmp_w_건수
	   from Promotion_w_기준일자별계약 a
     left outer join Promotion_w_Daily_인정계약 b on a.사원코드 = b.모집사원코드 and b.계약일자 between a.시작일자 and a.종료일자 
	 where b.모집사원코드 is not null
	-- and  사원코드 ='000360'
	 group by  a.사원코드, a.SEQ --, a.시작일자, a.종료일자

	-- 주차별 계약건 업데이트.... 
    update a 
	    set 계약건수 = b.건수 
	 from Promotion_w_기준일자별계약 a
     inner join #tmp_w_건수 b on a.사원코드 = b.사원코드 and a.SEQ = b.SEQ
   -- where a.사원코드 ='000360' 

   --  select * from Promotion_w_기준일자별계약 a
	-- select * from Promotion_w_Daily_인정계약 where 모집사원코드 ='000360'    
   
   -- 주차별 실적(계약건수) 등록
   -- delete from Promotion_w_계약집계
   insert into Promotion_w_계약집계 ( 모집사원코드, 도전주차, 업적년월, 시작일자, 종료일자, 자동_인정계약건수, 수기_인정계약건수, 기준일자SEQ)	 
     select a.사원코드, ROW_NUMBER() over(partition by a.사원코드  order by SEQ ) 주차 , left(시작일자,6) 업적년월, 시작일자, 종료일자, 계약건수, 계약건수, SEQ
     from Promotion_w_기준일자별계약 a 
    inner join #tmp_wchg_대상자 b on a.사원코드 = b.사원코드
    where b.계약일자 between a.시작일자 and a.종료일자
	group by a.사원코드,  left(시작일자,6), 시작일자, 종료일자, 계약건수, 계약건수, SEQ
	 -- and 사원코드 ='000360'  

     -- 연속성 체크 -------------------------------------------------------- 환영작업.....................

 --select *  
 -- from Promotion_w_계약집계
 --where 모집사원코드 ='000637'
 --  and 시작일자 < '20190429'
 --     and 자동_인정계약건수 > 0


 
--ex.시작일자 -> 20180109 : 1w true 테스트용
--ex.시작일자 -> 20190429 : 전체집계 테스트용

--전체 집계ROW 카운트
select 
	모집사원코드		
	, count(모집사원코드) as 연속성카운트
	into #tmp_연속성체크
  from Promotion_w_계약집계
 where 시작일자 < '20221128'
group by 모집사원코드		

--전체 1W 달성집계ROW 카운트
select 
	모집사원코드		
	, count(모집사원코드) as 연속성카운트
	, 'T' as w1_대상여부
	into #tmp_w1_연속성체크
  from Promotion_w_계약집계
 where 시작일자 < '20221128'
   and 자동_인정계약건수 > 0	-- 달성 주1회 이상 = 1W
 group by 모집사원코드

--전체 2W 달성집계ROW 카운트
 select 
	모집사원코드		
	, count(모집사원코드) as 연속성카운트
	, 'T' as w2_대상여부
	into #tmp_w2_연속성체크
  from Promotion_w_계약집계
 where 시작일자 < '20221128'
   and 자동_인정계약건수 > 1	-- 달성 주2회 이상 = 1W
 group by 모집사원코드

--전체 3W 달성집계ROW 카운트
 select 
	모집사원코드		
	, count(모집사원코드) as 연속성카운트
	, 'T' as w3_대상여부
	into #tmp_w3_연속성체크
  from Promotion_w_계약집계
 where 시작일자 < '20221128'
   and 자동_인정계약건수 > 2	-- 달성 주3회 이상 = 1W
 group by 모집사원코드


--해당 사원의 전체 집계 COUNT가 1W, 2W, 3W 각각 집계 된 COUNT 와 일치한다면, 연속성(대상여부가 TRUE)을 의미한다.
select 
	t.모집사원코드
	, ISNULL(t1.w1_대상여부,'F') as w1_대상여부
	, ISNULL(t2.w2_대상여부,'F') as w2_대상여부
	, ISNULL(t3.w3_대상여부,'F') as w3_대상여부
  into #tmp_연속성체크_최종
  from #tmp_연속성체크 t
  left outer join #tmp_w1_연속성체크 t1 on t.모집사원코드 = t1.모집사원코드 and t.연속성카운트 = t1.연속성카운트
  left outer join #tmp_w2_연속성체크 t2 on t.모집사원코드 = t2.모집사원코드 and t.연속성카운트 = t2.연속성카운트
  left outer join #tmp_w3_연속성체크 t3 on t.모집사원코드 = t3.모집사원코드 and t.연속성카운트 = t3.연속성카운트

select 
	모집사원코드,도전주차,업적년월,시작일자,종료일자,자동_인정계약건수,수기_인정계약건수,기준일자SEQ
	,case when 자동_인정계약건수 > 0 then 'T' else 'F' end as w1_대상여부
	,case when 자동_인정계약건수 > 1 then 'T' else 'F' end as w2_대상여부
	,case when 자동_인정계약건수 > 2 then 'T' else 'F' end as w3_대상여부
	,집계일자 
  into #tmp_Promotion_w_계약집계
  from Promotion_w_계약집계
  where 시작일자 < '20221128'
  and 자동_인정계약건수 > 0

select t.모집사원코드,
 case 
	when t.w3_대상여부 = 'T' then '3W' 
	when t.w2_대상여부 = 'T' then '2W' 
	when t.w1_대상여부 = 'T' then '1W' ELSE ''
 end as 도전부문
-- , min(TMP.시작일자) as 도전일자
 , CASE 
	WHEN t.w3_대상여부 = 'T' THEN max(tmp3.도전주차) 
	WHEN t.w2_대상여부 = 'T' THEN max(tmp2.도전주차) 
	WHEN t.w1_대상여부 = 'T' THEN max(tmp.도전주차) ELSE 0
   END as 누적성공주차
 , left(convert(varchar(8),tmp.집계일자,112),6) as 최종집계년월
 into #tmp_Promotion_w_평가현황_insert
 from #tmp_연속성체크_최종 t
 left outer join #tmp_Promotion_w_계약집계 tmp   on t.모집사원코드 = tmp.모집사원코드   and t.w1_대상여부 = tmp.w1_대상여부
 left outer join #tmp_Promotion_w_계약집계 tmp2  on t.모집사원코드 = tmp2.모집사원코드  and t.w2_대상여부 = tmp2.w2_대상여부
 left outer join #tmp_Promotion_w_계약집계 tmp3  on t.모집사원코드 = tmp3.모집사원코드  and t.w3_대상여부 = tmp3.w3_대상여부
 group by t.모집사원코드, t.w1_대상여부, t.w2_대상여부, t.w3_대상여부, tmp.집계일자
 
--도전일자 -> 위촉 후 첫계약일자 추출
SELECT
	T.모집사원코드, 도전부문, MIN(C.계약일자) AS 도전일자, 누적성공주차, 최종집계년월
INTO #tmp_Promotion_w_평가현황_insert_최종 
FROM #tmp_Promotion_w_평가현황_insert T
LEFT OUTER JOIN Promotion_w_Daily_인정계약 C	 ON C.모집사원코드 = T.모집사원코드
group by T.모집사원코드, 도전부문, C.계약일자, 누적성공주차, 최종집계년월

--최종 집계
 insert into Promotion_w_평가현황 ( 
	 모집사원코드, 도전부문, 도전일자, 누적성공주차, 최종집계년월
	 --, 청약철회반송, 유지율2_6응당, 유지율2_7확정, 유지율2_13확정, 최종평가, 수정사원코드, 수정일자	
	)	 
   select 모집사원코드, 도전부문, MIN(도전일자) 도전일자, 누적성공주차, 최종집계년월
     from #tmp_Promotion_w_평가현황_insert_최종 i 
	 where 누적성공주차 > 0 
	 GROUP BY 모집사원코드, 도전부문, 누적성공주차, 최종집계년월

  -- select * from Promotion_w_평가현황

 
 SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
