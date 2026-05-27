

 /*
    지사분담금 대상 생성, 조회, 변경
	IC,Kim
	2017.07.25
 */
 /*
  -- 지사레벨에만 분담금 부과됨....
  update a set 분담금대상여부='T' from 점포마스터 a
    where 점포분류 = '04' 
      and 직상점포코드   in ('0000000008') -- csLife 는 일단 제외. 


 drop table Pay_지사분담금관리_마스터
 create table Pay_지사분담금관리_마스터(
   지사코드        varchar(10) not null,
   분담금대상여부  varchar(1)  not null,  -- T/F
   반영유형        varchar(1)  not null,  --A,B,C
   생보분담율      varchar(3) default 0,
   손보분담율      varchar(3) default 0,
   자동차분담율    varchar(3) default 0,
   일반분담율      varchar(3) default 0,
   구지사분담율    varchar(3) default 0,
   비고            varchar(300) null,
   등록사원코드    varchar(10) default 'ADMIN',
   등록일자        datetime default getdate(),
   수정사원코드    varchar(10) default 'ADMIN',
   수정일자        datetime default getdate(),
   primary key( 지사코드)
 )
  
truncate table Pay_지사분담금관리_마스터

-- 1. 신규등록
insert into Pay_지사분담금관리_마스터(지사코드, 분담금대상여부,반영유형)
  select  a.점포코드 , a.분담금대상여부, 'B'   -- 정산월초 자동계산. 
	  from  F_ORG_TopDown_과거시점조직연동('0000000001','201708') a  
      where a.분담금대상여부 ='T' 
	   and not exists(select 1 from Pay_지사분담금관리_마스터 where 지사코드 = a.점포코드 )


-- 2. 정보수정   
     update a set 분담금대상여부 = b.분담금대상여부
	   from Pay_지사분담금관리_마스터 a
	   inner join 점포마스터 b on a.지사코드 = b.점포코드 


  -- 마스터 조회..
  select b.본부명,b.점포명,a.* from Pay_지사분담금관리_마스터 a
     inner join 점포마스터v b on a.지사코드 = b.점포코드 
  order by 순서3
  */
 

 CREATE proc [dbo].[P_Pay_지사분담금관리]

 @구분             varchar(1)  = '',
 @업적년월         varchar(6)  = '',
 @등록사원코드     varchar(10) = '' ,
 @점포코드         varchar(10) = '' ,
 @분담금대상여부   varchar(1)    = '',
 @분담금반영유형s   varchar(3) = '',
 @사원코드         varchar(10)   = '', 

 @수수료총액       numeric(18,0) = 0,
 @정산월초         numeric(18,0) = 0,
 @분담금총액	   numeric(18,0) = 0,

 @분담금반영유형   varchar(3) = '',

 @생보분담율       varchar(3) = '0',
 @생보분담금	   numeric(18,0) = 0,
 @손보분담율       varchar(3) = '0',
 @손보분담금	   numeric(18,0) = 0,
 @자동차분담율     varchar(3) ='0',
 @자동차분담금	   numeric(18,0) = 0,
 @일반분담율       varchar(3) = '0',
 @일반분담금	   numeric(18,0) = 0,
 @구지사분담율     varchar(3) = '0',
 @구지사분담금	   numeric(18,0) = 0,
 @비고             varchar(300)  = ''

 as
   set nocount on;

   declare @MSG varchar(100)
  
   set @분담금대상여부 = isnull(@분담금대상여부,'')

 -- 1.지사분담금 생성...
  if @구분 = 'i' begin


	  if  exists(select 1 from 마감마스터 where 업적년월 =@업적년월 and 지사분담금마감 ='T') 
		BEGIN
				SET @MSG = '업적년월 [ ' + @업적년월 +  ' ]의 지사분담금이 마감처리되었습니다. 관리자에게 문의하세요.';

				RAISERROR(@MSG,16,-1)
				RETURN
		END
	 


   delete Pay_지사분담금관리 where 업적년월 = @업적년월 
 
  -- drop table #tmp_점포분담금
   create table #tmp_점포분담금(
     업적년월			   varchar(8)  not null,			
     점포코드              varchar(10) not null,
     사원코드              varchar(10)  null, 

     분담금대상여부        varchar(1)  not null,   -- T/F
	 반영유형              varchar(1)  null, -- A,B,C
     수수료총액            numeric(18,0) default 0,
     정산월초              numeric(18,0) default 0,
     분담금총액            numeric(18,0) default 0,

	 생보수수료총액        numeric(18,0) default 0,
	 생보분담율            varchar(3) default 0,
     생보분담금            numeric(18,0) default 0,

	 손보수수료총액        numeric(18,0) default 0,
	 손보분담율            varchar(3) default 0,
     손보분담금            numeric(18,0) default 0,

	 자동차수수료총액        numeric(18,0) default 0,
	 자동차분담율          varchar(3) default 0,
     자동차분담금          numeric(18,0) default 0,

	 일반수수료총액        numeric(18,0) default 0,
	 일반분담율            varchar(3) default 0,
     일반분담금            numeric(18,0) default 0,

	 구지사수수료총액      numeric(18, 0) default 0,
	 구지사분담율          varchar(3) default 0,
     구지사분담금          numeric(18,0) default 0,

	 정산월초대비분담율    varchar(3) default 0 ,
	 본부코드              varchar(10) null
   )
    
    insert into #tmp_점포분담금(업적년월, 점포코드, 분담금대상여부, 반영유형, 생보분담율, 손보분담율 ,자동차분담율,일반분담율,구지사분담율,사원코드) 
    select @업적년월, a.점포코드 , a.분담금대상여부 ,반영유형, 생보분담율, 손보분담율 ,자동차분담율,일반분담율,구지사분담율 ,
	       --(case when isnull(b.협회등록지점장코드,'') = '' then isnull(( select top 1 사원코드 from 사원마스터v where 지사 = a.점포코드 ),'') else b.협회등록지점장코드 end) as 사원코드
		   a.사원코드
	  from  Pay_지사분담금관리_마스터 a 
	   inner join 점포마스터 b on a.점포코드 = b.점포코드 
      where a.분담금대상여부 ='T' 
	    --  and a.직상점포코드 not in ('0000000008')  -- csLife 는 제외...분담금대상여부='F' 로 되어있음
		-- and a.점포코드 not in ('0000000016','0000000124')  -- 0000000016:지점채널, 0000000124:인큐중앙 => 제외 , 분담금대상여부='F' 로 되어있음
	  
	  -- 임시인덱스생성...
      CREATE NONCLUSTERED INDEX idx_tmp_01 on #tmp_점포분담금(점포코드);
	   

	  -- 지사별, 정산월초  = 신계약 - 무효해지(계약상태값)
	 /* select 지사코드, sum(case when 계약상태 ='C01' then isnull(환산보험료,0) else 0 end) -    -- 신계약
	                   sum(case when 계약상태 ='C15' then abs(isnull(환산보험료,0)) else 0 end) as 정산월초  -- 무효해지  
		into #tmp_정산월초
	    from pay_증권번호별_환산기초 
	   where 업적년월 =@업적년월
		group by 지사코드 
	*/
		 
		 select b.지사 as 지사코드,sum(금액) as 정산월초
		   into #tmp_정산월초
		   from Pay_정산월초 a
		    inner join 사원마스터_시점별v b on a.계약관리자 = b.사원코드 and a.업적년월 between b.시작년월 and b.종료년월 and b.본부 not in ('0000000008') -- csLife 제외.
		  where a.업적년월 =@업적년월
		    and b.지사 is not null
		  group by b.지사
		   

	  -- 수입수수료 총합. /////////////////////////////////////////////////
	  select 지사, sum(수수료합계) 수수료합계
	             , sum(case when 보험사코드 like 'ISR1%' then 수수료합계 else 0 end)    생보수수료합계
				 , sum(case when 보험사코드 like 'ISR2%' and 계약구분정보 not in ('CAR') then 수수료합계 else 0 end) 손보수수료합계
				 , sum(case when 계약구분정보  in ('CAR') then 수수료합계 else 0 end)   자동차수수료합계
				 , 0 일반수수료합계
				 , 0 구지사수수료합계
	    into #tmp_수수료합계 
	    FROM Pay_증권번호별수수료 
	   where 업적년월 =  @업적년월
	     and isnull(지사,'') <> ''
	  group by 지사 
	  
	 

	  -- (구)지사 수수료 셋팅  ---------------------------------------------------------------
	   -- 골드라이프(구) 만 예외처리 : 0000000056
	    update a
		   set  생보수수료합계=0,손보수수료합계=0,자동차수수료합계=0,
		       구지사수수료합계 = 수수료합계
		  from #tmp_수수료합계 a where 지사 ='0000000056'

	  -- 구지사 분담금 => 골드라이프 : (구)골드라이프, (구)오리온, (구)드림, (구)포도재무 	 
	    select 지점,sum(수수료합계) 수수료합계, '0000000000' 지사
		  into #tmp_구지사
		  from pay_증권번호별수수료 a
		 where 업적년월 = @업적년월
		   and 지점 in ( '0000000335','0000001267','0000000667') -- 골드라이프(구), 오리온(구), 드림(구), 포도재무(구)
	      group by 지점

		  select  c.점포코드,a.수수료합계
		    into #tmp_구지사_자료
		     from #tmp_구지사 a
		    inner join 점포마스터 b on a.지점 = b.점포코드 
			inner join 점포마스터 c on b.직상점포코드 = c.점포코드
      
	         update a set 구지사수수료합계 = b.수수료합계
			   from #tmp_수수료합계 a
		     inner join #tmp_구지사_자료 b on a.지사 = b.점포코드 
			  

		 -- select * from 점포마스터 where 점포명   in ('골드라이프', '오리온', '드림', '포도재무') and 점포분류 ='04'
		 -- select * from 점포마스터 where 점포명   in ('골드라이프(구)', '오리온(구)', '드림(구)', '포도재무(구)')  


	  ---//////////////////////////////////////////////////////////////////

     -- 수수료, 정산월초 셋팅...
	   -- select a.점포코드, isnull(b.수수료합계,0), isnull(c.정산월초,0)
	     update a 
		   set
		 -- select  a.점포코드,  
		       수수료총액       = isnull(b.수수료합계,0),
			   생보수수료총액   = isnull(b.생보수수료합계,0),
			   손보수수료총액   = isnull(b.손보수수료합계,0),
			   자동차수수료총액 = isnull(b.자동차수수료합계,0),
			   일반수수료총액   = isnull(b.일반수수료합계,0),
			   구지사수수료총액 = isnull(b.구지사수수료합계,0),

		       정산월초   = isnull(c.정산월초,0),
			   반영유형     = d.반영유형,
			   생보분담율   = d.생보분담율 ,
			   손보분담율   = d.손보분담율 ,
			   자동차분담율 = d.자동차분담율,
			   일반분담율   = d.일반분담율,
			   구지사분담율 = d.구지사분담율
		   from #tmp_점포분담금 a
		   left outer join #tmp_수수료합계 b on a.점포코드 = b.지사
		   left outer join #tmp_정산월초 c on a.점포코드 =  c.지사코드 
		   left outer join Pay_지사분담금관리_마스터 d on a.점포코드 = d.점포코드 

	
	-- select * from #tmp_점포분담금 where 생보분담율 <> 0


	-- 당월 기본 분담금율 작성하기
	-- 0. 정산월초대비 기본 분담율 -------------------------------------------------
	/*
	기본 분담율 범위 => 생손보 장기의 정산월초	
    4%	정산월초 1000만원 이상
    5%	500만원이상
    7%	500만원미만
   */
	    
	  update a
	    set 정산월초대비분담율 =
	          case when 정산월초 >= 10000000 then '4'  
	          else  
	            case when 정산월초 >= 5000000 and 정산월초 < 10000000 then '5'  
				     else  
			            case when 정산월초 < 5000000 and 수수료총액 > 0 then '7' 
			            else 0 
						 end
				end
			  end	  
	   from #tmp_점포분담금 a
	  -- where  정산월초 > 0


		-- 예외사항 1.골드라이프파트 (0000000003) ----------------------------------------------------------------------------------------------------------------------------------------------

		   update a set 본부코드 = b.본부 from #tmp_점포분담금 a
			 inner join F_ORG_TopDown_과거시점조직연동('0000000003',@업적년월) b on a.점포코드 = b.점포코드 

		   update a
			set 정산월초대비분담율 =
				  case when 정산월초 >= 60000000 then '2'  -- 6천이상 2%
				  else  
					case when 정산월초 >= 40000000 and 정산월초 < 60000000 then '2.5'  
						 else  
							case when 정산월초 < 40000000  then '3' 
							else 0 end
					end
				  end	  
			from #tmp_점포분담금 a
		   where 정산월초 >= 0
			 and 본부코드 ='0000000003'

        -- 예외사항 2. 인큐파트 : 인큐-미르 0000000071, 인큐-기업금융 0000000069,  // 코인스파트 : 워드오브위즈덤 => 위즈온 0000000162 , cno에셋  0000000045--------------------------------------- 

		   update a
			set 정산월초대비분담율 =
				  case when 정산월초 >= 10000000 then 
				         case 점포코드 when '0000000071' then '10'  -- 1천이상 10%, 인큐-미르
						               when '0000000069' then '5'   -- 인큐-기업금융
									   else '6' 
						 end
				  else  
					case when 정산월초 >= 5000000 and 정산월초 < 10000000 then     -- 5백 ~ 1천 
					                 case 점포코드 when '0000000071' then '12'    -- 인큐-미르
									 else '7' 
									 end
						 else  
							case when 정산월초 < 5000000  then  
							     case 점포코드 when '0000000071' then '15'    -- 인큐-미르
								               when '0000000069' then '8'     -- 인큐-기업금융
									 else '9' 
									 end
							else 0 end
					end
				  end	  
        	from #tmp_점포분담금 a
		   where 정산월초 >= 0
		     and 점포코드 in ('0000000071','0000000069','0000000162','0000000045')

         -- 예외사항 3. 코인스파트,  1천만이상 4%, 1천만미만 5%  --------------------------------------- 
		 /* 
		     인큐-라이프앤라이프 0000000015  
		     코인스파트 :  용현  0000000028
			               부산  0000000020
						   신의정부 0000000021
						   경영지원 0000000022
						   KIC      0000000023
						   제주     0000000024
						   덕원     0000000013
						   상명금융서비스    0000000016
						   남서울            0000000011
						   다인재무설계      0000000012
						   원나이스          0000000014
						   알피              0000000026
						   오리온            0000000027
						   유피드에셋        0000000010
						   AMI               '0000000035'  - 추가, 8/24
		 */
		   update a
			  set 정산월초대비분담율 = case when 정산월초 >= 10000000 then 4 else 5 end 
        	 from #tmp_점포분담금 a
		    where 정산월초 >= 0
		      and 점포코드 in ('0000000015','0000000028','0000000020','0000000021',
			                   '0000000022','0000000023','0000000024','0000000013',
							   '0000000016','0000000011','0000000012','0000000014',
							   '0000000026','0000000027','0000000010','0000000035')  
		  
	-- 1.A형 (등록된대로 계산) ---------------------------------------------------------------------------
	 

	 -- 2.B형 (정산월초대비 율구하기) ---------------------------------------------------------------------
	 /* 4%	정산월초 1000만원 이상
		5%	500만원이상
		7%	500만원미만  */  
	   update a 
	      set 생보분담율   = 정산월초대비분담율,
		      손보분담율   = 정산월초대비분담율,
			  자동차분담율 = 정산월초대비분담율,
			  일반분담율   = 정산월초대비분담율 
			  --구지사분담율 = 정산월초대비분담율 
	   from #tmp_점포분담금 a
	   where 반영유형 ='B' --and 정산월초 > 0
	    

	 -- 3. C형 혼합형...-------------------------------------------------------------------------------------
	 -- 혼합형에 0 으로 들어가있는건 무조건, 정산월초대비 공식으로 구한다.
	 -- 자동계산으로 사용하려는 'N'
	 update a 
	      set
		      생보분담율   = case when 생보분담율   in ('n','N') then 정산월초대비분담율 else 생보분담율 end,
		      손보분담율   = case when 손보분담율   in ('n','N') then 정산월초대비분담율 else 손보분담율 end,
			  자동차분담율 = case when 자동차분담율 in ('n','N') then 정산월초대비분담율 else 자동차분담율 end,
			  일반분담율   = case when 일반분담율   in ('n','N') then 정산월초대비분담율 else 일반분담율 end,
			  구지사분담율 = case when 일반분담율   in ('n','N') then 정산월초대비분담율 else 구지사분담율 end
	   from #tmp_점포분담금 a
	   where 반영유형 ='C' --and 정산월초 > 0

	    

	-- 최종 분담금 반영 -----------------------------------------------------------------------------
	update a
	  set
         생보분담금   =  floor(생보수수료총액 * convert(float,case when 생보분담율 in ('n','N') then 정산월초대비분담율 else 생보분담율 end) / 100),
	     손보분담금   =  floor(손보수수료총액 * convert(float,case when 손보분담율 in ('n','N') then 정산월초대비분담율 else 손보분담율 end) / 100),
		 자동차분담금 =  floor(자동차수수료총액 * convert(float,case when 자동차분담율 in ('n','N') then 정산월초대비분담율 else 자동차분담율 end) / 100),
	     일반분담금   =  floor(일반수수료총액 * convert(float,case when 일반분담율 in ('n','N') then 정산월초대비분담율 else 일반분담율 end) / 100),
		 구지사분담금 =  floor(구지사수수료총액 * convert(float,case when 구지사분담율 in ('n','N') then 정산월초대비분담율 else 구지사분담율 end) / 100) 
	 from #tmp_점포분담금 a
    --where  정산월초 > 0 
    
	update a set 분담금총액 = 0,
	             생보분담금 = 0,
				 손보분담금 = 0,
				 자동차분담금 =0,
				 일반분담금 = 0,
				 구지사분담금 =0
	  from #tmp_점포분담금 a
	 where 수수료총액 < 0

	update a set 분담금총액 = 생보분담금 + 손보분담금 + 자동차분담금 + 일반분담금 + 구지사분담금 
	  from #tmp_점포분담금 a

