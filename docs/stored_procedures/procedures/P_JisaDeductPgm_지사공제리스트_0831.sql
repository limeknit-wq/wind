/*
  지사공제 항목별집계,  기타공제1,기타공제2
  select * from 지사공제_기타공제_항목관리 
  작성일 : 2016.04.05
  작업자 : IC,kim

  -- 기타공제1
  P_JisaDeductPgm_지사공제리스트 '201510','1','','120006'

  -- 기타공제2
  P_JisaDeductPgm_지사공제리스트 '201603','3','','120006'

  EXEC P_JisaDeductPgm_지사공제리스트 '201603','3','0000000001','120006',''

  select * from 점포마스터 
   
*/
create proc [dbo].[P_JisaDeductPgm_지사공제리스트_0831]
  @마감년월   nvarchar(6)  = '',
  @공제구분   nvarchar(1) = '1',  -- 1:기타공제1, 2:기타공제2, 3:전체
  @점포코드   nvarchar(10) = '',  -- 보류...
  @등록사원코드 nvarchar(10) = '',
  @집계여부   nvarchar(1) = ''    -- T:집계, F:집계삭제
as
 set nocount on

 if @등록사원코드 = '' set @등록사원코드 = 'ADMIN'

  -- 작업용 임시테이블 생성
  -- drop table #tmp_기타공제
  create table #tmp_기타공제(
  구분         nvarchar(50) null,
  공제항목명   nvarchar(50) null,
  점포코드     nvarchar(10) null,
  공제코드     nvarchar(10) null,
  공제액       numeric(18,0) default 0
  )

  if(@집계여부 = 'F') begin
      if (@마감년월 >= '201602') begin 
		      delete 지사공제_기타공제내역 where 업적년월 = @마감년월
			         and 공제구분 like ( case when @공제구분='3' then '%' else @공제구분+'%' end)
      end
  end

  if (@공제구분 in ( '1','3') and @집계여부 = 'T') begin ---- 기타공제1 집계-----------------------------------------------------------------

			insert into #tmp_기타공제
			select 구분,공제항목명,지점,공제코드,sum(공제액) 공제액 
		    from (
				select '기타공제1' 구분,C.공제항목명 ,
						(case when aa.지점합산여부 = 'T' then aa.직할점포코드 else aa.점포코드 end) 지점,
					   c.공제_항목코드 공제코드, a.공제액   
				  from 지사공제_기타공제1_기타항목 a left outer join 점포마스터 aa on aa.점포코드 = a.지점,
					   지사공제_기타공제_항목관리 b, 
					   지사공제_기타공제_항목관리 c,
					   점포마스터v d
				 where a.항목구분 = b.공제_상세코드
				   and b.공제_대분류코드 = 'C'
				   and c.공제_항목코드 = b.공제_항목코드
				   and c.공제_상세코드 = '*'
				   and left(a.신청일자,6) =  @마감년월
				   and a.지사 = d.점포코드
				   --order by C.공제_항목코드 
				   --group by b.점포코드,b.직할점포코드,b.지점합산여부
                ) AA
			   group by 구분,공제항목명,지점,공제코드
			  -- order by 공제_항목코드 

		 -- 1-2. 상조용품 : B001
		  -- select * from 지사공제_기타공제_항목관리 where 공제_대분류코드 = 'B' and 공제항목코드 <> '*' --and 공제항목코드 ='C001001'
		  insert into #tmp_기타공제
		  select 구분,공제항목명,지점,공제코드,sum(공제액) 공제액 
		  from (
			  select '기타공제1' 구분,'상조용품' 공제항목명,
					 (case when b.지점합산여부 = 'T' then b.직할점포코드 else b.점포코드 end) 지점
			  ,'B001' 공제코드,sum(공제대상금액) as 공제액
				from 지사공제_기타공제1_상조용품 a
				  left outer join 점포마스터 b on b.점포코드 = a.지점
			   where left(a.신청일자,6) = @마감년월
			   group by b.점포코드,b.직할점포코드,b.지점합산여부
		     ) AA
		   group by 구분,공제항목명,지점,공제코드


		 -- 1-3. 증권파일 : B002
		  -- select * from 지사공제_기타공제_항목관리 where 공제_대분류코드 = 'B' and 공제항목코드 <> '*' --and 공제항목코드 ='C001001'
		  insert into #tmp_기타공제 
		  select 구분,공제항목명,지점,공제코드,sum(공제액) 공제액 
		  from (
			  select '기타공제1' 구분,'증권파일' 공제항목명,
					 (case when b.지점합산여부 = 'T' then b.직할점포코드 else b.점포코드 end) 지점, 
					 'B002' 공제코드,isnull(적립금사용액,0) as 공제액
				from 지사공제_기타공제1_증권파일 a
				 left outer join 점포마스터 b on b.점포코드 = a.지점
			   where left(a.신청일자,6) = @마감년월
			   --group by b.점포코드,b.직할점포코드,b.지점합산여부
		   ) AA
		   group by 구분,공제항목명,지점,공제코드
       

		 -- 1-4. 화재보험 : B003
		  -- select * from 지사공제_기타공제_항목관리 where 공제_대분류코드 = 'B' and 공제항목코드 <> '*' --and 공제항목코드 ='C001001'
		  insert into #tmp_기타공제
		   select 구분,공제항목명,지점,공제코드,sum(공제액) 공제액 
		  from (
			  select '기타공제1' 구분,'화재보험' 공제항목명,
			         (case when b.지점합산여부 = 'T' then b.직할점포코드 else b.점포코드 end) 지점, 
			         'B003' 공제코드,isnull(보험료공제액,0) as 공제액
				from 지사공제_기타공제1_화재보험 a
				left outer join 점포마스터 b on b.점포코드 = a.지점
			   where left(a.신청일자,6) = @마감년월
			   --group by b.점포코드,b.직할점포코드,b.지점합산여부
           ) AA
		   group by 구분,공제항목명,지점,공제코드


		-- 2. 홍보물공제 - 기타공제1
		 insert into #tmp_기타공제
		 select 구분,공제항목명,지점,공제코드,sum(공제액) 공제액 
		 from (
			 select  '기타공제1' 구분,C.공제항목명, 
					 --a.CD_COMPANY 지사, 
					 (case when aa.지점합산여부 = 'T' then aa.직할점포코드 else aa.점포코드 end) 지점, 
					 c.공제_항목코드 공제코드,  
					 sum((case when isnull(a.NO_REQUEST,1) = 0 then 1 else isnull(a.NO_REQUEST,1) end) * isnull(b.단가,1)) as 공제액 
				from IS_BROCHURE a left outer join 점포마스터 aa on aa.점포코드 = a.CD_COMPANY,
					 지사공제_기타공제_항목관리 b, 
					 지사공제_기타공제_항목관리 c 
				where a.ACCYYMM = @마감년월
				  and a.CD_BROCHURE = b.공제_상세코드	 
				  and b.공제_대분류코드 = 'A'
				  and c.공제_항목코드 = b.공제_항목코드
				  and c.공제_상세코드 = '*'	   
				  group by C.공제항목명,a.CD_COMPANY, c.공제_항목코드, aa.점포코드, aa.직할점포코드, aa.지점합산여부
			) AA
			group by 구분,공제항목명,지점,공제코드
			 

		 -- FP이행보증보험 - 기타공제1
		 insert into #tmp_기타공제
		 select 구분,공제항목명,지점,공제코드,sum(공제액) 공제액 
		  from (
		  select '기타공제1' 구분,'FP이행보증보험' 공제항목명,
		         (case when b.지점합산여부 = 'T' then b.직할점포코드 else b.점포코드 end) 지점, 
				 'E001' 공제코드, isnull(보험료,0)  공제액 
		     from 사원_FP입보관리 a
			 left outer join 점포마스터 b on b.점포코드 = a.소속지점코드
			where a.송금월 = @마감년월
			  and a.송금상태 = 'T'
          ) AA
		   group by 구분,공제항목명,지점,공제코드


         
		   delete 지사공제_기타공제내역 where 업적년월 = @마감년월 
		      and 공제구분 like ( case when @공제구분='3' then '%' else @공제구분+'%' end) --and 마감여부 <> 'T' 
		 

 end
 
