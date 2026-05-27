  /* 
* 보종코드 분류		
  - 보장 : 생보장, 생정, 손보장, 손재		
  - 저축 : 생변연, 생연, 생연저, 생변저, 생저, 손연, 손저		
  - 종신 : 생종, 생CI, 생변종	
  	
 *  신계약건수가 (30)건 이상이며 총 보험료 (50)만원 이상자		


	IC,Kim
	2021.02.17
  */

  -- P_리스크_계약다건설계사_생성 'i', '202010','admin'
  CREATE proc [dbo].[P_리스크_계약다건설계사_생성]
  @구분         varchar(1) = 'i',
  @기준년월     varchar(6) = '',
  @등록사원코드 varchar(10) = ''
  as

    set nocount on;

  --   select * from 리스크_종신다건설계사v

  declare 
      @전월    varchar(6) = convert(varchar(6),dateadd(m,-1,@기준년월+'01'),112),
	  @전전월  varchar(6) = convert(varchar(6),dateadd(m,-2,@기준년월+'01'),112),
	  @ADMIN여부 varchar(2)

	  /*
	if (select 권한코드 from 사원마스터V where 사원코드=@등록사원코드) ='00005' BEGIN
		SET @ADMIN여부 = 'Y'
	END
	ELSE SET @ADMIN여부 = 'N'
	*/
 
  if (@구분 = 'i') begin

  /*
	IF EXISTS (
		select 'x' 
		from 리스크_계약다건설계사_당월상세
		where 기준년월 = @기준년월
	)  BEGIN
		
		IF @ADMIN여부 <> 'Y' BEGIN
			RAISERROR('해당 기준년월에 이미 추출된 데이터가 있습니다. 담당자에게 문의하세요.', 16,1)
			RETURN;
		END

		IF @ADMIN여부 = 'Y' BEGIN
			-- 기자료 삭제
			delete 리스크_계약다건설계사_당월상세 where 기준년월 = @기준년월
		END
	END
	 

	create table 리스크_계약다건설계사_당월상세(
	 기준년월       varchar(6)   not null,
	 보험사코드     varchar(10)  not null,
	 증권번호       varchar(50)  not null,
	 수금사원코드   varchar(10)  not null,
	 계약상태       varchar(10)  null,
	 보종코드       varchar(20)  null,
	 보종분류       varchar(20)  null,
	 원보험료       numeric(18,0) default 0,
	 등록사원코드   varchar(10) not null,
	 등록일자       datetime default getdate(),
	 primary key(기준년월, 보험사코드, 증권번호)
	)
	*/
	 delete 리스크_계약다건설계사_당월상세 where 기준년월 = @기준년월

    -- 기준대상건...당월자료 기준..
	  insert into 리스크_계약다건설계사_당월상세
	  select @기준년월 , 보험사코드, 증권번호, 수금사원코드, 계약상태, 보종코드, 
		case when 보종코드 in ('생보장', '생정', '손보장', '손재') then '보장'
		     else case when 보종코드 in ('생변연', '생연', '생연저', '생변저', '생저', '손연', '손저') then '저축'
		          else '종신' end
		end 보종분류, 원보험료 , @등록사원코드, getdate()
	  from 계약마스터_통계V a
	 where 계약일자 like @기준년월+'%'
	   and isnull(보종코드,'') in ('생보장', '생정', '손보장', '손재','생변연', '생연', '생연저', '생변저', '생저', '손연', '손저' ,'생종', '생CI', '생변종')
	   and 계약상태 not in ('C02','C04') -- 청철, 반송제외


	  select 수금사원코드, count(*) 건수, sum(원보험료) 보험료
	    into #tmp_대상사원
	    from 리스크_계약다건설계사_당월상세 a
	    where 기준년월 = @기준년월
		group by 수금사원코드
		having count(*) >= 30 and sum(원보험료) >= 500000  -- 30건이상, 50만원이상
		 

		delete 리스크_계약다건설계사_당월 where 기준년월 = @기준년월 

		insert into 리스크_계약다건설계사_당월(기준년월, 관련사원코드,당월_건수, 당월_보험료,
		                                       보장_건수, 보장_보험료, 저축_건수, 저축_보험료, 종신_건수, 종신_보험료,
											   등록사원코드)  
		select @기준년월, a.수금사원코드,
		       count(*)      전체_건수,
			   sum(원보험료) 전체_보험료,
		       sum(case when 보종분류 = '보장' then 1 else 0 end)        보장_건수,
			   sum(case when 보종분류 = '보장' then 원보험료 else 0 end) 보장_보험료,
			   sum(case when 보종분류 = '저축' then 1 else 0 end)        저축_건수,
			   sum(case when 보종분류 = '저축' then 원보험료 else 0 end) 저축_보험료,
			   sum(case when 보종분류 = '종신' then 1 else 0 end)        종신_건수,
			   sum(case when 보종분류 = '종신' then 원보험료 else 0 end) 종신_보험료,
			   @등록사원코드 
		   from 리스크_계약다건설계사_당월상세 a
		  inner join #tmp_대상사원 b on a.수금사원코드 = b.수금사원코드 
		  where a.기준년월 = @기준년월
		  group by a.수금사원코드 

