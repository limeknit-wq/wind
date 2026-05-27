/*
 DESC : 인사변경이력 조회 화면

 1.인사변경신청
 2.멘티평가
 3.멘토평가
 4.독립fp평가


 ''  전체
 01  멘토평가
 02  독립평가
 03  멘티평가
 04  JW미달

 05  멘토해촉
 06  멘티인원초과
 07  내부승격
 08  지점이동
 99  기타


 made by  IC,Kim

 P_PersonnelChangeHis_인사변경이력조회 '201904','201905','','0000000001'
*/

CREATE proc [dbo].[P_PersonnelChangeHis_인사변경이력조회]
@적용시작일자     varchar(8)  = '',
@적용종료일자     varchar(8)  = '',
@변경구분         varchar(3)  = '',  -- '' 전체, 
@점포코드         varchar(10) = '',
@사원코드         varchar(10) = ''
as

set nocount on;

 declare @변경구분2  varchar(2) = ''

 -- drop table #tmp_결과
 create table #tmp_결과(
 변경구분			varchar(2), 
 신청일자			varchar(8),  
 신청사원명			varchar(30), 
 승인상태명			varchar(30),
 승인일자			varchar(8),
 승인자명			varchar(30),
 변경전_본부명		varchar(80),
 변경전_지점명		varchar(80),
 사원코드			varchar(10), 
 사원명				varchar(30),
 위촉일자			varchar(8),
 변경전_직책        varchar(30), 
 MP사번			    varchar(10),
 MP성명				varchar(30),
 mentor사번			varchar(10),
 Mentor성명			varchar(30),
 요청서류명			varchar(100),
 요청서류경로		varchar(200),
 적용일자			varchar(10), --,변경구분
 변경후_직책		varchar(30),
 변경후_본부		varchar(80),
 변경후_지점		varchar(80),
 변경후_팀			varchar(80),
 변경후_MT사번		varchar(10),
 변경후_멘토명		varchar(30), 
 위임월				varchar(6) ,
 순서3              numeric(18,0) default 0
)

-- 인사변경신청 

   if @변경구분 = '05'   -- 멘토해촉
      set @변경구분2 = '01'
   if @변경구분 = '06'   -- 멘티인원초과
      set @변경구분2 = '02'
   if @변경구분 = '07'   -- 내부승격
      set @변경구분2 = '03'
   if @변경구분 = '08'   -- 지점이동
      set @변경구분2 = '04' 
   if @변경구분 = '99'   -- 기타
      set @변경구분2 = '99' 
   

    declare @적용년월  varchar(6) = left(@적용시작일자,6),
	        @적용월    varchar(2) ,
			@적용분기  varchar(1)

	select @적용월 = right(@적용년월,2)
	
	 -- 독립FP 조회용...
	 
	 if @적용월 in ('01','02','03')
	   set @적용분기 = '1'
     if @적용월 in ('04','05','06')
	   set @적용분기 = '2'
     if @적용월 in ('07','08','09')
	   set @적용분기 = '3'
     if @적용월 in ('10','11','12')
	   set @적용분기 = '4'
	 

