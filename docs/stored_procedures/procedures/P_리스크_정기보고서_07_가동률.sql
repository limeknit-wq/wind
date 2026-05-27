
/*
   보고서 07 - 법인보험대리점 => 설계사가동률
   IC,Kim
   2020.10.29
    	
A (월말등록설계사) : 해당월말일기준, 생손보협회에 등록한 설계사수.

B	A중 13월차 등록중인 설계사	2019년 1월 협회등록된 설계사 중 2020년 1월 현재 협회말소일이 없는 설계ㅅ의 합계
C	정착등록설계사	"생보 : 2020년 1월 1건 이상 모집했거나 2019년 1월부터 2020년 1월 사이에 체결한 생보계약 중 계약상태가 정상인 계약이 10건 이상인 설계사
                     손보 : 2020년 1월 10건 이상 보집했거나 2019년 1월부터 2020년 1월 사이에 체결한 손보계약 중 계약상태가 정상인 계약이 5건 이상인 설계사 - 손보의 경우 일반, 자동차 포함"


   */
-- P_리스크_정기보고서_07_가동률  's','2020','2'
-- P_리스크_정기보고서_07_가동률  'i','2020','3','admin'  -- 20 초
-- P_리스크_정기보고서_07_가동률  'g','','','admin' 
CREATE proc [dbo].[P_리스크_정기보고서_07_가동률]   
@구분          varchar(1) = 'i',  -- i:생성, s:조회
@기준년도      varchar(4) = '',
@기준분기      varchar(1) = '',
@작업사원      varchar(10)= ''