/*

      update a set 손보분담율='N' from Pay_지사분담금관리_마스터 a where 지사코드='0000000149'
	  update a set 손보분담율='N' from #tmp_점포분담금 a where 점포코드='0000000149'
	 
	select * from #tmp_점포분담금 where 반영유형 ='C' and 정산월초 > 0  -- 생보분담율 <> 0

	  update a set 반영유형 ='B' from #tmp_점포분담금 a where  반영유형 ='A' and 생보분담율 = 0
	    update a set 반영유형 ='B' from Pay_지사분담금관리_마스터 a where  반영유형 ='A' and 생보분담율 = 0
*/




  --  최종 결과 등록 --------------------------------------------------------------------------------------------------
      insert into Pay_지사분담금관리(업적년월, 점포코드, 분담금대상여부,  수수료총액, 정산월초,분담금총액, 분담금반영유형,
	                                 생보수수료총액, 생보분담율, 생보분담금, 
									 손보수수료총액,손보분담율, 손보분담금,
									 자동차수수료총액,자동차분담율, 자동차분담금,
									 일반수수료총액,일반분담율, 일반분담금,
									 구지사수수료총액,구지사분담율, 구지사분담금,사원코드,
									 등록사원코드, 수정사원코드)
	  select 업적년월, 점포코드, 분담금대상여부,  수수료총액, 정산월초, 분담금총액, 반영유형,
	                                 생보수수료총액,생보분담율, 생보분담금, 
									 손보수수료총액,손보분담율, 손보분담금,
									 자동차수수료총액,자동차분담율, 자동차분담금,
									 일반수수료총액,일반분담율, 일반분담금,
									 구지사수수료총액,구지사분담율, 구지사분담금,사원코드,	  
	         @등록사원코드,@등록사원코드
	    from #tmp_점포분담금
		  

  end

  if @구분 = 'u' begin
   
     update a
	    set 사원코드       = @사원코드 ,
		    분담금대상여부 = @분담금대상여부,
			수수료총액     = @수수료총액,
			정산월초       = @정산월초,
			분담금총액     = @분담금총액,
			분담금반영유형 = @분담금반영유형 ,
			생보분담율     = @생보분담율,
			생보분담금     = @생보분담금,
			손보분담율     = @손보분담율,
			손보분담금     = @손보분담금,
			자동차분담율   = @자동차분담율,
			자동차분담금   = @자동차분담금,
			일반분담율     = @일반분담율,
			일반분담금     = @일반분담금,
			구지사분담율   = @구지사분담율,
			구지사분담금   = @구지사분담금 ,
			비고           = @비고
	   from Pay_지사분담금관리 a
	  where 업적년월 = @업적년월
	    and 점포코드 = @점포코드
	
	  -- 점포정보의 분담금대상여부도 같이 변경
	   update a 
	      set 분담금대상여부 = @분담금대상여부
	     from 점포마스터 a
	    where 점포코드 = @점포코드   
	   
  end

  if @구분 = 's' begin
  -- 2.조회
    select b.업적년월, a.점포코드, a.본부명,a.지사명, b.분담금대상여부,a.조직구분코드 ,
	       b.사원코드, c.사원명, 
		   b.수수료총액, b.정산월초, 
		   b.분담금총액 ,  
		   b.생보수수료총액,  b.생보분담금,    b.생보분담율,
		   b.손보수수료총액,  b.손보분담금,    b.손보분담율,
		   b.자동차수수료총액,b.자동차분담금,  b.자동차분담율,
		   b.일반수수료총액,  b.일반분담금,    b.일반분담율,
		   b.구지사수수료총액,b.구지사분담금,  b.구지사분담율,
		   b.비고	, b.분담금반영유형
    --  into #tmp_결과	   
	  from F_ORG_TopDown(@점포코드) a
	  inner join Pay_지사분담금관리 b on a.점포코드 = b.점포코드  and b.업적년월 = @업적년월 
	  left outer join 사원마스터 c on b.사원코드 = c.사원코드
     where b.분담금대상여부 like @분담금대상여부+'%'
	   and b.분담금반영유형 like isnull(@분담금반영유형s,'')+'%'
	   --and a.레벨 >= 4  -- 지사레벨ㅇ
	 order by a.순서3 
        

   end


  if @구분 = 'd' begin

      delete Pay_지사분담금관리 where 업적년월 = @업적년월 and 점포코드 = @점포코드 

  end 

   --select * from F_ORG_TopDown_과거시점조직연동('0000000001','20170830')

  