if @변경구분 in ('','05','06','07','08','99') -- 인사변경신청
begin
    
	
-- 1.인사변경 신청에서 들어온거...: 

	select hr.CD_CODE as 변경구분, a.신청일자, hu2.사원명 as 신청사원명  
		   ,isnull(dbo.UFN_GET_NMCODE('HU130', a.승인상태),'') 승인상태명 
		   ,a.승인일자, hu3.사원명 as 승인자명 ,g1.점포명 변경전_본부명, g2.점포명 as 변경전_지점명 

		   ,a.사원코드, hu.사원명 , hu.위촉일자 , g3.권한명 as 변경전_직책
		   ,a.변경전_MP사번 as MP사번, mp.사원명 MP성명, a.변경전_MT사번 mentor사번,mt1.사원명 as Mentor성명,a.요청서류명,a.요청서류경로
		   ,a.적용일자 --,   isnull(dbo.UFN_GET_NMCODE('HU139', a.변경구분),'') 변경구분
		   ,R.권한명 as 변경후_직책  
		   ,gg1.점포명 as 변경후_본부, gg2.점포명 as 변경후_지점, gg3.점포명 as 변경후_팀
		   ,case when hr.CD_CODE='05' then a.변경후_MT사번 else hu.mentor사번 end as 변경후_MT사번
		   ,case when hr.CD_CODE='05' then mt2.사원명 else mt.사원명 end as 변경후_멘토명, hu.직책위임월 위임월 ,og.순서3
	 into #tmp_인사변경
		from 사원_직책변경관리 a(nolock) 
	   inner join 사원마스터v hu(nolock) on a.사원코드 = hu.사원코드 
	   inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드 
	   inner join SY_HRCODE hr(nolock) on a.변경구분 = hr.STR_RELATION1 and hr.CL_CODE='HU139' 
	  

	  inner join 사원마스터 hu2(nolock) on a.신청자사번 = hu2.사원코드
	  left outer join 사원마스터 hu3(nolock) on a.승인자사번 = hu3.사원코드
	  left outer join sy_권한관리 R(nolock) on a.변경후_직책 = R.권한코드 

	  left outer join sy_권한관리 g3(nolock) on a.변경전_직책 = g3.권한코드
	  left outer join 점포마스터 g1(nolock) on a.변경전_본부 = g1.점포코드
	  left outer join 점포마스터 g2(nolock) on a.변경전_지점 = g2.점포코드 
	  left outer join 사원마스터 mp(nolock) on a.변경전_MP사번 = mp.사원코드 
	  left outer join 사원마스터 mt1(nolock) on a.변경전_MT사번 = mt1.사원코드 

	  left outer join 점포마스터 gg1(nolock) on a.변경후_본부 = gg1.점포코드
	  left outer join 점포마스터 gg2(nolock) on a.변경후_지점 = gg2.점포코드
	  left outer join 점포마스터 gg3(nolock) on a.변경후_팀 = gg3.점포코드
	  left outer join 사원마스터 mt(nolock) on hu.mentor사번 = mt.사원코드 
	  
	  left outer join 사원마스터 mt2(nolock) on a.변경후_MT사번 = mt2.사원코드 

	where a.적용일자 between @적용시작일자  and  @적용종료일자  
	  and a.승인상태 ='02'
	  and a.변경구분 like @변경구분2+'%'
	  and a.사원코드 like @사원코드+'%'
	   
	    
    
    insert into #tmp_결과
	select * from #tmp_인사변경

end

