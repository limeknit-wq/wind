/*
DESC : 사원의무교육 대상자 생성

01: MITC 1과정
02: MITC 2과정
03: MentorTC 과정

select * from 사원_의무교육관리
select * from 사원_의무교육관리_마스터

P_CompulsoryEducationMag_사원_의무교육관리_대상생성 '2019','1','01','admin'
*/
CREATE proc [dbo].[P_CompulsoryEducationMag_사원_의무교육관리_대상생성]
 @기준년도			varchar(4) = '',
 @기준분기          varchar(1) = '',
 @교육구분          varchar(2) = '',
 @등록사원코드      varchar(10) = ''
 as

 set nocount on;

 declare 
    @기준일자 varchar(8)

 if exists(select 'x' from 사원_의무교육관리_마스터 
                  where 신청년도 = @기준년도 and 신청분기 = @기준분기 and 교육구분 = @교육구분 and 최종승인='Y')
	 begin
			RAISERROR(' 해당 교육과정에 최종승인된 건이 존재합니다. [교육과정 재생성 불가]',16,-1);
			RETURN
     end

-- 1. MITC 1과정 ( 분기별, 위촉 2차월 ~ 6차월 이내, Mentee  )
if (@교육구분 = '01') begin 
          
		  select @기준일자 = case @기준분기 when '1' then @기준년도+'0401'
		                                    when '2' then @기준년도+'0701'
											when '3' then @기준년도+'0101'
											when '4' then convert(varchar(8),dateadd(year,1,@기준년도),112) end											 
		   
		  delete 사원_의무교육관리 where 대상년도=@기준년도 and 대상분기= @기준분기 and 교육구분 = @교육구분

		  insert into 사원_의무교육관리(대상년도, 대상분기, 교육구분,대상사원코드,담당Mentor,등록사원코드,수정사원코드)
		  select @기준년도 대상년도,@기준분기 대상분기,@교육구분 교육구분, a.사원코드, a.Mentor사번, 'admin','admin' -- a.직책코드_new, 위촉일자, 
				 --dbo.UFN_GET_위촉차월수(a.사원코드, '201904'+'01') 시점_위촉차월   
		 -- into #tmp_대상자   -- drop table #tmp_대상자
		   from 사원마스터v  a(nolock) 
		   inner join ( select 사원코드, dbo.UFN_GET_위촉차월수(사원코드, @기준일자) 시점_위촉차월   
						  from 사원마스터(nolock) ) b on a.사원코드 = b.사원코드
		  where a.재직구분 ='001'   -- 위촉자.
			and isnull(a.위촉일자,'') <> ''
			and a.본부 <> '0000000180'  -- 본사직원 제외...
			and a.직책코드_new = '00025'  -- 직책,  Mentee : 00025
			and b.시점_위촉차월 between 2 and 6
     
 end

-- 2. MITC 2과정 ( 반기별, 위촉 7차월 ~ 12차월 이내, Mentee )
if (@교육구분 = '02') begin 
          
		  -- MITC 1과정을 이수해야, 2과정을 들을수 있음.
		  select @기준일자 = case @기준분기 when '1' then @기준년도+'0701' 
											when '7' then convert(varchar(8),dateadd(year,1,@기준년도),112) end

		  delete 사원_의무교육관리 where 대상년도=@기준년도 and 대상분기=@기준분기 and 교육구분 = @교육구분

		  select @기준년도 대상년도,@기준분기 대상분기,@교육구분 교육구분, a.사원코드, a.Mentor사번, 'admin' 등록사원코드,'admin' 수정사원코드 
		   into #tmp_02  -- drop table #tmp_02
		   from 사원마스터v  a(nolock) 
		   inner join ( select 사원코드, dbo.UFN_GET_위촉차월수(사원코드, @기준일자) 시점_위촉차월   
						  from 사원마스터(nolock) ) b on a.사원코드 = b.사원코드
		  where a.재직구분 ='001'   -- 위촉자.
			and isnull(a.위촉일자,'') <> ''
			and a.본부 <> '0000000180'  -- 본사직원 제외...
			and a.직책코드_new = '00025'  -- 직책,  Mentee : 00025
			and b.시점_위촉차월 between 7 and 12
        
		 -- 01: MITC 1과정을 이수한 사람이 대상임...
		 
		  insert into 사원_의무교육관리(대상년도, 대상분기, 교육구분,대상사원코드,담당Mentor,등록사원코드,수정사원코드)
		  select a.* from #tmp_02 a
		   inner join 사원_의무교육관리 b on a.사원코드 = b.대상사원코드 and b.교육구분 ='01' and b.수료여부 = 'Y'
		   
 end

-- 3. Mentor TC ( 반기별, 위임차월 1차월 이후 )
 if (@교육구분 = '03') begin 
          
		   select @기준일자 = case @기준분기 when '1' then @기준년도+'0701' 
											when '7' then convert(varchar(8),dateadd(year,1,@기준년도),112) end
											 
		  delete 사원_의무교육관리 where 대상년도= @기준년도 and 대상분기='1' and 교육구분 = @교육구분

		  select @기준년도 대상년도,'1' 대상분기,'03' 교육구분, a.사원코드, '' Mentor사번, 'admin' 등록사원코드,'admin' 수정사원코드 
		   into #tmp_03  -- drop table #tmp_02
		   from 사원마스터v  a(nolock) 
		   inner join ( select 사원코드, dbo.UFN_GET_직책차월수(사원코드, '00023', @기준일자) 직책위임차월   
						  from 사원마스터(nolock) ) b on a.사원코드 = b.사원코드
		  where a.재직구분 ='001'   -- 위촉자.
			and isnull(a.위촉일자,'') <> ''
			and a.본부 <> '0000000180'  -- 본사직원 제외...
			and a.직책코드_new = '00023'  -- 직책,  Mentor : 00023
			and b.직책위임차월 >= 1
        
		 -- 기존 교육 이수여부, 이수안한 사람이 대상임...
		 
		  insert into 사원_의무교육관리(대상년도, 대상분기, 교육구분,대상사원코드,담당Mentor,등록사원코드,수정사원코드)
		  select a.* from #tmp_03 a
		   left outer join 사원_의무교육관리 b on a.사원코드 = b.대상사원코드 and b.교육구분 = @교육구분 and b.수료여부 = 'Y'
		  where   b.대상사원코드 is null
 end
  