if (@공제구분 in ('2','3') and @집계여부 = 'T') begin   -- 기타공제2 집계 --------------------------------------------------------------
         
           delete 지사공제_기타공제내역 where 업적년월 = @마감년월 
		       and 공제구분 like ( case when @공제구분='3' then '%' else @공제구분+'%' end)

		-- 기타공제2 - 선지급
		  --select * from 지사공제_선지급등록
		  insert into #tmp_기타공제 
		  select 구분,공제항목명,지점,공제코드,sum(공제액) 공제액 
		  from (
			  select '기타공제2' 구분,'선지급이자' 공제항목명,
					 (case when b.지점합산여부 = 'T' then b.직할점포코드 else b.점포코드 end) 지점, 
					 'D003' 공제코드,isnull(금월공제액,0) 공제액 
		 		from 지사공제_선지급상환등록_이자 a 
				 left outer join 점포마스터 b on b.점포코드 = a.점포코드
			   where left(a.차입상환일,6) =  @마감년월
           ) AA
		   group by 구분,공제항목명,지점,공제코드

		-- 기타공제2 - 기타..., 지사간대체공제, 추가공제,
		  insert into #tmp_기타공제 
		  select 구분,공제항목명,지점,공제코드,sum(공제액) 공제액 
		  from (
			  select '기타공제2' 구분,b.공제항목명,
					 (case when aa.지점합산여부 = 'T' then aa.직할점포코드 else aa.점포코드 end) 지점, 
					 a.항목구분 공제코드,
					 isnull(공제금액,0) 공제액
				from 지사공제_기타공제2 a 
					 left outer join 점포마스터 aa on aa.점포코드 = a.점포코드,
					 지사공제_기타공제_항목관리 b
			   where a.업적년월 = @마감년월
				 and a.항목구분 = b.공제_항목코드
				 and b.공제_상세코드 = '*'
			 ) AA
		   group by 구분,공제항목명,지점,공제코드


  end
 
 	
 if (@공제구분 in ('1','2','3')) begin  -- 결과조회
    
	  if(@집계여부='T') begin	   
        -- 기타공제 등록
         insert into 지사공제_기타공제내역(업적년월,점포코드,공제_항목코드,공제구분,공제금액,등록사원코드)
		   select @마감년월, a.점포코드,a.공제코드,(case when a.구분='기타공제1' then '1' else '2' end),a.공제액,@등록사원코드
			 from #tmp_기타공제 a, 지사공제_기타공제_항목관리 b , 점포마스터_시점별V c
			where a.공제코드 = b.공제_항목코드
			  and a.점포코드 = c.점포코드
			  and b.공제_상세코드 = '*'
			  and @마감년월 between c.시작년월 and c.종료년월 
       end
	   
	  select c.점포명,b.공제항목명, c.순서3,a.* 
	    into #tmp_결과
		from 지사공제_기타공제내역 a
		inner join 지사공제_기타공제_항목관리 b on a.공제_항목코드 = b.공제_항목코드 and b.공제_상세코드 = '*'
		inner join F_ORG_TopDown_과거시점조직연동(@점포코드,@마감년월) c on a.점포코드 = c.점포코드 --and @마감년월 between left(c.시작일,6) and left(c.종료일,6) 
		where a.업적년월 =@마감년월
          and a.공제구분 like ( case when @공제구분='3' then '%' else @공제구분+'%' end)
		 
		 

		 --//////////  화면 출력용...만들기 //////////////////////////////////////////////////////////////////////////////////////////////////////

		 declare @필드_공제항목명 nvarchar(50),@공제구분값 nvarchar(1), @필드명 nvarchar(50),
		         @sum_SQL nvarchar(1000),@sum_total nvarchar(1000),@쿼리 nvarchar(max),@쿼리2 nvarchar(max)
		 set @sum_SQL = ''
		 set @sum_total = ''

		 DECLARE BB CURSOR FOR

		   select distinct 공제항목명,공제구분 from #tmp_결과 order by 공제구분 
		   

		 OPEN BB;
       	 	  
		   FETCH BB INTO  @필드_공제항목명,@공제구분값
       	     
		   while @@fetch_status <> -1
		   begin          
		         if(@공제구분값='2') set @필드명 = @필드_공제항목명+'(기타2)'
				 else set @필드명 = @필드_공제항목명
				   
				 set @sum_SQL = @sum_SQL + ' , sum(case when 공제항목명 = '''+@필드_공제항목명+''' then 공제금액 else 0   end) as '''+replace(@필드명,''' ''','''')+''''
				 -- 합계
				 set @sum_total = @sum_total + ' sum(case when 공제항목명 = '''+@필드_공제항목명+''' then 공제금액 else 0   end)+'

			  FETCH BB INTO  @필드_공제항목명,@공제구분값
		   end
       	     
		   CLOSE BB;
		   deallocate BB;  	   	    
		   select @쿼리 = 'select 점포명,순서3 '+@sum_SQL+','+ @sum_total+' 0 as 점포합계 from #tmp_결과 group by 점포명,순서3 '
		   -- 하단, 전체합계
		   select @쿼리2 = 'select '''', 0 순서3 '+@sum_SQL+','+ @sum_total+' 0 as 점포합계 from #tmp_결과  order by 순서3'

		    exec (@쿼리+' union '+ @쿼리2) 
		   --print (@쿼리+' union '+ @쿼리2) 

  end


  /*

    select c.점포명,b.공제항목명, c.순서3,a.* 
	    into #tmp_결과
		from 지사공제_기타공제내역 a
		inner join 지사공제_기타공제_항목관리 b on a.공제_항목코드 = b.공제_항목코드 and b.공제_상세코드 = '*'
		inner join F_ORG_TopDown_과거시점조직연동('0000000001','201603') c on a.점포코드 = c.점포코드 --and @마감년월 between left(c.시작일,6) and left(c.종료일,6) 
		where a.업적년월 = '201603'
         -- and a.공제구분 like ( case when @공제구분='3' then '%' else @공제구분+'%' end)

  select 점포명  , 순서3,
                   sum(case when 공제항목명 = '등기비' then 공제금액 else 0   end) as '등기비' , 
                   sum(case when 공제항목명 = '사용인감' then 공제금액 else 0   end) as '사용인감' , 
				   sum(case when 공제항목명 = '상조용품' then 공제금액 else 0   end) as '상조용품' , 
				   sum(case when 공제항목명 = '위촉계약서' then 공제금액 else 0   end) as '위촉계약서' , 
				   sum(case when 공제항목명 = '증권파일' then 공제금액 else 0   end) as '증권파일' , 
				   sum(case when 공제항목명 = 'FP활동계획서' then 공제금액 else 0   end) as 'FP활동계획서' , 
				   sum(case when 공제항목명 = 'OTP' then 공제금액 else 0   end) as 'OTP' , 
				   sum(case when 공제항목명 = '선지급' then 공제금액 else 0   end) as '선지급(기타2)' , 
				   sum(case when 공제항목명 = '지사간대체공제' then 공제금액 else 0   end) as '지사간대체공제(기타2)' , 
				   sum(case when 공제항목명 = '추가공제' then 공제금액 else 0   end) as '추가공제(기타2)',
				    
				   sum(case when 공제항목명 = '등기비' then 공제금액 else 0   end)
				 + sum(case when 공제항목명 = '사용인감' then 공제금액 else 0   end)
				 + sum(case when 공제항목명 = '상조용품' then 공제금액 else 0   end)
				 + sum(case when 공제항목명 = '위촉계약서' then 공제금액 else 0   end)
				 + sum(case when 공제항목명 = '증권파일' then 공제금액 else 0   end)
				 + sum(case when 공제항목명 = 'FP활동계획서' then 공제금액 else 0   end)
				 + sum(case when 공제항목명 = 'OTP' then 공제금액 else 0   end)
				 + sum(case when 공제항목명 = '선지급' then 공제금액 else 0   end)
				 + sum(case when 공제항목명 = '지사간대체공제' then 공제금액 else 0   end)
				 + sum(case when 공제항목명 = '추가공제' then 공제금액 else 0   end)
				 + 0 as 점포합계 
		    from #tmp_결과 
		   group by 점포명  ,순서3

		   
		   union 
		   
		   select '' ,0 순서3, 
		                sum(case when 공제항목명 = '등기비' then 공제금액 else 0   end) as '등기비' , 
		                sum(case when 공제항목명 = '사용인감' then 공제금액 else 0   end) as '사용인감' , 
						sum(case when 공제항목명 = '상조용품' then 공제금액 else 0   end) as '상조용품' , 
						sum(case when 공제항목명 = '위촉계약서' then 공제금액 else 0   end) as '위촉계약서' , 
						sum(case when 공제항목명 = '증권파일' then 공제금액 else 0   end) as '증권파일' , 
						sum(case when 공제항목명 = 'FP활동계획서' then 공제금액 else 0   end) as 'FP활동계획서' , 
						sum(case when 공제항목명 = 'OTP' then 공제금액 else 0   end) as 'OTP' , 
						sum(case when 공제항목명 = '선지급' then 공제금액 else 0   end) as '선지급(기타2)' , 
						sum(case when 공제항목명 = '지사간대체공제' then 공제금액 else 0   end) as '지사간대체공제(기타2)' , 
						sum(case when 공제항목명 = '추가공제' then 공제금액 else 0   end) as '추가공제(기타2)', 
						sum(case when 공제항목명 = '등기비' then 공제금액 else 0   end)
					  + sum(case when 공제항목명 = '사용인감' then 공제금액 else 0   end)
					  + sum(case when 공제항목명 = '상조용품' then 공제금액 else 0   end)
					  + sum(case when 공제항목명 = '위촉계약서' then 공제금액 else 0   end)
					  + sum(case when 공제항목명 = '증권파일' then 공제금액 else 0   end)
					  + sum(case when 공제항목명 = 'FP활동계획서' then 공제금액 else 0   end)
					  + sum(case when 공제항목명 = 'OTP' then 공제금액 else 0   end)
					  + sum(case when 공제항목명 = '선지급' then 공제금액 else 0   end)
					  + sum(case when 공제항목명 = '지사간대체공제' then 공제금액 else 0   end)
					  + sum(case when 공제항목명 = '추가공제' then 공제금액 else 0   end)
					  + 0 as 점포합계
				 from #tmp_결과  
            order by 순서3

			*/