if @변경구분 in ('','03')  -- 멘티평가
begin
   
   -- delete #tmp_결과 where 변경구분 = '03'

    insert into #tmp_결과

    -- 03 : 멘티평가
	select '03' 변경구분, a.평가기준년월 as 신청일자, hu1.사원명 as 신청사원명, case when 본사처리_본사승인 in ('Y','N') then '승인' else '' end as 승인상태명 
		   ,a.본사처리_처리일자 as 승인일자, hu1.사원명 as 승인자명, hu.본부명, hu.지점명 
		   ,a.대상사원코드 as 사원코드, hu.사원명, hu.위촉일자, 'Mentee' as 변경전_직책
		   --,hu.MP사번, mp.사원명 as MP성명, hu.mentor사번, mt.사원명 as Mentor성명
		   ,hu.MP사번, mp.사원명 as MP성명, OG3.사원코드 as mentor사번, mt.사원명 as Mentor성명
		   , '' 요청서류명, '' 요청서류경로
		   ,본사처리_시작년월 as 적용일자
		   ,hu.권한명 as 변경후_직책
		   ,hu.본부명 as 변경후_본부, hu.지점명 as 변경후_지점, hu.팀명 as 변경후_팀
		   ,hu.mentor사번 as 변경후_MT사번, mt.사원명 as 변경후_멘토명, hu.직책위임월 as 위임월 , OG.순서3
	  from 사원_평가관리_멘티평가 a(nolock)
	  inner join 사원마스터v hu(nolock) on a.대상사원코드 = hu.사원코드 
	  inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드 
	   left outer join 사원점포변경이력 OG2(nolock) on a.대상사원코드 = OG2.사원코드 and OG2.직책코드 ='00025'  -- 맨티..
	       and OG2.종료년월 = ( select max(종료년월) from 사원점포변경이력 where 사원코드 = a.대상사원코드 and 직책코드 ='00025')
      left outer join 점포_수수료지사장이력 OG3(nolock) on OG3.점포코드 = OG2.팀 and OG2.종료년월 between OG3.시작년월 and OG3.종료년월 and 구분 = 'MT' 
	  left outer join 사원마스터v hu1(nolock) on a.본사처리_처리사원 = hu1.사원코드 
	  left outer join 사원마스터 mp(nolock)  on hu.MP사번 = mp.사원코드 
	  left outer join 사원마스터 mt(nolock)  on OG3.사원코드 = mt.사원코드 
	 where 본사처리_시작년월 between  left(@적용시작일자,6) and left(@적용종료일자,6)
	   and 본사처리_본사승인 in ('Y','N')  
	   and a.대상사원코드 like @사원코드+'%'
	    

end


if @변경구분 in ('','01')  -- 멘토평가
begin
    
    insert into #tmp_결과

-- 2-2.멘토자격평가
	select '01' 변경구분, convert(varchar(8),a.등록일자, 112)  as 신청일자, hu1.사원명 as 신청사원명, case when isnull(a.결과반영여부,'') = '' then 'N' else 'Y' end as 승인상태명 
		   ,convert(varchar(8),a.수정일자,112) as 승인일자, hu1.사원명 as 승인자명, hu.본부명, hu.지점명 
		   ,a.대상사원코드 as 사원코드, hu.사원명, hu.위촉일자, 'Mentor' as 변경전_직책
		   ,hu.MP사번, mp.사원명 as MP성명, hu.mentor사번, mt.사원명 as Mentor성명, '' 요청서류명, '' 요청서류경로
		   ,a.시작년월 as 적용일자 --, isnull(dbo.UFN_GET_NMCODE('HU217', a.결과반영여부),'') 변경구분
		   ,hu.권한명 as 변경후_직책
		   ,hu.본부명 as 변경후_본부, hu.지점명 as 변경후_지점, hu.팀명 as 변경후_팀
		   ,hu.mentor사번 as 변경후_MT사번, mt.사원명 as 변경후_멘토명, hu.직책위임월 as 위임월 , OG.순서3  
	  from  사원_평가관리_멘토자격 a(nolock)
		  inner join 사원마스터v hu(nolock) on a.대상사원코드 = hu.사원코드		  
	      inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드 
		  left outer join 사원마스터v hu1(nolock) on a.수정사원코드 = hu1.사원코드 
		  left outer join 사원마스터 mp(nolock)  on hu.MP사번 = mp.사원코드 
		  left outer join 사원마스터 mt(nolock)  on hu.Mentor사번 = mt.사원코드 
	 where a.시작년월 between  left(@적용시작일자,6) and left(@적용종료일자,6)
	  -- and a.평가반기 = (case when convert(int, '02') < 7 then '1' else '7' end)	   
	   and a.결과반영여부 in ('04') -- 직책전환만 반영
	   and a.대상사원코드 like @사원코드+'%'
	    
	    
end