as 
  set nocount on;



 
 declare @분기종료일 varchar(8),
         @분기F  varchar(6),
		 @분기T  varchar(6),
		 @분기년월1 varchar(6),
		 @분기년월2 varchar(6),
		 @분기년월3 varchar(6),

		 @이전분기_년도 varchar(4),
		 @이전분기_분기 varchar(1),
		 @이전분기_월도 varchar(6)

  if @기준분기 = '1' begin
      set @분기종료일 = @기준년도+'0331' 
	  set @분기T = @기준년도 +'03'
	  set @분기년월1 = @기준년도+'01'
	  set @분기년월2 = @기준년도+'02'
	  set @분기년월3 = @기준년도+'03'

	  set @이전분기_년도 = convert(varchar(4),dateadd(y,-1,@기준년도+'0101'),112)
	  set @이전분기_분기 = '4'
	  set @이전분기_월도 = @이전분기_년도+'12'
  end
  if @기준분기 = '2' begin
       set @분기종료일 = @기준년도+'0631' 
	   set @분기T = @기준년도 +'06'
	   set @분기년월1 = @기준년도+'04'
	   set @분기년월2 = @기준년도+'05'
	   set @분기년월3 = @기준년도+'06'

	   set @이전분기_년도 = @기준년도 
	   set @이전분기_분기 = '1'
	   set @이전분기_월도 = @기준년도+'03'
  end
  if @기준분기 = '3' begin
        set @분기종료일 = @기준년도+'0931' 
	    set @분기T = @기준년도 +'09'
		set @분기년월1 = @기준년도+'07'
	    set @분기년월2 = @기준년도+'08'
	    set @분기년월3 = @기준년도+'09'

		set @이전분기_년도 = @기준년도  
	    set @이전분기_분기 = '2'
	    set @이전분기_월도 = @기준년도+'06'
  end
  if @기준분기 = '4' begin
       set @분기종료일 = @기준년도+'1231' 
	   set @분기T = @기준년도 +'12'
	   set @분기년월1 = @기준년도+'10'
	   set @분기년월2 = @기준년도+'11'
	   set @분기년월3 = @기준년도+'12'

	   set @이전분기_년도 = @기준년도  
	   set @이전분기_분기 = '3'
	   set @이전분기_월도 = @기준년도+'09'
  end
  set @분기F = @기준년도 +'0101'

	 
	if (@구분 = 'g') begin --- max 집계년월 --------------------------------------------------

		  SELECT TOP 1 MAX(A.년도) AS 최종년도, MAX(기준분기) AS 최종분기
			FROM 리스크_정기보고서_07_가동률 AS B(nolock)
		   INNER JOIN
			(SELECT TOP 1 MAX(기준년도) AS 년도 FROM 리스크_정기보고서_07_가동률(nolock)) AS A
			ON A.년도 = B.기준년도

	 end
 	  
     if @구분 = 'i' begin  -- 생성
	  
        -- 대상 지점 가져오기...
         select @기준년도 as 기준년도, @기준분기 as 기준분기, 점포코드 , 점포명 as 지점명, 협회지점번호 as 지점코드 , 순서3  
		    into #tmp_법인보험대리점  -- drop table #tmp_법인보험대리점
			from 점포마스터v a
			left outer join SY_HRCODE b(nolock) on a.지역코드 = b.CD_CODE and b.CL_CODE ='IS20'
			where 점포분류 = '04'
			  and 협회등록유무 = 'T'
			  and ( isnull(a.협회폐쇄일,'') = '' or a.협회폐쇄일 >  @분기종료일 )
			order by 순서3
			-- 515

		 -- select * from #tmp_법인보험대리점  
         
		 --## A. 전년동월 신규등록 설계사 --------------------------------------------------------------------------------------------------
		 --  :	전년 동월 신규등록 설계사	생보, 손보 협회등록일 중 빠른 등록일자 기준으로 전년 동월 즉, 2019년 1월 등록자의 합계

		 select 사원코드, 입사일자, 퇴직일자, 지점, 직상점포코드,시작년월, 종료년월, 내근여부,재직여부,생보협회등록일자,손보협회등록일자
		       ,권한명,직책, 사원구분,재직구분, 재직구분명
		        ,협회지점번호 
				, case when isdate(생보협회등록일자) = 0 and isdate(손보협회등록일자) = 0 
				       then 입사일자
					   else 
					      case when isnull(생보협회등록일자,'') = '' then 손보협회등록일자 
						       else  
							       case when isnull(손보협회등록일자,'') = '' then 생보협회등록일자 
								   else 
								       case when 생보협회등록일자 > 손보협회등록일자 then 손보협회등록일자 
									   else 생보협회등록일자
									   end
								  end
						  end						   
				  end as 기준입사일자  
			into #tmp_대상자  -- drop table #tmp_대상자
		   from 사원마스터v_상세 a(nolock)
		    inner join #tmp_법인보험대리점 b on a.협회지점번호 = b.지점코드 
		  where 입사일자 <= @분기종료일
		--   and 사원구분 = '001' -- 영업사원만  
		
			AND A.재직구분 NOT IN ('002', '101')  -- 위촉자
			AND (ISNULL(손보협회등록일자,'')  <> ''
			OR ISNULL(생보협회등록일자,'') <> ''
			OR ISNULL(협회고유번호,'') <> '')
			AND (ISNULL(손보협회말소일자,'') = ''
			OR ISNULL(생보협회말소일자,'') = '')
			 
            -- 해당월 이후 협회등록일자대상자는 삭제...
			delete
			-- select *
			 from #tmp_대상자 where ( 기준입사일자 > @분기종료일  or isdate(기준입사일자) = 0 )
            
			--select 사원코드, count(*)
			-- from #tmp_대상자 group by 사원코드 having count(*) > 1

			create table #tmp_월말등록설계사(
			 사원코드     varchar(10) ,
			 기준월도     varchar(6)
			)

			 insert into #tmp_월말등록설계사

			 select distinct 사원코드,  @분기년월1 기준월도  --, count( distinct 사원코드) 신규설계사, 'admin'
			 from #tmp_대상자  
			 where 기준입사일자 < @분기년월1+'31'
			 union all
            select distinct 사원코드,  @분기년월2 기준월도  --'2020' 기준년도, '1' 기준분기, '202002' 기준월도, count( distinct 사원코드) 신규설계사, 'admin'
			 from #tmp_대상자  
			 where 기준입사일자 < @분기년월2+'31'
			 union all
			  select distinct 사원코드,  @분기년월3 기준월도   -- '2020' 기준년도, '1' 기준분기, '202003' 기준월도, count( distinct 사원코드) 신규설계사, 'admin'
			 from #tmp_대상자  
			 where 기준입사일자 < @분기년월3+'31'

			 select 기준월도, count(*) 월말설계사수
			  into #tmp_월말설계사수
			  from #tmp_월말등록설계사 
			 group by 기준월도 
			 
			 --select * from #tmp_월말설계사수

            -- 기자료 삭제
			delete 리스크_정기보고서_07_가동률 where 기준년도 = @기준년도 and 기준분기 = @기준분기 

            -- 전월동월신규등록설계사 등록..
           insert into 리스크_정기보고서_07_가동률(기준년도, 기준분기, 기준월도, 월말등록설계사,등록사원코드)
		   select @기준년도 , @기준분기, 기준월도, 월말설계사수, 'admin'
		    from #tmp_월말설계사수
			order by 기준월도 


			--select * from 리스크_정기보고서_07_가동률

		
		--## B : A중에서 당월포함 직전3개월 기간 중 신규등록한 설계사수  ----------------------------------
		   
		   -- drop table #tmp_신규등록설계사
		   create table #tmp_신규등록설계사(
		    사원코드   varchar(10),
		    기준월도   varchar(6)  
		   )
		   -- 분기 1월차 포함, 직전 3개월간 신규등록자
		   insert #tmp_신규등록설계사
		   select   distinct 사원코드 , @분기년월1 기준월도   -- count( distinct 사원코드) 신규등록설계사 
		    -- into #tmp_등록중설계사
			 from #tmp_대상자 
			 where 기준입사일자 between convert(varchar(6),dateadd(m, -2, @분기년월1+'01'),112) + '01' and @분기년월1+'31'
			 
           -- 분기 2월차 포함, 직전 3개월간 신규등록자
		   insert #tmp_신규등록설계사
		   select  distinct 사원코드 , @분기년월2 기준월도   --, count( distinct 사원코드) 신규등록설계사 
		    -- into #tmp_등록중설계사
			 from #tmp_대상자 
			 where 기준입사일자 between convert(varchar(6),dateadd(m, -2, @분기년월2+'01'),112) + '01' and @분기년월2+'31'
			
			-- 분기 3월차 포함, 직전 3개월간 신규등록자 
		   insert #tmp_신규등록설계사
		   select  distinct 사원코드, @분기년월3 기준월도   --, count( distinct 사원코드) 신규등록설계사 
		    -- into #tmp_등록중설계사
			 from #tmp_대상자 
			 where 기준입사일자 between convert(varchar(6),dateadd(m, -2, @분기년월3+'01'),112) + '01' and @분기년월3+'31'
			 
			select 기준월도, count(*) 설계사수
			 into #tmp_신규설계사수
			 from #tmp_신규등록설계사
			 group by 기준월도 
           
			update a 
			   set 신규등록설계사 = b.설계사수
			  from 리스크_정기보고서_07_가동률 a
			   inner join #tmp_신규설계사수 b on a.기준월도 = b.기준월도 
		    where a.기준년도 = @기준년도
			  and a.기준분기 = @기준분기
			
			
		--## C:기준설계사
			  
			 update a 
			    set 기준설계사 = 월말등록설계사 - 신규등록설계사 
			   from 리스크_정기보고서_07_가동률 a
			  where a.기준년도 = @기준년도
			    and a.기준분기 = @기준분기
 
             create table #tmp_기준설계사(
			   기준월도   varchar(6) ,
			   사원코드   varchar(10)
			 )
             
			 insert into #tmp_기준설계사
			 select 기준월도, 사원코드 from #tmp_월말등록설계사 a
			  where 기준월도 = @분기년월1
			    and not exists( select 'x' from #tmp_신규등록설계사
				                where 기준월도 = a.기준월도 and 사원코드 = a.사원코드 )
			
			 insert into #tmp_기준설계사
			 select 기준월도, 사원코드 from #tmp_월말등록설계사 a
			  where 기준월도 = @분기년월2
			    and not exists( select 'x' from #tmp_신규등록설계사
				                where 기준월도 = a.기준월도 and 사원코드 = a.사원코드 )
			
			 insert into #tmp_기준설계사
			 select 기준월도, 사원코드 from #tmp_월말등록설계사 a
			  where 기준월도 = @분기년월3
			    and not exists( select 'x' from #tmp_신규등록설계사
				                where 기준월도 = a.기준월도 and 사원코드 = a.사원코드 )


        --## D: 비가동설계사 : 기준설계사(C) 중 최근 3개월(당월포함) 신계약건이 1건도 없는 설계사. => 신계약건이 있는 자료를 찾은후 빼줄것

		  -- D-1. 분기 1월차, 가동인원 카운트...----------------------------------------------------------------------------------------------------
		   

			  -- select a.사원코드, 본부코드, 지점코드, 납입회차 as 회차, 제휴사 as 보험사코드, 증권번호, 계약일자  
			   select a.사원코드, a.업적년월 가동년월, count(*) 건수
				 into #tmp_초회계약1  -- drop table #tmp_초회계약1
			   from Pay_증권번호별수수료 a (nolock)  
			   inner join #tmp_기준설계사 b on a.사원코드 = b.사원코드 and b.기준월도 = @분기년월1  -- and b2.기준입사일자 <= '20200131' and b2.재직구분 ='001'
			   where  a.업적년월 between  convert(varchar(6),dateadd(m, -2, @분기년월1+'01'),112)  and @분기년월1
			      and left(a.계약일자,6) = a.업적년월
			   group by a.사원코드, a.업적년월 

				 select distinct a.사원코드  --,  a.보험사코드, a.증권번호 --, 계약일자
				 	into #tmp_사원별추출1  -- drop table #tmp_사원별추출1
				   from #tmp_초회계약1 a
				   inner join #tmp_기준설계사 b on a.사원코드 = b.사원코드 and b.기준월도 = @분기년월1
         
		        -- 가동설계사...1월차
		        --select * from #tmp_사원별추출1 
				-- 4364 
				 
			   -- 비가동자 리스트업
			   delete from 리스크_정기보고서_07_가동률_기준설계사 
			    where 기준년도 = @기준년도
				  and 기준분기 = @기준분기 


			   insert into 리스크_정기보고서_07_가동률_기준설계사(기준년도, 기준분기, 기준월도,사원코드,가동여부,등록사원코드)
			   select @기준년도,@기준분기,@분기년월1,a.사원코드, case when b.사원코드 is null then 'N' else 'Y' end 가동여부, 'admin'
			     from #tmp_기준설계사 a
			      left outer join #tmp_사원별추출1 b on b.사원코드 = a.사원코드  
			    where a.기준월도 = @분기년월1
			   -- (18359개 행이 영향을 받음)


			-- D-2. 분기 2월차, 가동인원 카운트...----------------------------------------------------------------------------------------------------
			   select  a.사원코드, a.업적년월 가동년월, count(*) 건수
				 into #tmp_초회계약2  -- drop table #tmp_초회계약2
			   from Pay_증권번호별수수료 a (nolock)  
			   inner join #tmp_기준설계사 b on a.사원코드 = b.사원코드 and b.기준월도 = @분기년월2
			   where a.업적년월 between  convert(varchar(6),dateadd(m, -2, @분기년월2+'01'),112)  and @분기년월2
			     and left(a.계약일자,6) = a.업적년월 
				 group by a.사원코드, a.업적년월 

				 select distinct a.사원코드  --,  a.보험사코드, a.증권번호 --, 계약일자
				 	into #tmp_사원별추출2  -- drop table #tmp_사원별추출1
				   from #tmp_초회계약2 a
				    inner join #tmp_기준설계사 b on a.사원코드 = b.사원코드 and b.기준월도 = @분기년월2
                  -- (5142개 행이 영향을 받음)
				   

			   insert into 리스크_정기보고서_07_가동률_기준설계사(기준년도, 기준분기, 기준월도,사원코드,가동여부,등록사원코드)
			   select @기준년도,@기준분기,@분기년월2,a.사원코드, case when b.사원코드 is null then 'N' else 'Y' end 가동여부, 'admin'
			    from #tmp_기준설계사 a
			      left outer join #tmp_사원별추출2 b on b.사원코드 = a.사원코드  
			    where a.기준월도 = @분기년월2
			   -- (18359개 행이 영향을 받음)

			-- D-3. 분기 3월차, 가동인원 카운트...----------------------------------------------------------------------------------------------------
			   select  a.사원코드, a.업적년월 가동년월, count(*) 건수
				 into #tmp_초회계약3  -- drop table #tmp_초회계약2
			   from Pay_증권번호별수수료 a (nolock)  
			   inner join #tmp_기준설계사 b on a.사원코드 = b.사원코드 and b.기준월도 = @분기년월3
			   where a.업적년월 between  convert(varchar(6),dateadd(m, -2, @분기년월3+'01'),112)  and @분기년월3
			     and left(a.계약일자,6) = a.업적년월
			    group by a.사원코드, a.업적년월 

				 select distinct a.사원코드  --,  a.보험사코드, a.증권번호 --, 계약일자
				 	into #tmp_사원별추출3  -- drop table #tmp_사원별추출3
				   from #tmp_초회계약3 a
				    inner join #tmp_기준설계사 b on a.사원코드 = b.사원코드 and b.기준월도 =@분기년월3
                  -- (5223개 행이 영향을 받음)
				  

			   insert into 리스크_정기보고서_07_가동률_기준설계사(기준년도, 기준분기, 기준월도,사원코드,가동여부,등록사원코드)
			   select @기준년도, @기준분기, @분기년월3,a.사원코드, case when b.사원코드 is null then 'N' else 'Y' end 가동여부, 'admin'
			    from #tmp_기준설계사 a
			      left outer join #tmp_사원별추출3 b on b.사원코드 = a.사원코드  
			    where a.기준월도 =@분기년월3
			   -- (18359개 행이 영향을 받음)



			   -- D : 비가동설계사 ----------------------------------------------------------------------------------------------------

			   select 기준월도, count(distinct 사원코드) 비가동인원  
			    into  #tmp_비가동설계사수
			    from 리스크_정기보고서_07_가동률_기준설계사 a(nolock)
				where 기준년도 = @기준년도 
				  and 기준분기 = @기준분기
				  and 가동여부 = 'N'
				group by 기준월도 
				
				update a 
			       set 비가동설계사 = 비가동인원
			      from 리스크_정기보고서_07_가동률 a(nolock)
			     inner join #tmp_비가동설계사수 b on a.기준월도 = b.기준월도 
			    where a.기준년도 = @기준년도
			      and a.기준분기 = @기준분기 


         -- 5: 가동전환설계사 => 전월말 비가동 설계사(D) 중,, 당월 신계약실적이 1건 이상 발생한설계사
		    
			 create table #tmp_가동전환_사원별추출(
			   사원코드   varchar(10) ,
			   기준월도   varchar(6)
			 )

			-- 5-1. 전월말 비가동 자...1차월
			  select a.사원코드, 본부코드, 지점코드, 회차, 제휴사 as 보험사코드, 증권번호, 계약일자  
			    into #tmp_초회계약_가동전환1 -- drop table #tmp_초회계약_가동전환1
			    from 수수료상세_사원v a (nolock)  
			   inner join 리스크_정기보고서_07_가동률_기준설계사 b(nolock)
			               on b.기준년도= @이전분기_년도
						  and b.기준분기= @이전분기_분기 
						  and b.기준월도= @이전분기_월도 
						  and a.사원코드 = b.사원코드
						  and 가동여부 ='N'   
			   where a.업적년월= @분기년월1 
				  and a.수수료명 like '초회수수료%'
				  and a.수수료구분 = 'FC' 
				  and a.지급액 > 0 
				 -- (186291개 행이 영향을 받음) 
				  
				 delete -- select * 
				 from #tmp_초회계약_가동전환1
				  where 본부코드 =  '0000000767' -- 메가솔로몬은 회차를 볼것.
					and 회차 <> 1 
                 
				 insert into #tmp_가동전환_사원별추출
				 select distinct a.사원코드, @분기년월1 기준월도  
				   from #tmp_초회계약_가동전환1 a 

			-- 5-2. 전월말 비가동 자...2차월
				 
			  select a.사원코드, 본부코드, 지점코드, 회차, 제휴사 as 보험사코드, 증권번호, 계약일자  
			    into #tmp_초회계약_가동전환2  -- drop table #tmp_초회계약_가동전환2
			    from 수수료상세_사원v a (nolock)  
			   inner join 리스크_정기보고서_07_가동률_기준설계사 b (nolock)
			               on b.기준년도= @기준년도
						  and b.기준분기= @기준분기 
						  and b.기준월도= @분기년월1 
						  and a.사원코드 = b.사원코드
						  and 가동여부 ='N'   
			   where  a.업적년월= @분기년월2
				  and a.수수료구분 = 'FC' 
				  and a.수수료명 like '초회수수료%'
				  and a.지급액 > 0 
				 -- (186291개 행이 영향을 받음) 
				  
				 delete -- select * 
				 from #tmp_초회계약_가동전환2
				  where 본부코드 =  '0000000767' -- 메가솔로몬은 회차를 볼것.
					and 회차 <> 1 
                 
				 insert into #tmp_가동전환_사원별추출
				 select distinct a.사원코드, @분기년월2 기준월도  --,  a.보험사코드, a.증권번호 --, 계약일자 
				   from #tmp_초회계약_가동전환2 a 
                  -- 113 
      
	        -- 5-3. 전월말 비가동 자...3차월
				 
			  select a.사원코드, 본부코드, 지점코드, 회차, 제휴사 as 보험사코드, 증권번호, 계약일자  
			    into #tmp_초회계약_가동전환3  -- drop table #tmp_초회계약_가동전환3
			    from 수수료상세_사원v a (nolock)  
			   inner join 리스크_정기보고서_07_가동률_기준설계사 b(nolock) 
			               on b.기준년도= @기준년도
						  and b.기준분기= @기준분기 
						  and b.기준월도= @분기년월2 
						  and a.사원코드 = b.사원코드 
						  and 가동여부 ='N'   
			   where  a.업적년월= @분기년월3
				  and a.수수료명 like '초회수수료%'  
				  and a.수수료구분 = 'FC' 
				  and a.지급액 > 0 
				 -- (1183개 행이 영향을 받음)
				  
				 delete -- select * 
				 from #tmp_초회계약_가동전환3
				  where 본부코드 =  '0000000767' -- 메가솔로몬은 회차를 볼것.
					and 회차 <> 1 

			     insert into #tmp_가동전환_사원별추출
				 select distinct a.사원코드, @분기년월3 기준월도 
				   from #tmp_초회계약_가동전환3 a 
                  -- 148
             -------------------------------------------------------
				  
                select 기준월도, count(distinct 사원코드) 가동전환
				  into #tmp_가동전환수
				  from #tmp_가동전환_사원별추출
				  group by 기준월도 


				update a 
			       set 가동전환설계사 = 가동전환
			      from 리스크_정기보고서_07_가동률 a
			     inner join #tmp_가동전환수 b on a.기준월도 = b.기준월도 
			    where a.기준년도 = @기준년도
			      and a.기준분기 = @기준분기

           -- E : 설계사 가동률 ------------------------------------------------------------------------

		        update a 
			       set 설계사가동률 =  ((기준설계사 - 비가동설계사)*1.0  / 기준설계사*1.0 ) * 100 
			      from 리스크_정기보고서_07_가동률 a 
			    where a.기준년도 = @기준년도
			      and a.기준분기 = @기준분기

				 

     end

	 if @구분 = 's' begin   -- 조회....

	     select 기준월도, 월말등록설계사, 신규등록설계사, 기준설계사, 비가동설계사, 가동전환설계사, 설계사가동률  
		   from 리스크_정기보고서_07_가동률(nolock) 
		  where 기준년도 = @기준년도
		  --  and 기준분기 <= @기준분기 
		  --order by 기준분기, 기준월도 
		   union all

		   -- 1분기합
          select 기준분기+' 분기' as 기준월도, sum(월말등록설계사) , sum(신규등록설계사),sum(기준설계사), sum(비가동설계사),sum(가동전환설계사)
		         ,convert(numeric(7,2),Round((sum(기준설계사 - 비가동설계사)*1.0 / sum(기준설계사)*1.0) * 100  , 2,0)) as 가동률
		   from 리스크_정기보고서_07_가동률(nolock) 
		  where 기준년도 = @기준년도
            and 기준분기 = '1'
			group by 기준분기 
           union all

		  -- 2분기합
           select 기준분기+' 분기' as 기준월도, sum(월말등록설계사) , sum(신규등록설계사),sum(기준설계사), sum(비가동설계사),sum(가동전환설계사)
		         ,convert(numeric(7,2),Round((sum(기준설계사 - 비가동설계사)*1.0 / sum(기준설계사)*1.0) * 100  , 2,0)) as 가동률
		   from 리스크_정기보고서_07_가동률(nolock) 
		  where 기준년도 = @기준년도
            and 기준분기 = '2'
			group by 기준분기 
           union all

		 -- 3분기합
          select 기준분기+' 분기' as 기준월도, sum(월말등록설계사) , sum(신규등록설계사),sum(기준설계사), sum(비가동설계사),sum(가동전환설계사)
		         ,convert(numeric(7,2),Round((sum(기준설계사 - 비가동설계사)*1.0 / sum(기준설계사)*1.0) * 100  , 2,0)) as 가동률
		   from 리스크_정기보고서_07_가동률(nolock) 
		  where 기준년도 =@기준년도
            and 기준분기 = '3'
			group by 기준분기 
           union all

		 -- 4분기합
           select 기준분기+' 분기' as 기준월도, sum(월말등록설계사) , sum(신규등록설계사),sum(기준설계사), sum(비가동설계사),sum(가동전환설계사)
		         ,convert(numeric(7,2),Round((sum(기준설계사 - 비가동설계사)*1.0 / sum(기준설계사)*1.0) * 100  , 2,0)) as 가동률
		   from 리스크_정기보고서_07_가동률(nolock)  
		  where 기준년도 = @기준년도
            and 기준분기 = '4'
			group by 기준분기 
           union all

		-- 상반기합계
		 select '상반기' as 기준월도, sum(월말등록설계사) , sum(신규등록설계사),sum(기준설계사), sum(비가동설계사),sum(가동전환설계사)
		         ,convert(numeric(7,2),Round((sum(기준설계사 - 비가동설계사)*1.0 / sum(기준설계사)*1.0) * 100  , 2,0)) as 가동률
		   from 리스크_정기보고서_07_가동률(nolock)  
		  where 기준년도 = @기준년도
            and 기준분기 in ('1','2') 
          union all

		-- 하반기합계
		 select '하반기' as 기준월도,isnull(sum(월말등록설계사),0) , isnull(sum(신규등록설계사),0),isnull(sum(기준설계사),0), isnull(sum(비가동설계사),0),isnull(sum(가동전환설계사),0)
		         ,isnull(convert(numeric(7,2),Round((sum(기준설계사 - 비가동설계사)*1.0 / sum(기준설계사)*1.0) * 100  , 2,0)),0) as 가동률
		   from 리스크_정기보고서_07_가동률(nolock) 
		  where 기준년도 = @기준년도
            and 기준분기 in ('3','4') 
         union all

		-- 년간합계
		 select '연간' as 기준월도,isnull(sum(월말등록설계사),0) , isnull(sum(신규등록설계사),0),isnull(sum(기준설계사),0), isnull(sum(비가동설계사),0),isnull(sum(가동전환설계사),0)
		         ,isnull(convert(numeric(7,2),Round((sum(기준설계사 - 비가동설계사)*1.0 / sum(기준설계사)*1.0) * 100  , 2,0)),0) as 가동률
		   from 리스크_정기보고서_07_가동률(nolock) 
		  where 기준년도 = @기준년도

	 end
  /*
   -- drop table 리스크_정기보고서_07_가동률
  	create table 리스크_정기보고서_07_가동률( 
	기준년도            varchar(4) not null,
	기준분기			varchar(1) not null, 
	기준월도            varchar(6) not null,

    월말등록설계사      int default 0,
	신규등록설계사      int default 0,
	기준설계사          int default 0,
	비가동설계사        int default 0,
	가동전환설계사      int default 0,
    설계사가동률        numeric(7,1) default 0,
	 
	등록사원코드        varchar(10) not null,
	등록일자            datetime default getdate(),
	primary key(기준년도, 기준분기, 기준월도 )
	) 

	 
			   -- 당월 신계약이 없는 사원리스트
			   drop table 리스크_정기보고서_07_가동률_기준설계사
			   create table 리스크_정기보고서_07_가동률_기준설계사(
			   기준년도          varchar(4) not null,
			   기준분기          varchar(1) not null,
			   기준월도          varchar(6) not null,
			   사원코드          varchar(10) not null,
			   가동여부          varchar(1) default 'N',
			   등록사원코드      varchar(10) not null,
			   등록일자          datetime default getdate(),
			   primary key(기준년도, 기준분기, 기준월도,사원코드)
			   )
	*/