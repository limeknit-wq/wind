
-- 멘티평가 => 독립
/*
  1. 위촉 18개월후 부터 , JW 2회 미만자도 대상자됨.
  2. 직전 6개월MC
  3. 직전 6개월신인C
  4. 대상월 산출유지율 
 
  Made by IC,Kim  2019.03.05
   
P_MenteeEvalMag_맨티평가대상자생성 '201901','admin'

*/
CREATE proc [dbo].[P_MenteeEvalMag_맨티평가대상자생성]

@기준년월      varchar(6) = '',
@등록사원코드  varchar(10) = ''
as

 set nocount on;

 -- 직전6개월 
 declare @시작일자 varchar(6) = convert(varchar(8),dateadd(m,-6,@기준년월+'01'),112),
         @종료일자 varchar(6) = convert(varchar(8),dateadd(d,-1,@기준년월+'01'),112),
		 @산출년월 varchar(6) = convert(varchar(6),dateadd(m,-1,@기준년월+'01'),112)


 create table #tmp_멘티평가대상자(
  사원코드     varchar(10),
  위촉차월     int default 0,
  
  MC           numeric(13,0) default 0,
  신인C        numeric(13,0) default 0,  -- 타생보 월환산보험료 * MFS 환산율 
  유지율       numeric(13,2) default 0,
  JW결과       varchar(1) default 'N',
  독립FP가능여부  varchar(1) default 'N'
  )

  if exists( select 'x' from 사원_평가관리_멘티평가 where 평가기준년월 = @기준년월 
               and isnull(본사처리_시작년월,'') <> '' and isnull(본사처리_처리일자,'') <> '' and isnull(본사처리_본사승인,'') <> '' ) 
  begin
          RAISERROR(' 해당월에 이미 승인처리된 건이 존재합니다. [재생성 불가] ',16,-1)
		  RETURN
  end

  
 insert into #tmp_멘티평가대상자(사원코드, 위촉차월)
 select 사원코드,  dbo.UFN_GET_위촉차월수(a.사원코드, @기준년월+'01') 시점_위촉차월  
   from 사원마스터v_상세 a
  where 재직구분 ='001'   -- 위촉중...
    and 권한코드 ='00025'  -- 멘티...
	and 신계약입력정지 = 'N'  
	and 내근여부 <> 'T' 
	and isnull(위촉일자,'') <> ''
	and 본부 <> '0000000180'  -- 본사직원 제외...
	 

	 -- 19차월부터 ....나와야 되는데....
    delete a 
	 from #tmp_멘티평가대상자 a
	where 위촉차월 < 19 

 -- 1.  6개월 MC (메트 credit) , 신인C 

   select a.사원코드,
         sum(case when 보험사코드 ='ISR112' then a.MC else 0 end) MC,
		 sum(case when 보험사코드 ='ISR112' then 0 else a.MC end) 신인C
	into #tmp_성적평가
    from 계약_유지율_보험사별 a 
    inner join #tmp_멘티평가대상자 b on b.사원코드 = a.사원코드 
	inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만. 
	where 산출년월 between @시작일자 and @종료일자 
    group by a.사원코드

	/*
  select a.모집사원코드,
         sum(case when 보험사코드 ='ISR112' then MC_1차년도 else 0 end) MC,
		 sum(case when 보험사코드 ='ISR112' then 0 else MC_1차년도 end) 신인C
	into #tmp_성적평가
    from 계약마스터 a 
    inner join #tmp_멘티평가대상자 b on b.사원코드 = a.모집사원코드 
	inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만. 
	where 계약일자 between @시작일자 and @종료일자
	  and 계약상태 = 'C01'  -- 계약상태 정상인것만...
    group by a.모집사원코드
	*/
	update a
	  set MC = b.MC, 신인C = b.신인C
	  from #tmp_멘티평가대상자 a
	  inner join  #tmp_성적평가 b on a.사원코드 = b.사원코드
   	 

	-- 2. 대상월 산출 유지율
	
  select b.사원코드, ROUND(((SUM(확정25유지) / 1000) / (SUM(확정25모집) / 1000)) * 100, 1, 1) 산출유지율
    into #tmp_산출유지율  -- drop table #tmp_산출유지율
   from 계약_유지율_보험사별 a
     inner join #tmp_멘티평가대상자 b on a.사원코드 = b.사원코드 
     inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만. 
      where  산출년월 = @산출년월 
	  group by b.사원코드 

    update a set 유지율 = b.산출유지율
	 from #tmp_멘티평가대상자 a
	  inner join #tmp_산출유지율 b on a.사원코드 = b.사원코드 

   -- 3.JW 결과..
   -- jw횟수, jw달성여부

   -- 4. 독립FP 가능여부 
     update a
	    set 독립FP가능여부 = ( case when MC + 신인C >= 10000000 and 유지율 >= 85 then 'Y' else 'N' end )
	  from #tmp_멘티평가대상자 a

   -- 5. 반영
     delete 사원_평가관리_멘티평가 where 평가기준년월 = @기준년월

     insert into 사원_평가관리_멘티평가 ( 평가기준년월, 대상사원코드, 소속지점코드, 멘토사원코드, 직전누계MC, 직전누계신인C, 평가년월유지율, 독립FP가능여부, jw횟수, jw달성여부,등록사원코드,수정사원코드)
     select @기준년월, a.사원코드, b.지점, b.Mentor사번,
	         a.MC, a.신인C,a.유지율, 독립FP가능여부, 0,'N', @등록사원코드, @등록사원코드
	  from #tmp_멘티평가대상자 a
	   inner join 사원마스터v b on a.사원코드 = b.사원코드 
	    