if @변경구분 in ('','02')  -- 독립FP평가
begin
-- 2-3.독립FP자격평가
/* select * from 사원_평가관리_독립FP자격
 where 평가년도 ='2019'  and 평가분기='1' and 결과반영여부 in ('02','03','04')
*/

   insert into #tmp_결과
	select '02' 변경구분, convert(varchar(8),a.등록일자, 112) as 신청일자, hu1.사원명 as 신청사원명, case when isnull(a.결과반영여부,'') = '' then 'N' else 'Y' end as 승인상태명 
		   ,convert(varchar(8),a.수정일자,112) as 승인일자, hu1.사원명 as 승인자명, hu.본부명, hu.지점명 
		   ,a.대상사원코드 as 사원코드, hu.사원명, hu.위촉일자, '독립FP' as 변경전_직책
		   ,hu.MP사번, mp.사원명 as MP성명, hu.mentor사번, mt.사원명 as Mentor성명, '' 요청서류명, '' 요청서류경로
		   ,a.시작년월 as 적용일자 --, isnull(dbo.UFN_GET_NMCODE('HU217', a.결과반영여부),'') 변경구분
		   ,hu.권한명 as 변경후_직책
		   ,hu.본부명 as 변경후_본부, hu.지점명 as 변경후_지점, hu.팀명 as 변경후_팀
		   ,hu.mentor사번 as 변경후_MT사번, mt.사원명 as 변경후_멘토명, hu.직책위임월 as 위임월 , OG.순서3
	from  사원_평가관리_독립FP자격 a(nolock) 
		inner join 사원마스터v hu(nolock) on a.대상사원코드 = hu.사원코드 
		inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드 
		left outer join 사원마스터v hu1(nolock) on a.수정사원코드 = hu1.사원코드 
		left outer join 사원마스터 mp(nolock)  on hu.MP사번 = mp.사원코드 
		left outer join 사원마스터 mt(nolock)  on hu.Mentor사번 = mt.사원코드 
	where a.시작년월 between  left(@적용시작일자,6) and left(@적용종료일자,6) 
	and 결과반영여부 in ('04')  -- 직책전환만 반영
	and a.대상사원코드 like @사원코드+'%'
end



if @변경구분 in ('','04')  -- JW미달성자..  ----------------------------------------------
begin
  insert into #tmp_결과
  select  -- 집계년월 , a.사원코드, 멘토사원코드, 인사변경대상여부
          '04' 변경구분, a.인사적용일자 as 신청일자, hu1.사원명 as 신청사원명, case when isnull(a.인사변경대상여부,'') = '' then 'N' else 'Y' end as 승인상태명 
		   ,convert(varchar(8),a.등록일자,112) as 승인일자, hu1.사원명 as 승인자명, hu.본부명, hu.지점명 
		   ,a.사원코드 as 사원코드, hu.사원명, hu.위촉일자, 'Mentee' as 변경전_직책
		   ,hu.MP사번, mp.사원명 as MP성명, a.멘토사원코드, p1.사원명 as Mentor성명, '' 요청서류명, '' 요청서류경로
		   ,a.인사적용일자 as 적용일자  --, isnull(dbo.UFN_GET_NMCODE('HU217', a.결과반영여부),'') 변경구분
		   ,hu.권한명 as 변경후_직책
		   --'00027' as 변경후_직책
		   ,hu.본부명 as 변경후_본부, hu.지점명 as 변경후_지점, hu.팀명 as 변경후_팀
		   ,'' as 변경후_MT사번, '' as 변경후_멘토명, hu.직책위임월 as 위임월 , OG.순서3
   from  사원_JW_월별미달성자_인사변경반영 a(nolock)
        inner join 사원마스터v hu(nolock) on a.사원코드 = hu.사원코드 
		inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드 
		left outer join 사원마스터 p1(nolock) on a.멘토사원코드 = p1.사원코드 
		left outer join 사원마스터v hu1(nolock) on a.등록사원코드 = hu1.사원코드 
		left outer join 사원마스터 mp(nolock)  on hu.MP사번 = mp.사원코드 
		--left outer join 사원마스터 mt(nolock)  on hu.Mentor사번 = mt.사원코드 
  where a.인사적용일자 between @적용시작일자 and @적용종료일자   -- '20190801' and '20190814'
   and 인사변경대상여부 ='Y'

end



