/*
DESC : FP제재이력, MGR 누적제재점수 조회
2019.03.31
IC,Kim
DELETE
*/
-- P_FPSanctionsHis_누적제재점수 '0000000001','','admin'
CREATE proc [dbo].[P_FPSanctionsHis_누적제재점수]
@점포코드         varchar(10)='',
@직책             varchar(10)='', 
@작업사원코드     varchar(10) = '',
@사원코드		VARCHAR(10)=''
as

 set nocount on;   
/*
--- MGR 셋팅
 update a
   set EP = b.EP사번, 
       MP = b.MP사번,
	   Mentor = b.Mentor사번 
 from 사원_제재이력관리 a 
  left outer join 사원마스터v b on a.사원코드 = b.사원코드
*/

 -- drop table #tmp_MGR
  create table #tmp_MGR(
   사원코드    varchar(10), 
   직전일년    int default 0,
   누적점수    int default 0,
   직급구분	   varchar(2)
   --최종처분이후누적점수  int default 0
  )
-- 직책별, 사원코드별로, 집계
   insert into #tmp_MGR(사원코드, 누적점수, 직급구분)

	select a.mentor,isnull(sum(a.제재점수),0) MGR누적점수, 'ME'
	 from 사원_제재이력관리 a(nolock)
	 --INNER JOIN (select 원심_일련번호,사원코드,MAX(조치일자) AS 조치일자 from 사원_제재이력관리 group by 원심_일련번호,사원코드) B ON B.조치일자 = A.조치일자 AND B.원심_일련번호 = A.원심_일련번호
	 where a.mentor is not null
	   and isnull(a.조치일자,'') <> ''
	   and a.최종여부 = 'Y' 
	   and a.조치일자 >= '20190101' --2019년도부터 mgr누적점수 적용
	 group by a.mentor
	union all 

	select a.MP,isnull(sum(a.제재점수),0) MGR누적점수, 'MP'
	 from 사원_제재이력관리 a 
