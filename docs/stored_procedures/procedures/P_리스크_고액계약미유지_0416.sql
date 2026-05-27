  /*
    -- 고액계약대상자 추출
	-- * (25)회차 이하 보장성 월납 (50)만, 연금저축 월납 (150)만원 계약 중 계약상태가 '실효, 해약, 해지'인 계약에 대해 '미유지사유서' 제출 요청
	IC,Kim
	2020.02.07
  */

  -- P_리스크_고액계약미유지_0416 'i', '201912','admin'
  create proc [dbo].[P_리스크_고액계약미유지_0416]
  @구분         varchar(1) = 'i',
  @기준년월     varchar(6) = '',
  @등록사원코드 varchar(10) = ''
  as

    set nocount on;
	 declare 
	  @ADMIN여부 varchar(2),
	  @직전월    varchar(6)

	  set @직전월 =   convert(varchar(6), dateadd(m,-1, @기준년월+'01'),112)

  --   select * from 리스크_고액계약미유지v
  if (select 권한코드 from 사원마스터V where 사원코드=@등록사원코드) ='00005' BEGIN
		SET @ADMIN여부 = 'Y'
	END
	ELSE SET @ADMIN여부 = 'N'

  if (@구분 = 'i') begin

	IF EXISTS (
		select 'x' 
		from 리스크_고액계약미유지
		where 기준년월 = @기준년월
	)  BEGIN
		
		IF @ADMIN여부 <> 'Y' BEGIN
			RAISERROR('해당 기준년월에 이미 추출된 데이터가 있습니다. 담당자에게 문의하세요.', 16,1)
			RETURN;
		END

		IF @ADMIN여부 = 'Y' BEGIN
			-- 기자료 삭제
			delete 리스크_고액계약미유지 where 기준년월 = @기준년월
		END
	END
      
	   
	  insert into 리스크_고액계약미유지(기준년월, 보험사코드, 증권번호, 관련사원코드, 진행상태,등록사원코드)	  
	  select @기준년월, 보험사코드, 증권번호, 수금사원코드, '01' 진행상태 , @등록사원코드 -- 원보험료, 계약상태, 수금상태, 보종코드, 보종상세, 계약구분, 수금사원코드, 최종납입월도, 최종납입회차  
		from 계약마스터2v 
		where left(계약일자,6) <=  @기준년월
		  and 보종코드 in ('생보장','생정','생종','생CI','손보장') --,'생연','생저','생저연')
		  and 원보험료 >= 500000
		  and 최종납입회차 < 25
		  and isnull(수금사원코드,'') <> '' 
		  and 계약상태 in ('C05','C07','C08')  
		  and 납입주기 = '월납'
	
	  
	  insert into 리스크_고액계약미유지(기준년월, 보험사코드, 증권번호, 관련사원코드, 진행상태,등록사원코드)	  
	   select @기준년월 as 기준년월 , 보험사코드, 증권번호, 수금사원코드, '01' 진행상태,@등록사원코드 --원보험료, 계약상태, 수금상태, 보종코드, 보종상세, 계약구분, 수금사원코드, 최종납입월도, 최종납입회차  
		from 계약마스터2v 
		where left(계약일자,6) <= @기준년월
		  and 보종코드 in ('생연','생연저','생저연')
		  and 원보험료 >= 1500000
		  and 최종납입회차 < 25
		  and isnull(수금사원코드,'') <> '' 
		  and 계약상태 in ('C05','C07','C08')  
		  and 납입주기 = '월납'

	  -- 1. 과거 미유지 계약건 존재여부 체크  -------------------------------------------------
	    -- drop table #tmp_과거미계약체크
		select distinct 관련사원코드, 보험사코드, 증권번호, 'N' 과거1, 'N' 과거2
		  into #tmp_과거미계약체크
		  from 리스크_고액계약미유지 where 기준년월 = @기준년월
		   
		  
        update a set 과거1 = 'Y'
		  from #tmp_과거미계약체크 a
		   inner join 리스크_고액계약미유지 b on a.관련사원코드 = b.관련사원코드 and b.기준년월 =  convert(varchar(6), dateadd(month,-1,@기준년월+'01'),112)
		      and a.보험사코드 = b.보험사코드 
			  and a.증권번호  = b.증권번호 
		  

		update a set 과거2 = 'Y'
		  from #tmp_과거미계약체크 a
		   inner join 리스크_고액계약미유지 b on a.관련사원코드 = b.관련사원코드 and b.기준년월 =  convert(varchar(6), dateadd(month,-2,@기준년월+'01'),112)
		   and a.보험사코드 = b.보험사코드 
			  and a.증권번호  = b.증권번호 

        -- 과거 미계약건 반영.
		update b set 전전월미유지여부 = a.과거2
		            ,전월미유지여부   = a.과거1
		  from #tmp_과거미계약체크 a
		   inner join 리스크_고액계약미유지 b on a.관련사원코드 = b.관련사원코드 and b.기준년월 = @기준년월 
		      and a.보험사코드 = b.보험사코드 
			  and a.증권번호  = b.증권번호 
	   ----------------------------------------------------------------------------------------------
     /*
	   * 사업단자기계약(①~④조건해당)의 경우 보장성 월납 (50)만원, 저축성 월납 (200)만원 이상인 계약 미유지시 사업단 패널티로 (보험료 1/2) 부과 확인 - 자기계약에서 모니터링하는 것이 나을지 고민 필요
       ① 사업단장 본인계약
       ② 사업단장의 가족계약(가족관계증명서 상 가족에 한정)
       ③ 사업단 본점 소속 내근직원
       ④ 모집인(수금인)이 사업단장 또는 내근직원으로 된 반복계약
     */

	   -- 2.자기계약 => 수기로 해야함.  //  사업단장(본인여부, 이름으로 ) // 가족 명 비교  // 사업단내에 내근사원 이름 비교  => 표현
	    
		 select distinct a.관련사원코드, hu.사원명,hu.사업단, hu.사업단명, hu2.가족명, hu2.가족관계
		   into #tmp_자기계약자료   -- drop table #tmp_자기계약자료
		  from  리스크_고액계약미유지 a(nolock)  --#tmp_과거미계약체크 a
		  inner join 사원마스터v hu on a.관련사원코드 = hu.사원코드 and hu.직급코드_new ='B00' -- 사업단장.
		  left outer join 사원_가족관계 hu2(nolock) on hu.사원코드 = hu2.사원코드  
	      where a.기준년월 = @기준년월

		  -- select *
		   update b set 자동추출결과 = '01', 자기계약여부 ='Y'  -- 01:사업단장본인계약  >> 공용코드 : RM201 
		   from #tmp_자기계약자료 a
		    inner join 리스크_고액계약미유지 b(nolock) on a.관련사원코드 = b.관련사원코드 and b.기준년월 = @기준년월
			inner join 계약마스터 c(nolock) on b.보험사코드 = c.보험사코드 and b.증권번호 = c.증권번호 
		  where  (a.사원명 = c.계약자명
		      or   c.계약자명 like '%메가%' )   -- 계약자명에 '메가' 라는 명칭이 들어가면...적용. 
		   
		   update b
		     set 자동추출결과 = '02' , 자기계약여부 ='Y' -- 02:사업단장 가족계약
			from #tmp_자기계약자료 a
		    inner join 리스크_고액계약미유지 b(nolock) on a.관련사원코드 = b.관련사원코드 and b.기준년월 = @기준년월
			inner join 계약마스터 c(nolock) on b.보험사코드 = c.보험사코드 and b.증권번호 = c.증권번호 
		  where a.가족명 = c.계약자명 
		    and 자동추출결과 is null
         
		 -- ③ 사업단 본점 소속 내근직원
		 update b
		     set 자동추출결과 = '03', 자기계약여부 ='Y'  -- 03:사업단소속내근직원
			 -- select *
			from 리스크_고액계약미유지 b(nolock)  
			inner join 계약마스터 c(nolock) on b.보험사코드 = c.보험사코드 and b.증권번호 = c.증권번호  
			inner join 사원마스터v hu(nolock) on b.관련사원코드 = hu.사원코드  and hu.내근여부 ='T' and hu.사원명 = c.계약자명 
		  where b.기준년월 = @기준년월 
		    and 자동추출결과 is null

		  --select a.*,c.원보험료/2
		   update a 
		      set 패널티 = c.원보험료 / 2
		     from 리스크_고액계약미유지 a
		     inner join 계약마스터 c(nolock) on a.보험사코드 = c.보험사코드 and a.증권번호 = c.증권번호 
		   where 기준년월 =   @기준년월
		     and 자기계약여부 ='Y'


	   -- 3. 소멸년월 셋팅
	     update a set 소멸년월 = case when isnull(a2.소멸일자,'') = '' then left(b.시작일자,6) else left(a2.소멸일자,6) end		             
		   from  리스크_고액계약미유지 a 
		   inner join 계약마스터 a2 on a.보험사코드 = a2.보험사코드 and a.증권번호 = a2.증권번호
		   inner join 계약상태이력 b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 and b.계약상태 in ('C05','C07','C08')  
		                            and b.종료일자 = ( select max(종료일자) from 계약상태이력 where 보험사코드 = b.보험사코드 and  증권번호 = b.증권번호 and 계약상태 in ('C05','C07','C08'))
		 where 기준년월 =  @기준년월


		-- 4. 시점 계약상태값 셋팅.
		  update a set 시점계약상태 = a2.계약상태
		    from 리스크_고액계약미유지 a 
		   inner join 계약마스터 a2 on a.보험사코드 = a2.보험사코드 and a.증권번호 = a2.증권번호
           where 기준년월 =  @기준년월


		
		 /**************************************************/
		/* RMS 등급 가져오기 */ 
			UPDATE A 
			SET RMS등급 = B.평가등급
			FROM 리스크_고액계약미유지 A
			INNER JOIN 
				RMS_산출결과 B
			ON A.관련사원코드 = B.사원코드 
			AND A.기준년월 = B.적용월
			WHERE B.적용월 = @기준년월
		/**************************************************/


		-- 5. 과거에 본사승인(04)처리된건은... 대상에서 제외한다. 삭제...
		delete a  -- select *
		  from 리스크_고액계약미유지 a
		inner join ( select distinct 보험사코드, 증권번호    
		               from 리스크_고액계약미유지 a(nolock) 
					  where  기준년월 < @기준년월 and 진행상태 = '04' ) b on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
		 where a.기준년월 = @기준년월


   end 