if @변경구분 in ('','09')  -- spin-off  ------------------------------------------------
begin  

   
   insert into #tmp_결과
   select 
      '09' 변경구분
	  ,지점분할작업일자 as 신청일자
	  ,'' 신청사원명
	  ,'Y' 승인상태명
	  ,지점분할작업일자 as 승인일자
	  ,'' 승인자명

	  ,p_org1.본부명, p_org1.지점명  -- 변경전...
	  ,a.사원코드 
	  ,hu.사원명
	  ,hu.위촉일자

	  ,hu.직책명_new 변경전_직책  
	  ,p_org1.MP as MP사번 ,p_org1.MP명 as MP성명

	  ,p_org2.사원코드 Mentor사번
	  ,p_org2mt.사원명 as Mentor성명 
	  ,'' 요청서류명, '' 요청서류경로
	  ,a.지점분할적용년월 as 적용일자

	  ,hu.직책명_new as 변경후직책
	  ,hu.본부명 as 변경후_본부, hu.지점명 as 변경후_지점, hu.팀명 as 변경후_팀
	  ,hu.mentor사번 as 변경후_MT사번, mt.사원명 as 변경후_멘토명
	  ,hu.직책위임월 as 위임월 
	  ,OG.순서3 
    from 사원_상세1 a(nolock)
        inner join 사원마스터v hu(nolock) on a.사원코드 = hu.사원코드
		inner join F_ORG_TopDown(@점포코드) OG on hu.직상점포코드 = OG.점포코드 
		inner join 사원점포이동_상세 mv(nolock) on a.사원코드 = mv.사원코드 and a.SPIN_점포이동상세번호 = mv.일련번호 
		left outer join 점포마스터v p_org1(nolock) on mv.SPIN조직코드 = p_org1.점포코드 
		left outer join 점포_수수료지사장이력 p_org2(nolock) on mv.현재조직코드 = p_org2.점포코드 and 구분 = 'MT' and a.지점분할적용년월 between p_org2.시작년월 and p_org2.종료년월 
		left outer join 사원마스터 p_org2mt(nolock) on p_org2.사원코드 = p_org2mt.사원코드
	    left outer join 사원마스터 mp(nolock)  on hu.MP사번 = mp.사원코드 
		left outer join 사원마스터 mt(nolock)  on hu.Mentor사번 = mt.사원코드  
		
    where isnull(a.SPIN조직코드,'') <> ''
	  and a.지점분할작업일자 between  @적용시작일자  and  @적용종료일자  
	 and a.사원코드 like @사원코드+'%'
	   
/*
	 select * from  사원점포이동_상세
	 select * from 사원_상세1 where SPIN_점포이동상세번호 is not null
	 */
end

 select a.* , b.사용인코드 as 매트사번,
        (select top 1 사원명 from 사원마스터 where 사원코드 = c.MP사번) 변경후_MP명,
	    (select top 1 사용인코드 from 사원_사용인코드 where 사원코드 = c.MP사번 and 보험사코드 ='ISR112') 변경후_MP_MLK,
		(select top 1 사용인코드 from 사원_사용인코드 where 사원코드 = c.Mentor사번 and 보험사코드 ='ISR112') 변경후_멘토_MLK
    from #tmp_결과 a
   left outer join 사원_사용인코드 b(nolock) on a.사원코드 = b.사원코드 and b.보험사코드 = 'ISR112' and convert(varchar(8),getdate(),112) between b.위촉일자 and b.해촉일자 
   left outer join 사원마스터v c(nolock) on a.사원코드 = c.사원코드 
  order by 순서3, 적용일자 
    
