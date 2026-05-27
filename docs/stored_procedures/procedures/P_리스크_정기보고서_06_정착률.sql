
/*
   보고서 06 - 법인보험대리점 => 13월차 설계사 정착률
   IC,Kim
   2020.10.26

 조건 :  13월차 설계사 정착률 - 2020년 1월 산출 기준		
A	전년 동월 신규등록 설계사	생보, 손보 협회등록일 중 빠른 등록일자 기준으로 전년 동월 즉, 2019년 1월 등록자의 합계
B	A중 13월차 등록중인 설계사	2019년 1월 협회등록된 설계사 중 2020년 1월 현재 협회말소일이 없는 설계싸의 합계
C	정착등록설계사	"생보 : 2020년 1월 1건 이상 모집했거나 2019년 1월부터 2020년 1월 사이에 체결한 생보계약 중 계약상태가 정상인 계약이 10건 이상인 설계사
                     손보 : 2020년 1월 10건 이상 보집했거나 2019년 1월부터 2020년 1월 사이에 체결한 손보계약 중 계약상태가 정상인 계약이 5건 이상인 설계사 - 손보의 경우 일반, 자동차 포함"


   */
-- P_리스크_정기보고서_06_정착률  's','2020','3'
-- P_리스크_정기보고서_06_정착률  'i','2020','3','admin'  
-- P_리스크_정기보고서_06_정착률  'g','','','admin'
  
