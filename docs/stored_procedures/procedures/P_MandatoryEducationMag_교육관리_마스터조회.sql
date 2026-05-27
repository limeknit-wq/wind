
/*
DESC : FPTC 입교 교육자 마스터 생성 -> 조회 클릭시 자동생성되게
 IC,Kim
 2019.03.22 

  P_MandatoryEducationMag_교육관리_마스터조회 '201905','0000000001'
  delete from 사원_교육관리_마스터 
  select * from 사원_교육관리_마스터 
*/
CREATE proc [dbo].[P_MandatoryEducationMag_교육관리_마스터조회]
@기준년월   varchar(6) = '',
@점포코드   varchar(10) = '',
@교육구분	varchar(2)=''
as

 set nocount on;

create table #tmp_1(
 교육년월   varchar(6),
 교육구분   varchar(10),
 지점       varchar(10),
 입과대상인원 int default 0,
 수료인원 int default 0
)  
 
 --select * from 사원_교육관리 a

-- 대상자 추출
insert into #tmp_1
select @기준년월 교육년월, a.교육구분, hu.지점, 
       sum(case when (a.수료여부 ='Y' and left(a.수료일,6) = @기준년월 ) or a.수료여부='N' then 1 else 0 end) 입과대상인원, 
	   sum(case when left(a.수료일,6) = @기준년월 and a.수료여부 ='Y' then 1 else 0 end) 수료인원 
 -- into #tmp_1
  from 사원_교육관리 a
  inner join 사원마스터v hu on a.사원코드 = hu.사원코드 
  --inner join F_ORG_TopDown('0000000001') g on hu.직상점포코드 = g.점포코드 
 where 교육년월 = @기준년월  -- and  수료여부 = 'N'
  and 교육구분 in ('01','02')
 group by a.교육구분, hu.지점

 -- 없는 것 넣어주기
  insert into 사원_교육관리_마스터(교육년월, 교육구분, 지점코드)
 select a.교육년월, a.교육구분, a.지점
   from #tmp_1 a
  left outer join 사원_교육관리_마스터 b on a.교육년월 = b.교육년월 and a.교육구분 = b.교육구분 and a.지점 = b.지점코드 
  where b.교육년월 is null
   
  -- 기존생성된 자료중, 없는건 삭제할것
  -- select b.교육년월, b.교육구분, b.지점코드
   delete b
   from 사원_교육관리_마스터  b
  left outer join #tmp_1 a on a.교육년월 = b.교육년월 and a.교육구분 = b.교육구분 and a.지점 = b.지점코드 
  where b.교육년월 = @기준년월
    and a.교육년월 is null
	and b.최종승인 <> 'Y'

   -- 기자료 있으면
  update b
     set 입과대상인원 = a.입과대상인원, 수료인원 = a.수료인원
   from #tmp_1 a
  inner join 사원_교육관리_마스터 b on a.교육년월 = b.교육년월 and a.교육구분 = b.교육구분 and a.지점 = b.지점코드 
 
  delete 사원_교육관리_마스터 where 교육년월 = @기준년월 and 입과대상인원 = 0

 -- 조회
 select g.본부명, g.지점명, a.*, m.사원명 AS 승인사원명, a.교육년월 AS 기준년월
    from  사원_교육관리_마스터 a
    inner join F_ORG_TopDown(@점포코드) g on a.지점코드 = g.점포코드
	LEFT OUTER join 사원마스터V m on a.승인사원코드 = m.사원코드
  where 교육년월 = @기준년월
  AND 교육구분 like @교육구분 + '%'
  order by g.순서3