/*
select 변경구분, 신청일자,  신청사원명, 승인상태명 
	   ,승인일자, 승인자명
	   ,변경전_본부명, 변경전_지점명 
	   ,사원코드, 사원명 , 위촉일자 ,직책
	   ,MP사번, MP성명,mentor사번,Mentor성명,요청서류명,요청서류경로
	   ,적용일자 --,변경구분
	   ,변경후_직책  
	   ,변경후_본부,변경후_지점, 변경후_팀
	   ,변경후_MT사번,변경후_멘토명, 위임월 
 from (

-- 1.인사변경 신청에서 들어온거...
	select a.신청일자, hu2.사원명 as 신청사원명  
		   ,isnull(dbo.UFN_GET_NMCODE('HU130', a.승인상태),'') 승인상태명 
		   ,a.승인일자, hu3.사원명 as 승인자명
		   ,g1.점포명 변경전_본부명, g2.점포명 as 변경전_지점명 
		   ,a.사원코드, hu.사원명 , hu.위촉일자 , hu.권한명 as 직책
		   ,hu.MP사번, '' MP성명,hu.mentor사번,'' Mentor성명,a.요청서류명,a.요청서류경로
		   ,a.적용일자,isnull(dbo.UFN_GET_NMCODE('HU139', a.변경구분),'') 변경구분
		   ,R.권한명 as 변경후_직책  
		   ,gg1.점포명 as 변경후_본부, gg2.점포명 as 변경후_지점, gg3.점포명 as 변경후_팀
		   ,a.변경후_MT사번, mt.사원명 as 변경후_멘토명, a.위임월 
		from 사원_직책변경관리 a
	  left outer join 사원마스터v hu on a.사원코드 = hu.사원코드 
	  left outer join 사원마스터v hu2 on a.신청자사번 = hu2.사원코드
	  left outer join 사원마스터v hu3 on a.승인자사번 = hu3.사원코드
	  left outer join sy_권한관리 R on a.변경후_직책 = R.권한코드 

	  left outer join 점포마스터 g1 on a.변경전_본부 = g1.점포코드
	  left outer join 점포마스터 g2 on a.변경전_지점 = g2.점포코드 
	  left outer join 점포마스터 gg1 on a.변경후_본부 = gg1.점포코드
	  left outer join 점포마스터 gg2 on a.변경후_지점 = gg2.점포코드
	  left outer join 점포마스터 gg3 on a.변경후_팀 = gg3.점포코드
	  left outer join 사원마스터 mt on a.변경후_MT사번 = mt.사원코드 

	where a.적용일자 between '20190301' and '20190411' 
	  and a.승인상태 ='02'
	  and isnull(a.변경구분,'') not in ('')  

-- 2.평가관리에서 들어온거.. 
 /*  select * from 사원_평가관리_멘티평가 a 
 where 본사처리_시작년월 ='201904' 
   and 본사처리_본사승인 = 'Y'
*/
 union all

	-- 2-1.멘티평가
	select a.평가기준년월 as 신청일자, hu1.사원명 as 신청사원명, 본사처리_본사승인 as 승인상태명 
		   ,a.본사처리_처리일자 as 승인일자, hu1.사원명 as 승인자명, hu.본부명, hu.지점명 
		   ,a.대상사원코드 as 사원코드, hu.사원명, hu.위촉일자, hu.권한명 as 직책
		   ,hu.MP사번, mp.사원명 as MP성명, hu.mentor사번, mt.사원명 as Mentor성명, '' 요청서류명, '' 요청서류경로
		   ,본사처리_시작년월 as 적용일자, '멘토평가' 변경구분
		   ,hu.권한명 as 변경후_직책
		   ,hu.본부명 as 변경후_본부, hu.지점명 as 변경후_지점, hu.팀명 as 변경후_팀
		   ,hu.mentor사번 as 변경후_MT사번, mt.사원명 as 변경후_멘토명, '' 위임월
	  from 사원_평가관리_멘티평가 a
	  left outer join 사원마스터v hu on a.대상사원코드 = hu.사원코드 
	  left outer join 사원마스터v hu1 on a.본사처리_처리사원 = hu1.사원코드 
	  left outer join 사원마스터 mp  on hu.MP사번 = mp.사원코드 
	  left outer join 사원마스터 mt  on hu.Mentor사번 = mt.사원코드 
	 where 본사처리_시작년월 ='201904' 
	   and 본사처리_본사승인 = 'Y'

 union all
 /*select * from  사원_평가관리_멘토자격 a 
  where a.평가년도 ='2019' 
   and a.평가반기 ='1' 
   and a.결과반영여부 in ('02','03','04')
   */