CREATE proc [dbo].[P_리스크_정기보고서_06_정착률]   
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
		 @전년_분기년월1 varchar(6),
		 @전년_분기년월2 varchar(6),
		 @전년_분기년월3 varchar(6),
		 @전년도 varchar(4)

  select @전년도 = convert(varchar(4),dateadd(yy,-1, @기준년도 ),112)

  if @기준분기 = '1' begin
      set @분기종료일 = @기준년도+'0331' 
	  set @분기T = @기준년도 +'03'
	  set @분기년월1 = @기준년도+'01'
	  set @분기년월2 = @기준년도+'02'
	  set @분기년월3 = @기준년도+'03'
	  set @전년_분기년월1 = @전년도+'01'
	  set @전년_분기년월2 = @전년도+'02'
	  set @전년_분기년월3 = @전년도+'03'

  end
  if @기준분기 = '2' begin
       set @분기종료일 = @기준년도+'0631' 
	   set @분기T = @기준년도 +'06'
	   set @분기년월1 = @기준년도+'04'
	   set @분기년월2 = @기준년도+'05'
	   set @분기년월3 = @기준년도+'06'
	   set @전년_분기년월1 = @전년도+'04'
	   set @전년_분기년월2 = @전년도+'05'
	   set @전년_분기년월3 = @전년도+'06'
  end
  if @기준분기 = '3' begin
        set @분기종료일 = @기준년도+'0931' 
	    set @분기T = @기준년도 +'09'
		set @분기년월1 = @기준년도+'07'
	    set @분기년월2 = @기준년도+'08'
	    set @분기년월3 = @기준년도+'09'
		set @전년_분기년월1 = @전년도+'07'
	    set @전년_분기년월2 = @전년도+'08'
	    set @전년_분기년월3 = @전년도+'09'
  end
  if @기준분기 = '4' begin
       set @분기종료일 = @기준년도+'1231' 
	   set @분기T = @기준년도 +'12'
	   set @분기년월1 = @기준년도+'10'
	   set @분기년월2 = @기준년도+'11'
	   set @분기년월3 = @기준년도+'12'
	   set @전년_분기년월1 = @전년도+'10'
	   set @전년_분기년월2 = @전년도+'11'
	   set @전년_분기년월3 = @전년도+'12'
  end

  set @분기F = @기준년도 +'0101'

	 
	if (@구분 = 'g') begin --- max 집계년월 --------------------------------------------------

		  SELECT TOP 1 MAX(A.년도) AS 최종년도, MAX(기준분기) AS 최종분기
			FROM 리스크_정기보고서_06_정착률 AS B(nolock)
		   INNER JOIN
			(SELECT TOP 1 MAX(기준년도) AS 년도 FROM 리스크_정기보고서_06_정착률(nolock)) AS A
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
		  where 입사일자 between @전년_분기년월1+'01' and @전년_분기년월3+'31'  -- 13회차... 
		    and 사원구분 = '001' -- 영업사원만  
			 
            -- 해당월 이후 협회등록일자대상자는 삭제...
			delete
			-- select *
			 from #tmp_대상자 where (기준입사일자 < @전년_분기년월1+'01' or 기준입사일자 > @전년_분기년월3+'31' ) or isdate(기준입사일자) = 0
  

            -- 기자료 삭제
			delete 리스크_정기보고서_06_정착률 where 기준년도 = @기준년도 and 기준분기 = @기준분기 

            -- 전월동월신규등록설계사 등록..
            insert into 리스크_정기보고서_06_정착률(기준년도, 기준분기, 기준월도, 전년동월설계사,등록사원코드)
            select @기준년도, @기준분기, left(기준입사일자, 6) 기준월도, count(*) 신규설계사, 'admin'
			 from #tmp_대상자 
			group by left(기준입사일자, 6)

		--	select * from 리스크_정기보고서_06_정착률

		
		--## B : A중 13월차 등록중인 설계사	2019년 1월 협회등록된 설계사 중 2020년 1월 현재 협회말소일이 없는 설계싸의 합계----------------------------------

		   select @기준년도 기준년도, @기준분기 as 기준분기, left(기준입사일자, 6) 기준월도, count(*) 등록중설계사 
		     into #tmp_등록중설계사
			 from #tmp_대상자 
			 where 재직구분 ='001' -- 등록(재직)중인 설계사.
			group by left(기준입사일자, 6)
			 
			update a
			   set 등록중인설계사 = b.등록중설계사
			  from 리스크_정기보고서_06_정착률 a
			  inner join #tmp_등록중설계사 b on a.기준년도 = b.기준년도 and a.기준분기 = b.기준분기 and a.기준월도 = b.기준월도 
			 where a.기준년도 = @기준년도
			   and a.기준분기 = @기준분기 
			     



	    --## C:	정착등록설계사	"생보 : 2020년 1월 1건 이상 모집했거나 2019년 1월부터 2020년 1월 사이에 체결한 생보계약 중 계약상태가 정상인 계약이 10건 이상인 설계사 ------------------------------
        --          손보 : 2020년 1월 10건 이상 모집했거나 2019년 1월부터 2020년 1월 사이에 체결한 손보계약 중 계약상태가 정상인 계약이 5건 이상인 설계사 - 손보의 경우 일반, 자동차 포함"

		-- C-1. 분기 첫월 1월기준... 생보->1건이상, 손보 -> 10건이상 

		-- 분기 1월차
			   select b.사원코드, 본부코드, 지점코드, 회차, 제휴사 as 보험사코드, 증권번호, 계약일자  
				into #tmp_초회계약1  -- drop table #tmp_초회계약1
			   from 수수료상세_사원v b (nolock)  
			   inner join #tmp_대상자 b2 on b.사원코드 = b2.사원코드 and b2.기준입사일자 like @전년_분기년월1+'%' and b2.재직구분 ='001'
			   where  b.수수료명 like '초회수수료%'  
				  and b.업적년월 = @분기년월1 -- '202001'  -- 분기월별...
				  and b.수수료구분 = 'FC' 
				  and b.지급액 > 0 
				 --(978개 행이 영향을 받음)   

				--  '0000000767' -- 메가솔로몬은 모든자료를 초회에 등록을 하기 때문에, 회차를 보자. ( 아닌거 삭제 )
				 delete from #tmp_초회계약1
				  where 본부코드 =  '0000000767' -- 메가솔로몬은 회차를 볼것.
					and 회차 <> 1
					-- 46
		 
				 update a set 계약일자 = left(계약일자,6) from #tmp_초회계약1 a 

				 select distinct a.사원코드,  a.보험사코드, a.증권번호 , 계약일자
					into #tmp_사원별추출1  -- drop table #tmp_사원별추출1
				   from #tmp_초회계약1 a
				   inner join #tmp_대상자 b on a.사원코드 = b.사원코드  
         
		 -- 분기 2월차...
				select b.사원코드, 본부코드, 지점코드, 회차, 제휴사 as 보험사코드, 증권번호, 계약일자  
				into #tmp_초회계약2  -- drop table #tmp_초회계약2
			   from 수수료상세_사원v b (nolock)  
			   inner join #tmp_대상자 b2 on b.사원코드 = b2.사원코드 and b2.기준입사일자 like @전년_분기년월2+'%' and b2.재직구분 ='001'
			   where  b.수수료명 like '초회수수료%'  
				  and b.업적년월 = @분기년월2  --'202002'  -- 분기월별...
				  and b.수수료구분 = 'FC' 
				  and b.지급액 > 0 
				 --(978개 행이 영향을 받음)   

				--  '0000000767' -- 메가솔로몬은 모든자료를 초회에 등록을 하기 때문에, 회차를 보자. ( 아닌거 삭제 )
				 delete from #tmp_초회계약2
				  where 본부코드 =  '0000000767' -- 메가솔로몬은 회차를 볼것.
					and 회차 <> 1
					-- 46
		 
				 update a set 계약일자 = left(계약일자,6) from #tmp_초회계약2 a 

				 select distinct a.사원코드,  a.보험사코드, a.증권번호 , 계약일자
					into #tmp_사원별추출2  -- drop table #tmp_사원별추출2
				   from #tmp_초회계약2 a
				   inner join #tmp_대상자 b on a.사원코드 = b.사원코드  
		  
		   -- 분기 3월차...
				select b.사원코드, 본부코드, 지점코드, 회차, 제휴사 as 보험사코드, 증권번호, 계약일자  
				into #tmp_초회계약3  -- drop table #tmp_초회계약3
			   from 수수료상세_사원v b (nolock)  
			   inner join #tmp_대상자 b2 on b.사원코드 = b2.사원코드 and b2.기준입사일자 like @전년_분기년월3+'%' and b2.재직구분 ='001'
			   where  b.수수료명 like '초회수수료%'  
				  and b.업적년월 = @분기년월3 -- '202003'  -- 분기월별...
				  and b.수수료구분 = 'FC' 
				  and b.지급액 > 0 
				 --(978개 행이 영향을 받음)   

				--  '0000000767' -- 메가솔로몬은 모든자료를 초회에 등록을 하기 때문에, 회차를 보자. ( 아닌거 삭제 )
				 delete from #tmp_초회계약3
				  where 본부코드 =  '0000000767' -- 메가솔로몬은 회차를 볼것.
					and 회차 <> 1
					-- 46
		 
				 update a set 계약일자 = left(계약일자,6) from #tmp_초회계약3 a 

				 select distinct a.사원코드,  a.보험사코드, a.증권번호 , 계약일자
					into #tmp_사원별추출3  -- drop table #tmp_사원별추출3
				   from #tmp_초회계약3 a
				   inner join #tmp_대상자 b on a.사원코드 = b.사원코드    


        -- C-1. 생보 : a. 분기해당월(13월차)에 1건이상 계약존재여부 , 손보 : 10 건이상 모집여부
		   -- drop table #tmp_분기월별정착여부
		   create table #tmp_분기월별정착여부(
		     기준년월    varchar(6),
			 구분        varchar(10),
		     사원코드    varchar(10), 
			 모집건      int default 0,
			 유지건      int default 0
		    )
           -- 분기 1월차
           insert into #tmp_분기월별정착여부
		   select @전년_분기년월1 기준년월, '생보' 구분, 사원코드,  count(*) 당월계약건수,0
		     from #tmp_사원별추출1 
		     where left(보험사코드,4) ='ISR1' 
			   and 계약일자 = @분기년월1 -- '202001'
			 group by 사원코드 

			insert into #tmp_분기월별정착여부
		   select @전년_분기년월1 기준년월,'손보' 구분,사원코드,  count(*) 당월계약건수,0
		     from #tmp_사원별추출1 
		     where left(보험사코드,4) ='ISR2' 
			   and 계약일자 = @분기년월1  --'202001'
			 group by 사원코드  
			 having count(*) >= 10

			 -- 분기 2월차
           insert into #tmp_분기월별정착여부
		   select @전년_분기년월2 기준년월, '생보' 구분, 사원코드,  count(*) 당월계약건수,0
		     from #tmp_사원별추출2
		     where left(보험사코드,4) ='ISR1' 
			   and 계약일자 = @분기년월2  --'202002'
			 group by 사원코드 

			insert into #tmp_분기월별정착여부
		   select @전년_분기년월2 기준년월,'손보' 구분,사원코드,  count(*) 당월계약건수,0
		     from #tmp_사원별추출2
		     where left(보험사코드,4) ='ISR2' 
			   and 계약일자 = @분기년월2  --'202002'
			 group by 사원코드  
			 having count(*) >= 10

			 -- 분기 3월차
           insert into #tmp_분기월별정착여부
		   select @전년_분기년월3 기준년월, '생보' 구분, 사원코드,  count(*) 당월계약건수,0
		     from #tmp_사원별추출3 
		     where left(보험사코드,4) ='ISR1' 
			   and 계약일자 = @분기년월3 -- '202003'
			 group by 사원코드 

			insert into #tmp_분기월별정착여부
		   select @전년_분기년월3 기준년월,'손보' 구분,사원코드,  count(*) 당월계약건수,0
		     from #tmp_사원별추출3 
		     where left(보험사코드,4) ='ISR2' 
			   and 계약일자 = @분기년월3 -- '202003'
			 group by 사원코드  
			 having count(*) >= 10
 
		 
		 -- C-2. "생보 :  2019년 1월부터 2020년 1월 사이에 체결한 생보계약 중 계약상태가 정상인 계약이 10건 이상인 설계사
		 --       손보 :  2019년 1월부터 2020년 1월 사이에 체결한 손보계약 중 계약상태가 정상인 계약이 5건 이상인 설계사 - 손보의 경우 일반, 자동차 포함"
		   
		   -- 분기 1월차
		    select distinct a.사원코드, a.제휴사 as 보험사코드 , 증권번호 
			   into #tmp_유지계약1   -- drop table #tmp_유지계약1
			   from 수수료상세_사원v a
			    inner join #tmp_대상자 b on a.사원코드 = b.사원코드 and b.기준입사일자 like @전년_분기년월1+'%' and b.재직구분 ='001'
			  where a.업적년월 = @분기년월1 --'202001' 
			    and a.수수료구분 = 'FC' 
				and left(a.계약일자,6) between @전년_분기년월1 and @분기년월1  --'201901' and '202001'
				and a.수수료명 in ('유지수수료','유지수수료FC') 
				and a.지급액 > 0 
			-- (5165개 행이 영향을 받음)

			insert into #tmp_분기월별정착여부(기준년월, 구분, 사원코드, 유지건)
			select @전년_분기년월1, '생보', 사원코드  , count(*) 건수
			 from #tmp_유지계약1
			 where left(보험사코드,4) ='ISR1'  -- 생보
			 group by 사원코드 
			 having count(*) >= 10

			 insert into #tmp_분기월별정착여부(기준년월, 구분, 사원코드, 유지건)
			select @전년_분기년월1, '손보', 사원코드  , count(*) 건수
			 from #tmp_유지계약1
			 where left(보험사코드,4) ='ISR2'  -- 손보
			 group by 사원코드 
			 having count(*) >= 5

			    -- 분기 2월차
		    select distinct a.사원코드, a.제휴사 as 보험사코드 , 증권번호 
			   into #tmp_유지계약2   -- drop table #tmp_유지계약2
			   from 수수료상세_사원v a
			    inner join #tmp_대상자 b on a.사원코드 = b.사원코드 and b.기준입사일자 like @전년_분기년월2+'%' and b.재직구분 ='001'
			  where a.업적년월 = @분기년월2 --'202002' 
			    and a.수수료구분 = 'FC' 
				and left(a.계약일자,6) between @전년_분기년월2 and @분기년월2 -- '201902' and '202002'
				and a.수수료명 in ('유지수수료','유지수수료FC') 
				and a.지급액 > 0 
			-- (5165개 행이 영향을 받음)

			insert into #tmp_분기월별정착여부(기준년월, 구분, 사원코드, 유지건)
			select @전년_분기년월2, '생보', 사원코드  , count(*) 건수
			 from #tmp_유지계약2
			 where left(보험사코드,4) ='ISR1'  -- 생보
			 group by 사원코드 
			 having count(*) >= 10

			 insert into #tmp_분기월별정착여부(기준년월, 구분, 사원코드, 유지건)
			select @전년_분기년월2, '손보', 사원코드  , count(*) 건수
			 from #tmp_유지계약2
			 where left(보험사코드,4) ='ISR2'  -- 손보
			 group by 사원코드 
			 having count(*) >= 5

			    -- 분기 3월차
		    select distinct a.사원코드, a.제휴사 as 보험사코드 , 증권번호 
			   into #tmp_유지계약3   -- drop table #tmp_유지계약3
			   from 수수료상세_사원v a
			    inner join #tmp_대상자 b on a.사원코드 = b.사원코드 and b.기준입사일자 like @전년_분기년월3+'%' and b.재직구분 ='001'
			  where a.업적년월 = @분기년월3  --'202003' 
			    and a.수수료구분 = 'FC' 
				and left(a.계약일자,6) between @전년_분기년월3 and @분기년월3 -- '201903' and '202003'
				and a.수수료명 in ('유지수수료','유지수수료FC') 
				and a.지급액 > 0 
			-- (3384개 행이 영향을 받음)

			insert into #tmp_분기월별정착여부(기준년월, 구분, 사원코드, 유지건)
			select @전년_분기년월3, '생보', 사원코드  , count(*) 건수
			 from #tmp_유지계약3
			 where left(보험사코드,4) ='ISR1'  -- 생보
			 group by 사원코드 
			 having count(*) >= 10

			 insert into #tmp_분기월별정착여부(기준년월, 구분, 사원코드, 유지건)
			select @전년_분기년월3, '손보', 사원코드  , count(*) 건수
			 from #tmp_유지계약3
			 where left(보험사코드,4) ='ISR2'  -- 손보
			 group by 사원코드 
			 having count(*) >= 5


         ---- 결과
		    
			update a set 정착등록설계사 = b.정착인원
		      from 리스크_정기보고서_06_정착률 a
			inner join (
			 select  기준년월, count( distinct 사원코드) 정착인원  
			   from #tmp_분기월별정착여부
			  group by 기준년월 ) b on a.기준월도 = b.기준년월
			where a.기준년도 = @기준년도 --'2020'
			  and a.기준분기 = @기준분기


		    update a set 정착률 =  (정착등록설계사*1.0 / 전년동월설계사*1.0) * 100 
			 from 리스크_정기보고서_06_정착률 a
			 where 기준년도 = @기준년도
			   and 기준분기 = @기준분기
			    

     end

	 if @구분 = 's' begin   -- 조회....

	       declare @MSG varchar(100)
		   if not exists( select 1 from 리스크_정기보고서_06_정착률 (nolock)  where 기준년도 = @기준년도   and 기준분기 = @기준분기) 
			BEGIN
					SET @MSG = '[' + @기준년도 +  '-'+@기준분기+'분기] 아직 자료생성이 되지 않았습니다.';

					RAISERROR(@MSG,16,-1)
					RETURN
			END

	     select 기준월도, 전년동월설계사, 등록중인설계사,정착등록설계사,정착률
		   from 리스크_정기보고서_06_정착률 
		  where 기준년도 = @기준년도
		  --order by 기준분기, 기준월도 
		   union all

		   -- 1분기합
          select 기준분기+' 분기' as 기준월도, sum(전년동월설계사) , sum(등록중인설계사),sum(정착등록설계사), 
		         convert(numeric(7,2),Round((sum(정착등록설계사)*1.0 / sum(전년동월설계사)*1.0) * 100  , 2,0)) as 정착률
		   from 리스크_정기보고서_06_정착률 
		  where 기준년도 = @기준년도
            and 기준분기 = '1'
			group by 기준분기 
           union all

		  -- 2분기합
          select 기준분기+' 분기' as 기준월도, sum(전년동월설계사) , sum(등록중인설계사),sum(정착등록설계사), 
		         convert(numeric(7,2),Round((sum(정착등록설계사)*1.0 / sum(전년동월설계사)*1.0) * 100  , 2,0)) as 정착률
		   from 리스크_정기보고서_06_정착률 
		  where 기준년도 = @기준년도
            and 기준분기 = '2'
			group by 기준분기 
           union all

		 -- 3분기합
          select 기준분기+' 분기' as 기준월도, sum(전년동월설계사) , sum(등록중인설계사),sum(정착등록설계사), 
		         convert(numeric(7,2),Round((sum(정착등록설계사)*1.0 / sum(전년동월설계사)*1.0) * 100  , 2,0)) as 정착률
		   from 리스크_정기보고서_06_정착률 
		  where 기준년도 = @기준년도 
            and 기준분기 = '3'
			group by 기준분기 
           union all

		 -- 4분기합
          select 기준분기+' 분기' as 기준월도, sum(전년동월설계사) , sum(등록중인설계사),sum(정착등록설계사), 
		         convert(numeric(7,2),Round((sum(정착등록설계사)*1.0 / sum(전년동월설계사)*1.0) * 100  , 2,0)) as 정착률
		   from 리스크_정기보고서_06_정착률 
		  where 기준년도 = @기준년도
            and 기준분기 = '4'
			group by 기준분기 
           union all

		-- 상반기합계
		 select '상반기' as 기준월도, sum(전년동월설계사) , sum(등록중인설계사),sum(정착등록설계사), 
		         convert(numeric(7,2),Round((sum(정착등록설계사)*1.0 / sum(전년동월설계사)*1.0) * 100  , 2,0)) as 정착률
		   from 리스크_정기보고서_06_정착률 
		  where 기준년도 = @기준년도 
            and 기준분기 in ('1','2') 
          union all

		-- 하반기합계
		 select '하반기' as 기준월도, isnull(sum(전년동월설계사),0) , isnull(sum(등록중인설계사),0), isnull(sum(정착등록설계사),0), 
		         isnull(convert(numeric(7,2),Round((sum(정착등록설계사)*1.0 / sum(전년동월설계사)*1.0) * 100  , 2,0)),0) as 정착률
		 from 리스크_정기보고서_06_정착률 
		 where 기준년도 = @기준년도
            and 기준분기 in ('3','4') 
         union all

		-- 년간합계
		 select '연간' as 기준월도, sum(전년동월설계사) , sum(등록중인설계사),sum(정착등록설계사), 
		         convert(numeric(7,2),Round((sum(정착등록설계사)*1.0 / sum(전년동월설계사)*1.0) * 100  , 2,0)) as 정착률
		 from 리스크_정기보고서_06_정착률 
		 where 기준년도 = @기준년도

	 end
   /*
   -- drop table 리스크_정기보고서_06_정착률
  	create table 리스크_정기보고서_06_정착률( 
	기준년도            varchar(4) not null,
	기준분기			varchar(1) not null, 
	기준월도            varchar(6) not null,

    전년동월설계사      int default 0,
	등록중인설계사      int default 0,
	정착등록설계사      int default 0,
	정착률              numeric(7,2) default 0,
	 
	등록사원코드        varchar(10) not null,
	등록일자            datetime default getdate(),
	primary key(기준년도, 기준분기, 기준월도 )
	)
	 */