--	 INNER JOIN (select 원심_일련번호,사원코드,MAX(조치일자) AS 조치일자 from 사원_제재이력관리 group by 원심_일련번호,사원코드) B ON B.조치일자 = A.조치일자 AND B.원심_일련번호 = A.원심_일련번호
	 where a.MP is not null 
	  and isnull(a.조치일자,'') <> ''
	   and a.최종여부 = 'Y' 
	  and a.조치일자 >= '20190101' --2019년도부터 mgr누적점수 적용
	 group by a.MP
	union all

	select a.EP,isnull(sum(a.제재점수),0) MGR누적점수, 'EP'
	 from 사원_제재이력관리 a
	-- INNER JOIN (select 원심_일련번호,사원코드,MAX(조치일자) AS 조치일자 from 사원_제재이력관리 group by 원심_일련번호,사원코드) B ON B.조치일자 = A.조치일자 AND B.원심_일련번호 = A.원심_일련번호
	 where a.EP is not null
	  and isnull(a.조치일자,'') <> '' 
	   and a.최종여부 = 'Y' 
	  and a.조치일자 >= '20190101' --2019년도부터 mgr누적점수 적용
	 group by a.EP
	 
	  
	 -- 직전일년 : 멘토 ----------------------------------------------------------
	 update A set 직전일년 = 직전일년누적
	 from #tmp_MGR A
	 inner join (
	 select b.Mentor,sum(b.제재점수) 직전일년누적 from #tmp_MGR a
	   inner join 사원_제재이력관리 b on a.사원코드 = b.Mentor
	       and b.조치일자 between convert(varchar(8),dateadd(YEAR,-1,GETDATE()),112) and convert(varchar(8),getdate(),112)
--	 INNER JOIN (select 원심_일련번호,사원코드,MAX(조치일자) AS 조치일자 from 사원_제재이력관리 group by 원심_일련번호,사원코드) C ON C.조치일자 = B.조치일자 AND C.원심_일련번호 = B.원심_일련번호
	where b.최종여부 = 'Y'
	AND a.사원코드 = b.Mentor
	 group by b.Mentor, a.누적점수) B on A.사원코드 = B.Mentor
	 WHERE A.직급구분 = 'ME'

     -- 직전일년 : MP
	 update A set 직전일년 = 직전일년누적
	 from #tmp_MGR A
	 inner join (
		select b.MP,sum(b.제재점수) 직전일년누적 from #tmp_MGR a
		inner join 사원_제재이력관리 b on a.사원코드 = b.MP
		and b.조치일자 between convert(varchar(8),dateadd(YEAR,-1,GETDATE()),112) and convert(varchar(8),getdate(),112)
--	 INNER JOIN (select 원심_일련번호,사원코드,MAX(조치일자) AS 조치일자 from 사원_제재이력관리 group by 원심_일련번호,사원코드) C ON C.조치일자 = B.조치일자 AND C.원심_일련번호 = B.원심_일련번호
	where b.최종여부 = 'Y'
    group by b.MP, a.누적점수) B on A.사원코드 = B.MP
	WHERE  A.직급구분 = 'MP'
	 
	  -- 직전일년 : EP
	 update A set 직전일년 = 직전일년누적
	 from #tmp_MGR A
	 inner join (
	 select b.EP,sum(b.제재점수) 직전일년누적 from #tmp_MGR a
	   inner join 사원_제재이력관리 b on a.사원코드 = b.EP
	       and b.조치일자 between convert(varchar(8),dateadd(YEAR,-1,GETDATE()),112) and convert(varchar(8),getdate(),112)
--	 INNER JOIN (select 원심_일련번호,사원코드,MAX(조치일자) AS 조치일자 from 사원_제재이력관리 group by 원심_일련번호,사원코드) C ON C.조치일자 = B.조치일자 AND C.원심_일련번호 = B.원심_일련번호
	where b.최종여부 = 'Y'
	AND a.사원코드 = b.EP 
    group by b.EP, a.누적점수) B on A.사원코드 = B.EP
	WHERE A.직급구분 = 'EP'

	  
    --- 최종처분 이후 처분점수 집계  /////////////////////////////////////
	-- 1.EP
	-- update A set 최종처분이후누적점수 = B.최종처분이후누적점수
	-- from #tmp_MGR A
	-- inner join (
	-- select b.EP,sum(제재점수) 최종처분이후누적점수 from #tmp_MGR a
	--   inner join 사원_제재이력관리 b on a.사원코드 = b.EP
	--       and b.조치일자 between  
	--	                             ( select isnull(max(처분일자),'19000101') from 사원_제재이력_관리자집계v where 사원코드 = a.사원코드)
	--	                          and convert(varchar(8),getdate(),112)
    --  group by b.EP) B on A.사원코드 = B.EP

	  -- 2.MP
	-- update A set 최종처분이후누적점수 = B.최종처분이후누적점수
	-- from #tmp_MGR A
	-- inner join (
	-- select b.MP,sum(제재점수) 최종처분이후누적점수 from #tmp_MGR a
	--   inner join 사원_제재이력관리 b on a.사원코드 = b.MP
	--       and b.조치일자 between  
	--	                             ( select isnull(max(처분일자),'19000101') from 사원_제재이력_관리자집계v where 사원코드 = a.사원코드)
	--	                          and convert(varchar(8),getdate(),112)
    --  group by b.MP) B on A.사원코드 = B.MP
	  -- 3.Mentor
	--update A set 최종처분이후누적점수 = B.최종처분이후누적점수
	--from #tmp_MGR A
	--inner join (
	--select b.Mentor,sum(제재점수) 최종처분이후누적점수 from #tmp_MGR a
	--  inner join 사원_제재이력관리 b on a.사원코드 = b.Mentor
	--      and b.조치일자 between  
	--	                             ( select isnull(max(처분일자),'19000101') from 사원_제재이력_관리자집계v where 사원코드 = a.사원코드)
	--	                          and convert(varchar(8),getdate(),112)
    -- group by b.Mentor) B on A.사원코드 = B.Mentor

    --- 최종결과 
	-- 1. 없는거 넣어주기..
     insert into 사원_제재이력_관리자집계(사원코드, 직전일년누적점수,총전체누적점수/*,a.최종처분이후누적점수*/,직급구분,최종집계일자,등록사원코드)
	 select a.사원코드 , a.직전일년, a.누적점수, a.직급구분/*,a.최종처분이후누적점수*/, GETDATE()
	, @작업사원코드
	   from #tmp_MGR a
	   left outer join 사원_제재이력_관리자집계 b on a.사원코드 = b.사원코드 
	 where b.사원코드 is null

	 -- 2. 기존거 업데이트 
	 update b 
	   set 직전일년누적점수 = a.직전일년,
	       총전체누적점수 = a.누적점수,
		   --최종처분이후누적점수 = a.최종처분이후누적점수,
		   최종집계일자   = GETDATE(),
		   수정사원코드 = @작업사원코드,
		   수정일자 = getdate()
	   from 사원_제재이력_관리자집계 b
	   left outer join #tmp_MGR a on a.사원코드 = b.사원코드 
	 where b.사원코드 is not null
	 and b.직급구분 = a.직급구분
	 -------------------------------------------------------------------------------------------------------------------------
	  

	 if (@직책 = 'Mentor')
     select a.사원코드,b.사원명,CASE WHEN a.직급구분 = 'ME' THEN 'Mentor' ELSE a.직급구분 END as 직책, c.직책위임월, a.직전일년누적점수,a.총전체누적점수/*,a.최종처분이후누적점수*/, b.본부명,b.지점명,b.팀명 ,a.처분일자
	 ,a.처분결과 , a.비고
	 ,CASE	WHEN a.직전일년누적점수 BETWEEN 15 AND 29	THEN '01' 
			WHEN a.직전일년누적점수 BETWEEN 30 AND 69	THEN '02'
			WHEN a.직전일년누적점수 >= 70				THEN '03'	 END AS 예상처분결과 
	  from 사원_제재이력_관리자집계v a
	   inner join 사원마스터v b on a.사원코드 = b.사원코드
	   inner join F_ORG_TopDown(@점포코드) org on b.직상점포코드 = org.점포코드 
	   inner join 사원점포변경이력 c ON a.사원코드 = c.사원코드
	  where --b.권한명 in ('Mentor')
	  a.직급구분 = 'ME'
	  AND c.종료년월 = (select max(종료년월) FROM 사원점포변경이력 where 사원코드 = a.사원코드)
	  AND A.사원코드 LIKE @사원코드 + '%'
	  order by org.순서3, b.직책코드_new

	

	  if (@직책 = 'MP')
     select a.사원코드,b.사원명,CASE WHEN a.직급구분 = 'ME' THEN 'Mentor' ELSE a.직급구분 END AS 직책,c.직책위임월,a.직전일년누적점수,a.총전체누적점수/*,a.최종처분이후누적점수*/, b.본부명,b.지점명,b.팀명 ,a.처분일자
	 ,a.처분결과, a.비고
	 ,CASE	WHEN a.직전일년누적점수 BETWEEN 15 AND 29	THEN '01' 
			WHEN a.직전일년누적점수 BETWEEN 30 AND 69	THEN '02'
			WHEN a.직전일년누적점수 >= 70				THEN '03'	 END AS 예상처분결과 
	  from 사원_제재이력_관리자집계v a
	   inner join 사원마스터v b on a.사원코드 = b.사원코드
	   inner join F_ORG_TopDown(@점포코드) org on b.직상점포코드 = org.점포코드
	   inner join 사원점포변경이력 c ON a.사원코드 = c.사원코드

	  where --b.권한명 in ('MP','AMP')
	  a.직급구분 = 'MP'
	  AND c.종료년월 = (select max(종료년월) FROM 사원점포변경이력 where 사원코드 = a.사원코드)
	  AND b.권한명 IN ('MP','AMP','임원')
	  AND A.사원코드 LIKE @사원코드 + '%'
	  order by org.순서3, b.직책코드_new 

	  if (@직책 = 'EP')
     select a.사원코드,b.사원명,CASE WHEN a.직급구분 = 'ME' THEN 'Mentor' ELSE a.직급구분 END as 직책,c.직책위임월,a.직전일년누적점수,a.총전체누적점수/*,a.최종처분이후누적점수*/, b.본부명,b.지점명,b.팀명 ,a.처분일자
	 ,a.처분결과, a.비고
	 ,CASE	WHEN a.직전일년누적점수 BETWEEN 30 AND 79	THEN '01' 
			WHEN a.직전일년누적점수 BETWEEN 80 AND 99	THEN '02'
			WHEN a.직전일년누적점수 >= 100				THEN '03'	 END AS 예상처분결과     
	  from 사원_제재이력_관리자집계v a
	   inner join 사원마스터v b on a.사원코드 = b.사원코드
	   inner join F_ORG_TopDown(@점포코드) org on b.직상점포코드 = org.점포코드
	   inner join 사원점포변경이력 c ON a.사원코드 = c.사원코드
	  where --b.권한명 in ('EP','임원')
	  a.직급구분 = 'EP'
	  AND c.종료년월 = (select max(종료년월) FROM 사원점포변경이력 where 사원코드 = a.사원코드)
	  AND A.사원코드 LIKE @사원코드 + '%'
	  order by org.순서3, b.직책코드_new 
	  
	  
	  if (isnull(@직책,'') = '')
     select a.사원코드,b.사원명,CASE WHEN a.직급구분 = 'ME' THEN 'Mentor' ELSE a.직급구분 END as 직책,c.직책위임월,a.직전일년누적점수,a.총전체누적점수/*,a.최종처분이후누적점수*/, b.본부명,b.지점명,b.팀명 ,a.처분일자
	 ,a.처분결과, a.비고
	 ,CASE	WHEN (b.권한명 in ('MP','AMP','Mentor') AND a.직전일년누적점수 BETWEEN 15 AND 29) OR (b.권한명 in ('EP','임원') AND a.직전일년누적점수 BETWEEN 30 AND 79) THEN '01' 
			WHEN (b.권한명 in ('MP','AMP','Mentor') AND a.직전일년누적점수 BETWEEN 30 AND 69) OR (b.권한명 in ('EP','임원') AND a.직전일년누적점수 BETWEEN 80 AND 99) THEN '02'
			WHEN (b.권한명 in ('MP','AMP','Mentor') AND a.직전일년누적점수 >= 70) OR (b.권한명 in ('EP','임원') AND a.직전일년누적점수 >= 100) THEN '03'	 
			END AS 예상처분결과
	 , 0 AS 처분확정 
	  from 사원_제재이력_관리자집계v a
	   inner join 사원마스터v b on a.사원코드 = b.사원코드
	   inner join F_ORG_TopDown(@점포코드) org on b.직상점포코드 = org.점포코드
	   inner join 사원점포변경이력 c ON a.사원코드 = c.사원코드
	   where c.종료년월 = (select max(종료년월) FROM 사원점포변경이력 where 사원코드 = a.사원코드)
	   AND A.사원코드 LIKE @사원코드 + '%'
	  order by org.순서3, b.직책코드_new
/*
use metlife
go

-- drop table 사원_제재이력_관리자집계
create table 사원_제재이력_관리자집계(
사원코드              varchar(10) not null,
직전일년누적점수      int default 0,
총전체누적점수        int default 0,
최종집계일자          datetime null,
등록사원코드          varchar(10) not null default 'admin',
등록일자              datetime default getdate(),
수정사원코드          varchar(10) null,
수정일자              datetime null,
primary key (사원코드)
) 

-- drop table 사원_제재이력_관리자처분이력
create table 사원_제재이력_관리자처분이력(
일련번호              int identity(1,1) not null,
사원코드              varchar(10) not null,
처분일자              varchar(8) not null,
처분결과              varchar(3) not null,
등록사원코드          varchar(10) not null default 'admin',
등록일자              datetime default getdate(),
수정사원코드          varchar(10) null,
수정일자              datetime null,
primary key (일련번호,사원코드,처분일자,처분결과)
) 
*/
 