-- 2-2.멘토자격평가
	select 평가년도+'-'+평가반기+'반기' as 신청일자, hu1.사원명 as 신청사원명, case when isnull(a.결과반영여부,'') = '' then 'N' else 'Y' end as 승인상태명 
		   ,convert(varchar(8),a.수정일자,112) as 승인일자, hu1.사원명 as 승인자명, hu.본부명, hu.지점명 
		   ,a.대상사원코드 as 사원코드, hu.사원명, hu.위촉일자, hu.권한명 as 직책
		   ,hu.MP사번, mp.사원명 as MP성명, hu.mentor사번, mt.사원명 as Mentor성명, '' 요청서류명, '' 요청서류경로
		   ,'' as 적용일자, isnull(dbo.UFN_GET_NMCODE('HU217', a.결과반영여부),'') 변경구분
		   ,hu.권한명 as 변경후_직책
		   ,hu.본부명 as 변경후_본부, hu.지점명 as 변경후_지점, hu.팀명 as 변경후_팀
		   ,hu.mentor사번 as 변경후_MT사번, mt.사원명 as 변경후_멘토명, '' 위임월
	  from  사원_평가관리_멘토자격 a
		  left outer join 사원마스터v hu on a.대상사원코드 = hu.사원코드 
		  left outer join 사원마스터v hu1 on a.수정사원코드 = hu1.사원코드 
		  left outer join 사원마스터 mp  on hu.MP사번 = mp.사원코드 
		  left outer join 사원마스터 mt  on hu.Mentor사번 = mt.사원코드 
	 where a.평가년도 ='2019' 
	   and a.평가반기 ='1' 
	   and a.결과반영여부 in ('02','03','04')
union all

-- 2-3.독립FP자격평가
/* select * from 사원_평가관리_독립FP자격
 where 평가년도 ='2019'  and 평가분기='1' and 결과반영여부 in ('02','03','04')
*/
	select 평가년도+'-'+평가분기+'분기' as 신청일자, hu1.사원명 as 신청사원명, case when isnull(a.결과반영여부,'') = '' then 'N' else 'Y' end as 승인상태명 
		   ,convert(varchar(8),a.수정일자,112) as 승인일자, hu1.사원명 as 승인자명, hu.본부명, hu.지점명 
		   ,a.대상사원코드 as 사원코드, hu.사원명, hu.위촉일자, hu.권한명 as 직책
		   ,hu.MP사번, mp.사원명 as MP성명, hu.mentor사번, mt.사원명 as Mentor성명, '' 요청서류명, '' 요청서류경로
		   ,'' as 적용일자, isnull(dbo.UFN_GET_NMCODE('HU217', a.결과반영여부),'') 변경구분
		   ,hu.권한명 as 변경후_직책
		   ,hu.본부명 as 변경후_본부, hu.지점명 as 변경후_지점, hu.팀명 as 변경후_팀
		   ,hu.mentor사번 as 변경후_MT사번, mt.사원명 as 변경후_멘토명, '' 위임월
	from  사원_평가관리_독립FP자격 a 
		left outer join 사원마스터v hu on a.대상사원코드 = hu.사원코드 
		left outer join 사원마스터v hu1 on a.수정사원코드 = hu1.사원코드 
		left outer join 사원마스터 mp  on hu.MP사번 = mp.사원코드 
		left outer join 사원마스터 mt  on hu.Mentor사번 = mt.사원코드 
	where 평가년도 ='2019'  and 평가분기='1' and 결과반영여부 in ('02','03','04')
 ) AA
 order by AA.적용일자

 */