/*
     drop table 리스크_계약다건설계사_당월

     create table 리스크_계약다건설계사_당월(
	 기준년월               varchar(6)   not null, 
	 관련사원코드           varchar(10)  not null,
	 인사유의자여부         varchar(10)  null,
	 전전월_건수            numeric(18,0) default 0,
	 전전월_보험료	        numeric(18,0) default 0,
	 직전월_건수			numeric(18,0) default 0,
	 직전월_보험료	        numeric(18,0) default 0,
	 당월_건수			    numeric(18,0) default 0,
	 당월_보험료			numeric(18,0) default 0,
	 보장_건수			    numeric(18,0) default 0,
	 보장_보험료			numeric(18,0) default 0,
	 저축_건수			    numeric(18,0) default 0,
	 저축_보험료			numeric(18,0) default 0,
	 종신_건수			    numeric(18,0) default 0,
	 종신_보험료			numeric(18,0) default 0,
	 종신_건수비율	        numeric(18,0) default 0,
	 종신_보험료비율        numeric(6,2) default 0,
	 보증보험가입합         numeric(6,2) default 0,
	 RMS등급                varchar(20) null,
	 등록사원코드           varchar(10) not null,
	 등록일자               datetime default getdate(),
	 primary key(기준년월, 관련사원코드)
	)
*/


  --  select * from 리스크_계약다건설계사_당월 where 기준년월 ='202101'

	 -- 종신 비율처리 ( 건수, 보험료)	 
  	   update a 
	     set 종신_건수비율   =  ((종신_건수)*1.0  / 당월_건수*1.0 ) * 100 ,
		     종신_보험료비율 =  ((종신_보험료)*1.0  / 당월_보험료*1.0 ) * 100
	    from 리스크_계약다건설계사_당월 a
	   where 기준년월 = @기준년월 
	 
     -- 보증보험합계
	  update a 
	     set 보증보험가입합 = b.가입금액 
	    from 리스크_계약다건설계사_당월 a
	     inner join (select 사원코드, sum(가입금액) 가입금액 
		               from 사원_FP입보관리(nolock)
					  where 심사상태='S02' and left(보험종료일,6) <=  @기준년월
					  group by 사원코드) b on a.관련사원코드 = b.사원코드 
         where 기준년월 =  @기준년월
	  
	 -- RMS 등급 가져오기 */ 
		UPDATE A 
		SET RMS등급 = B.평가등급
		FROM 리스크_계약다건설계사_당월 A
		     INNER JOIN 	RMS_산출결과 B(nolock)	ON A.관련사원코드 = B.사원코드  AND A.기준년월 = B.적용월
		WHERE A.기준년월 =  @기준년월 

	 -- 직전월 건수, 보험료 
	   update a
	     set 직전월_건수 = b.당월_건수,   직전월_보험료   = b.당월_보험료 
	   from 리스크_계약다건설계사_당월 a
	    inner join 리스크_계약다건설계사_당월 b(nolock) on a.관련사원코드 = b.관련사원코드 and b.기준년월 =   @전월 
       where a.기준년월 =   @기준년월 


	 -- 전전월 건수, 보험료 	     
	   update a
	      set 전전월_건수 = b.당월_건수,   전전월_보험료   = b.당월_보험료 
	     from 리스크_계약다건설계사_당월 a
	     inner join 리스크_계약다건설계사_당월 b(nolock) on a.관련사원코드 = b.관련사원코드 and b.기준년월 =   @전전월 
         where a.기준년월 =   @기준년월 

	    
		   
   end


   

