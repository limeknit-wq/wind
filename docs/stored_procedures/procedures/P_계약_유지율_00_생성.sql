/*
-- 유지율 정리
 1. 회차별 확정 유지율 ( ~36회차까지)
    ex) 현재, 1월기준일때,  2019-10 월부터 집계됨....
	    3개월차=> 실효예정, 4개월차부터 -> 실효

 2. 기준  ----------------------------------------------------------------------------
    - 월납P , 본사관리 계약기준
	- 비월납 => 분납/분납개월수
	- 일시납 => 1% 반영(X) => 제외함.
	- 대상건(계약상태) : 정상, 실효, 해약, 해지 건 기준
	- 계약월도, 미유지회차 
	- 모집고, 유지고  => 계약마스터..납입보험료 (실납입보험료)
	- 농협생보( 실효 + 1개월 )
	- 모집인기준
	- 2,4,7,13,14,18,19,24,25 회차별
	- 2~6회, 2~13회, 2~19회, 2~25회
	* 모집고 = (계약상태 정상, 실효, 해약, 해지) / 유지고 = (계약상태 정상)
	* 각 월 수금마감 데이터 업로드 이후 시점(15일 이후) 확정값 누적
    * 청철, 민원해지, 품보해지 - 모수에서도 제외 방법 고민 필요 (반영안됨)
  ------------------------------------------------------------------------------------
  
   select * from 계약_유지율_01_기초자료       where 산출년월 = '201912'
   select * from 계약_유지율_02_보험사항목별   where 산출년월 = '201912'
   select * from 계약_유지율_03_보험사별       where 산출년월 = '201912'

   P_계약_유지율_00_생성 '201912'
   P_계약_유지율_00_생성 '202001'
   P_계약_유지율_00_생성 '202101'
   -- 50 초..
  */
  
   -- 산출년월 : 2020-01 => 2019-10 월이 2 회차임. ,  계약시작일 : 2016-12-01, 36회차.
    
   -- ,(@산출후년 - ISNULL(YEAR(G.수정계약일자), YEAR(G.계약일자))) * 12 + @산출후월 - ISNULL(MONTH(G.수정계약일자), MONTH(G.계약일자)) AS 확정경과회차
  

 CREATE proc [dbo].[P_계약_유지율_00_생성]
 @산출년월   varchar(6) = ''

 as 

  set nocount on;
  declare @확정_계약시작일자  varchar(8) =   CONVERT(VARCHAR(8), DATEADD(month, -36, dateadd(m,-3,@산출년월+'01')), 112),
          @확정_계약종료일자  varchar(8) =   CONVERT(VARCHAR(8), DATEADD(DAY,   -1,  dateadd(m,-2,@산출년월+'01')), 112)

  delete 계약_유지율_01_기초자료 where 산출년월 = @산출년월 
   
   -- 1. 기초자료 셋팅 ---------------------------------
  insert into 계약_유지율_01_기초자료(산출년월,보험사코드, 증권번호, 모집사원코드, 계약일자, 계약상태, 
                                   원보험료, 월납P, 납입주기, 최종납입월도, 최종납입회차, 도래회차)
  select @산출년월 as 산출년월, 보험사코드, 증권번호, 모집사원코드,  계약일자, 계약상태,  원보험료 , 월납P, 납입주기, left(최종납입월도,6),최종납입회차,
         datediff(m, 계약일자, @산출년월+'01')-1 도래회차 
   from 계약마스터v a(nolock)
  where a.계약일자 between @확정_계약시작일자 and @확정_계약종료일자 
    and 계약상태 in ('C01','C07','C08','C05') -- 정상,실효,해약,해지
	and isnull(모집사원코드,'') <> ''
	and 납입주기 <> '일시납'
  -- (733539개 행이 영향을 받음)
   

  -- 2. 보험사별, 회차별 유지율 구하기 -----------------------------------------------------------

  select a.보험사코드, a.모집사원코드, a.도래회차, sum(a.월납P) 모집고 
		 , sum(case when b.계약상태='C01' then a.월납P else ( case when a.최종납입회차 >= a.도래회차 then a.월납P else 0 end ) end ) 유지고 
		 , convert(float,0) 유지율
    into #유지율  -- drop table #유지율
    from 계약_유지율_01_기초자료 a(nolock)
	left join 계약상태이력 b(nolock) on a.보험사코드 = b.보험사코드 and a.증권번호 = b.증권번호 
	      and b.일련번호 = ( select max(일련번호) from 계약상태이력(nolock) where 보험사코드 = a.보험사코드 and 증권번호 = a.증권번호  and left(시작일자,6) < @산출년월)  -- 2021.03.16 수정,,해당월전월 계약상태반영.
   where 산출년월 =@산출년월
    group by a.보험사코드, 모집사원코드 , 도래회차  
    
	 

	UPDATE	A
	SET		유지율 = (CASE	WHEN 유지고 = 0 AND 모집고 = 0
							THEN
								0
							ELSE
								(CASE	WHEN 유지고 = 0 OR 모집고 = 0
										THEN
											0
										ELSE
											ROUND(((유지고 / 1000) / (모집고 / 1000)) * 100, 1, 1)
										END)
							END)
	FROM	#유지율 AS A


   delete 계약_유지율_02_보험사항목별 where 산출년월 = @산출년월 

   insert into 계약_유지율_02_보험사항목별(산출년월, 보험사코드, 모집사원코드, 유지율구분, 모집고, 유지고, 유지율)
   select @산출년월 산출년월, 보험사코드, 모집사원코드, 도래회차, 모집고,유지고, 유지율
    from #유지율 order by 모집사원코드 ,보험사코드, 도래회차 

   -- select * from 계약_유지율_02_보험사항목별 where 산출년월 = @산출년월
    
   -- 3. 사원별 등록..------------------------------------------------------------------------------
   
   delete 계약_유지율_03_보험사별 where 산출년월 =@산출년월

   insert into 계약_유지율_03_보험사별(산출년월, 보험사코드, 모집사원코드 )
   select distinct 산출년월 , 보험사코드, 모집사원코드    
    from 계약_유지율_02_보험사항목별 where 산출년월 = @산출년월

	-- 회차별 처리...
	
	-- 2,4,7,13,14,18,19,24,25 회차별
	-- 2~6회, 2~13회, 2~19회, 2~25회

	-- 확정 - 2회차
   update a 
      set  확정2_모집고 = b.모집고, 확정2_유지고 = b.유지고, 확정2_유지율 = b.유지율 
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 = 2
   where a.산출년월 =@산출년월  -- and a.모집사원코드 ='M000097'

   -- 확정 - 4회차
   update a 
      set 확정4_모집고 = b.모집고, 확정4_유지고 = b.유지고, 확정4_유지율 = b.유지율 
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 = 4
   where a.산출년월 =@산출년월

    -- 확정 - 7회차
   update a 
      set 확정7_모집고 = b.모집고, 확정7_유지고 = b.유지고, 확정7_유지율 = b.유지율 
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 = 7
   where a.산출년월 =@산출년월

   -- 확정 - 13회차
   update a 
      set 확정13_모집고 = b.모집고, 확정13_유지고 = b.유지고, 확정13_유지율 = b.유지율 
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 = 13
   where a.산출년월 =@산출년월

   -- 확정 - 14회차
   update a 
      set 확정14_모집고 = b.모집고, 확정14_유지고 = b.유지고, 확정14_유지율 = b.유지율 
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 = 14
   where a.산출년월 =@산출년월
  
   -- 확정 - 18회차
   update a 
      set 확정18_모집고 = b.모집고, 확정18_유지고 = b.유지고, 확정18_유지율 = b.유지율 
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 = 18
   where a.산출년월 =@산출년월

    -- 확정 - 19회차
   update a 
      set 확정19_모집고 = b.모집고, 확정19_유지고 = b.유지고, 확정19_유지율 = b.유지율 
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 = 19
   where a.산출년월 =@산출년월

   -- 확정 - 24회차
   update a 
      set 확정24_모집고 = b.모집고, 확정24_유지고 = b.유지고, 확정24_유지율 = b.유지율 
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 = 24
   where a.산출년월 =@산출년월

   -- 확정 - 25회차
   update a 
      set 확정25_모집고 = b.모집고, 확정25_유지고 = b.유지고, 확정25_유지율 = b.유지율 
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 = 25
   where a.산출년월 =@산출년월

   -- - 2~6회, 2~13회, 2~19회, 2~25회  -------------------------------------------------------------
   -- 확정 - 2~6회
    select a.모집사원코드, a.보험사코드,
	      확정2_6_모집고 = sum(b.모집고), 확정2_6_유지고 = sum(b.유지고),
	      확정2_6_유지율 = 
		              (CASE WHEN sum(b.유지고) = 0 AND sum(b.모집고) = 0
							THEN
								0
							ELSE
								(CASE	WHEN sum(b.유지고) = 0 OR sum(b.모집고) = 0
										THEN
											0
										ELSE
											ROUND(((sum(b.유지고) / 1000) / (sum(b.모집고) / 1000)) * 100, 1, 1)
										END)
						END) 
	 into #tmp_2_6  -- drop table #tmp_2_6
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 between 2 and 6
   where a.산출년월 =@산출년월
   group by a.모집사원코드,a.보험사코드 

   update a 
      set 확정2_6_모집고 = b.확정2_6_모집고, 확정2_6_유지고 = b.확정2_6_유지고, 확정2_6_유지율 = b.확정2_6_유지율
	 from 계약_유지율_03_보험사별 a
	  inner join #tmp_2_6 b on a.모집사원코드 = b.모집사원코드 and a.보험사코드 = b.보험사코드 
	where a.산출년월 =@산출년월 

	-- 확정 - 2~13회
    select a.모집사원코드, a.보험사코드,
	      확정2_13_모집고 = sum(b.모집고), 확정2_13_유지고 = sum(b.유지고),
	      확정2_13_유지율 = 
		              (CASE WHEN sum(b.유지고) = 0 AND sum(b.모집고) = 0
							THEN
								0
							ELSE
								(CASE	WHEN sum(b.유지고) = 0 OR sum(b.모집고) = 0
										THEN
											0
										ELSE
											ROUND(((sum(b.유지고) / 1000) / (sum(b.모집고) / 1000)) * 100, 1, 1)
										END)
						END) 
	 into #tmp_2_13  -- drop table #tmp_2_13
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 between 2 and 13
   where a.산출년월 =@산출년월
   group by a.모집사원코드,a.보험사코드 

   update a 
      set 확정2_13_모집고 = b.확정2_13_모집고, 확정2_13_유지고 = b.확정2_13_유지고, 확정2_13_유지율 = b.확정2_13_유지율
	 from 계약_유지율_03_보험사별 a
	  inner join #tmp_2_13 b on a.모집사원코드 = b.모집사원코드 and a.보험사코드 = b.보험사코드 
	where a.산출년월 =@산출년월 

	-- 확정 - 2~19회
    select a.모집사원코드, a.보험사코드,
	      확정2_19_모집고 = sum(b.모집고), 확정2_19_유지고 = sum(b.유지고),
	      확정2_19_유지율 = 
		              (CASE WHEN sum(b.유지고) = 0 AND sum(b.모집고) = 0
							THEN
								0
							ELSE
								(CASE	WHEN sum(b.유지고) = 0 OR sum(b.모집고) = 0
										THEN
											0
										ELSE
											ROUND(((sum(b.유지고) / 1000) / (sum(b.모집고) / 1000)) * 100, 1, 1)
										END)
						END) 
	 into #tmp_2_19  -- drop table #tmp_2_19
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 between 2 and 19
   where a.산출년월 =@산출년월
   group by a.모집사원코드,a.보험사코드 

   update a 
      set 확정2_19_모집고 = b.확정2_19_모집고, 확정2_19_유지고 = b.확정2_19_유지고, 확정2_19_유지율 = b.확정2_19_유지율
	 from 계약_유지율_03_보험사별 a
	  inner join #tmp_2_19 b on a.모집사원코드 = b.모집사원코드 and a.보험사코드 = b.보험사코드 
	where a.산출년월 =@산출년월 

	-- 확정 - 2~25회
    select a.모집사원코드, a.보험사코드,
	      확정2_25_모집고 = sum(b.모집고), 확정2_25_유지고 = sum(b.유지고),
	      확정2_25_유지율 = 
		              (CASE WHEN sum(b.유지고) = 0 AND sum(b.모집고) = 0
							THEN
								0
							ELSE
								(CASE	WHEN sum(b.유지고) = 0 OR sum(b.모집고) = 0
										THEN
											0
										ELSE
											ROUND(((sum(b.유지고) / 1000) / (sum(b.모집고) / 1000)) * 100, 1, 1)
										END)
						END) 
	 into #tmp_2_25  -- drop table #tmp_2_19
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 between 2 and 25
   where a.산출년월 =@산출년월
   group by a.모집사원코드,a.보험사코드 

   update a 
      set 확정2_25_모집고 = b.확정2_25_모집고, 확정2_25_유지고 = b.확정2_25_유지고, 확정2_25_유지율 = b.확정2_25_유지율
	 from 계약_유지율_03_보험사별 a
	  inner join #tmp_2_25 b on a.모집사원코드 = b.모집사원코드 and a.보험사코드 = b.보험사코드 
	where a.산출년월 =@산출년월 

  -- 확정 - 2~ 36회
    select a.모집사원코드, a.보험사코드,
	      확정2_36_모집고 = sum(b.모집고), 확정2_36_유지고 = sum(b.유지고),
	      확정2_36_유지율 = 
		              (CASE WHEN sum(b.유지고) = 0 AND sum(b.모집고) = 0
							THEN
								0
							ELSE
								(CASE	WHEN sum(b.유지고) = 0 OR sum(b.모집고) = 0
										THEN
											0
										ELSE
											ROUND(((sum(b.유지고) / 1000) / (sum(b.모집고) / 1000)) * 100, 1, 1)
										END)
						END) 
	 into #tmp_2_36  -- drop table #tmp_2_36
    from 계약_유지율_03_보험사별 a
     inner join 계약_유지율_02_보험사항목별 b on a.산출년월 = b.산출년월
	        and a.보험사코드 = b.보험사코드 and a.모집사원코드 = b.모집사원코드 
			and b.유지율구분 between 2 and 36
   where a.산출년월 =@산출년월
   group by a.모집사원코드,a.보험사코드 

   update a 
      set 확정2_36_모집고 = b.확정2_36_모집고, 확정2_36_유지고 = b.확정2_36_유지고, 확정2_36_유지율 = b.확정2_36_유지율
	 from 계약_유지율_03_보험사별 a
	  inner join #tmp_2_36 b on a.모집사원코드 = b.모집사원코드 and a.보험사코드 = b.보험사코드 
	where a.산출년월 =@산출년월 

  -- 1. 보험사 전체합계 생성 ----------------------------------------------------------------------------------------------------
	 
  -- select * from 계약_유지율_03_보험사별 a where 산출년월 =@산출년월 and 모집사원코드='M000097'
 
insert into 계약_유지율_03_보험사별    

 select @산출년월 산출년월, 'ISR000' 전체합계,
        모집사원코드
         ,sum(확정2_모집고  ) 확정2_모집고
         ,sum(확정2_유지고  ) 확정2_유지고
         ,                    (CASE WHEN sum(확정2_유지고) = 0 AND sum(확정2_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_유지고) = 0 OR sum(확정2_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_유지고) / 1000) / (sum(확정2_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2 
         ,sum(확정4_모집고  )
         ,sum(확정4_유지고  )
         ,                    (CASE WHEN sum(확정4_유지고) = 0 AND sum(확정4_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정4_유지고) = 0 OR sum(확정4_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정4_유지고) / 1000) / (sum(확정4_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율4
         ,sum(확정7_모집고  )
         ,sum(확정7_유지고  )
         ,                    (CASE WHEN sum(확정7_유지고) = 0 AND sum(확정7_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정7_유지고) = 0 OR sum(확정7_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정7_유지고) / 1000) / (sum(확정7_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율7
         ,sum(확정13_모집고 )
         ,sum(확정13_유지고 )
         ,                    (CASE WHEN sum(확정13_유지고) = 0 AND sum(확정13_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정13_유지고) = 0 OR sum(확정13_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정13_유지고) / 1000) / (sum(확정13_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율13
         ,sum(확정14_모집고 )
         ,sum(확정14_유지고 )
         ,                    (CASE WHEN sum(확정14_유지고) = 0 AND sum(확정14_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정14_유지고) = 0 OR sum(확정14_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정14_유지고) / 1000) / (sum(확정14_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율14
         ,sum(확정18_모집고 )
         ,sum(확정18_유지고 )
         ,                    (CASE WHEN sum(확정18_유지고) = 0 AND sum(확정18_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정18_유지고) = 0 OR sum(확정18_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정18_유지고) / 1000) / (sum(확정18_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율18
         ,sum(확정19_모집고 )
         ,sum(확정19_유지고 )
         ,                    (CASE WHEN sum(확정19_유지고) = 0 AND sum(확정19_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정19_유지고) = 0 OR sum(확정19_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정19_유지고) / 1000) / (sum(확정19_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율19
         ,sum(확정24_모집고 )
         ,sum(확정24_유지고 )
         ,                    (CASE WHEN sum(확정24_유지고) = 0 AND sum(확정24_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정24_유지고) = 0 OR sum(확정24_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정24_유지고) / 1000) / (sum(확정24_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율24
         ,sum(확정25_모집고 )
         ,sum(확정25_유지고 )
         ,                    (CASE WHEN sum(확정25_유지고) = 0 AND sum(확정25_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정25_유지고) = 0 OR sum(확정25_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정25_유지고) / 1000) / (sum(확정25_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율25
         ,sum(확정36_모집고 )
         ,sum(확정36_유지고 )
         ,                    (CASE WHEN sum(확정36_유지고) = 0 AND sum(확정36_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정36_유지고) = 0 OR sum(확정36_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정36_유지고) / 1000) / (sum(확정36_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율36
         ,sum(확정2_6_모집고)
         ,sum(확정2_6_유지고)
         ,                    (CASE WHEN sum(확정2_6_유지고) = 0 AND sum(확정2_6_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_6_유지고) = 0 OR sum(확정2_6_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_6_유지고) / 1000) / (sum(확정2_6_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_6
         ,sum(확정2_13_모집고)
         ,sum(확정2_13_유지고)
         ,                    (CASE WHEN sum(확정2_13_유지고) = 0 AND sum(확정2_13_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_13_유지고) = 0 OR sum(확정2_13_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_13_유지고) / 1000) / (sum(확정2_13_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_13
         ,sum(확정2_19_모집고)
         ,sum(확정2_19_유지고)
         ,                    (CASE WHEN sum(확정2_19_유지고) = 0 AND sum(확정2_19_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_19_유지고) = 0 OR sum(확정2_19_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_19_유지고) / 1000) / (sum(확정2_19_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_19
         ,sum(확정2_25_모집고)
         ,sum(확정2_25_유지고)
         ,                    (CASE WHEN sum(확정2_25_유지고) = 0 AND sum(확정2_25_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_25_유지고) = 0 OR sum(확정2_25_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_25_유지고) / 1000) / (sum(확정2_25_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_25
         ,sum(확정2_36_모집고)
         ,sum(확정2_36_유지고)
         ,                    (CASE WHEN sum(확정2_36_유지고) = 0 AND sum(확정2_36_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_36_유지고) = 0 OR sum(확정2_36_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_36_유지고) / 1000) / (sum(확정2_36_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_36
 from 계약_유지율_03_보험사별 a
 where 산출년월 =@산출년월 --and 모집사원코드='M000097'
 group by 모집사원코드 
 --------------------------------------------------------------------------------------
 
  -- 2. 생보사 전체합계 생성 ----------------------------------------------------------------------------------------------------
	 
  -- select * from 계약_유지율_03_보험사별 a where 산출년월 =@산출년월 and 모집사원코드='M000097'
 
insert into 계약_유지율_03_보험사별    

 select @산출년월 산출년월, 'ISR100' 전체합계,
        모집사원코드
         ,sum(확정2_모집고  ) 확정2_모집고
         ,sum(확정2_유지고  ) 확정2_유지고
         ,                    (CASE WHEN sum(확정2_유지고) = 0 AND sum(확정2_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_유지고) = 0 OR sum(확정2_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_유지고) / 1000) / (sum(확정2_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2 
         ,sum(확정4_모집고  )
         ,sum(확정4_유지고  )
         ,                    (CASE WHEN sum(확정4_유지고) = 0 AND sum(확정4_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정4_유지고) = 0 OR sum(확정4_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정4_유지고) / 1000) / (sum(확정4_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율4
         ,sum(확정7_모집고  )
         ,sum(확정7_유지고  )
         ,                    (CASE WHEN sum(확정7_유지고) = 0 AND sum(확정7_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정7_유지고) = 0 OR sum(확정7_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정7_유지고) / 1000) / (sum(확정7_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율7
         ,sum(확정13_모집고 )
         ,sum(확정13_유지고 )
         ,                    (CASE WHEN sum(확정13_유지고) = 0 AND sum(확정13_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정13_유지고) = 0 OR sum(확정13_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정13_유지고) / 1000) / (sum(확정13_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율13
         ,sum(확정14_모집고 )
         ,sum(확정14_유지고 )
         ,                    (CASE WHEN sum(확정14_유지고) = 0 AND sum(확정14_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정14_유지고) = 0 OR sum(확정14_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정14_유지고) / 1000) / (sum(확정14_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율14
         ,sum(확정18_모집고 )
         ,sum(확정18_유지고 )
         ,                    (CASE WHEN sum(확정18_유지고) = 0 AND sum(확정18_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정18_유지고) = 0 OR sum(확정18_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정18_유지고) / 1000) / (sum(확정18_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율18
         ,sum(확정19_모집고 )
         ,sum(확정19_유지고 )
         ,                    (CASE WHEN sum(확정19_유지고) = 0 AND sum(확정19_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정19_유지고) = 0 OR sum(확정19_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정19_유지고) / 1000) / (sum(확정19_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율19
         ,sum(확정24_모집고 )
         ,sum(확정24_유지고 )
         ,                    (CASE WHEN sum(확정24_유지고) = 0 AND sum(확정24_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정24_유지고) = 0 OR sum(확정24_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정24_유지고) / 1000) / (sum(확정24_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율24
         ,sum(확정25_모집고 )
         ,sum(확정25_유지고 )
         ,                    (CASE WHEN sum(확정25_유지고) = 0 AND sum(확정25_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정25_유지고) = 0 OR sum(확정25_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정25_유지고) / 1000) / (sum(확정25_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율25
         ,sum(확정36_모집고 )
         ,sum(확정36_유지고 )
         ,                    (CASE WHEN sum(확정36_유지고) = 0 AND sum(확정36_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정36_유지고) = 0 OR sum(확정36_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정36_유지고) / 1000) / (sum(확정36_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율36
         ,sum(확정2_6_모집고)
         ,sum(확정2_6_유지고)
         ,                    (CASE WHEN sum(확정2_6_유지고) = 0 AND sum(확정2_6_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_6_유지고) = 0 OR sum(확정2_6_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_6_유지고) / 1000) / (sum(확정2_6_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_6
         ,sum(확정2_13_모집고)
         ,sum(확정2_13_유지고)
         ,                    (CASE WHEN sum(확정2_13_유지고) = 0 AND sum(확정2_13_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_13_유지고) = 0 OR sum(확정2_13_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_13_유지고) / 1000) / (sum(확정2_13_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_13
         ,sum(확정2_19_모집고)
         ,sum(확정2_19_유지고)
         ,                    (CASE WHEN sum(확정2_19_유지고) = 0 AND sum(확정2_19_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_19_유지고) = 0 OR sum(확정2_19_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_19_유지고) / 1000) / (sum(확정2_19_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_19
         ,sum(확정2_25_모집고)
         ,sum(확정2_25_유지고)
         ,                    (CASE WHEN sum(확정2_25_유지고) = 0 AND sum(확정2_25_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_25_유지고) = 0 OR sum(확정2_25_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_25_유지고) / 1000) / (sum(확정2_25_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_25
         ,sum(확정2_36_모집고)
         ,sum(확정2_36_유지고)
         ,                    (CASE WHEN sum(확정2_36_유지고) = 0 AND sum(확정2_36_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_36_유지고) = 0 OR sum(확정2_36_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_36_유지고) / 1000) / (sum(확정2_36_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_36
 from 계약_유지율_03_보험사별 a
 where 산출년월 =@산출년월 --and 모집사원코드='M000097'
  and a.보험사코드 like 'ISR1%'  -- 생보만
 group by 모집사원코드 
 --------------------------------------------------------------------------------------
 
  -- 3. 손보 전체합계 생성 ----------------------------------------------------------------------------------------------------
	 
  -- select * from 계약_유지율_03_보험사별 a where 산출년월 =@산출년월 and 모집사원코드='M000097'
 
insert into 계약_유지율_03_보험사별    

 select @산출년월 산출년월, 'ISR200' 전체합계,  -- 손보
        모집사원코드
         ,sum(확정2_모집고  ) 확정2_모집고
         ,sum(확정2_유지고  ) 확정2_유지고
         ,                    (CASE WHEN sum(확정2_유지고) = 0 AND sum(확정2_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_유지고) = 0 OR sum(확정2_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_유지고) / 1000) / (sum(확정2_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2 
         ,sum(확정4_모집고  )
         ,sum(확정4_유지고  )
         ,                    (CASE WHEN sum(확정4_유지고) = 0 AND sum(확정4_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정4_유지고) = 0 OR sum(확정4_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정4_유지고) / 1000) / (sum(확정4_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율4
         ,sum(확정7_모집고  )
         ,sum(확정7_유지고  )
         ,                    (CASE WHEN sum(확정7_유지고) = 0 AND sum(확정7_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정7_유지고) = 0 OR sum(확정7_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정7_유지고) / 1000) / (sum(확정7_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율7
         ,sum(확정13_모집고 )
         ,sum(확정13_유지고 )
         ,                    (CASE WHEN sum(확정13_유지고) = 0 AND sum(확정13_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정13_유지고) = 0 OR sum(확정13_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정13_유지고) / 1000) / (sum(확정13_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율13
         ,sum(확정14_모집고 )
         ,sum(확정14_유지고 )
         ,                    (CASE WHEN sum(확정14_유지고) = 0 AND sum(확정14_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정14_유지고) = 0 OR sum(확정14_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정14_유지고) / 1000) / (sum(확정14_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율14
         ,sum(확정18_모집고 )
         ,sum(확정18_유지고 )
         ,                    (CASE WHEN sum(확정18_유지고) = 0 AND sum(확정18_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정18_유지고) = 0 OR sum(확정18_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정18_유지고) / 1000) / (sum(확정18_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율18
         ,sum(확정19_모집고 )
         ,sum(확정19_유지고 )
         ,                    (CASE WHEN sum(확정19_유지고) = 0 AND sum(확정19_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정19_유지고) = 0 OR sum(확정19_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정19_유지고) / 1000) / (sum(확정19_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율19
         ,sum(확정24_모집고 )
         ,sum(확정24_유지고 )
         ,                    (CASE WHEN sum(확정24_유지고) = 0 AND sum(확정24_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정24_유지고) = 0 OR sum(확정24_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정24_유지고) / 1000) / (sum(확정24_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율24
         ,sum(확정25_모집고 )
         ,sum(확정25_유지고 )
         ,                    (CASE WHEN sum(확정25_유지고) = 0 AND sum(확정25_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정25_유지고) = 0 OR sum(확정25_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정25_유지고) / 1000) / (sum(확정25_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율25
         ,sum(확정36_모집고 )
         ,sum(확정36_유지고 )
         ,                    (CASE WHEN sum(확정36_유지고) = 0 AND sum(확정36_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정36_유지고) = 0 OR sum(확정36_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정36_유지고) / 1000) / (sum(확정36_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율36
         ,sum(확정2_6_모집고)
         ,sum(확정2_6_유지고)
         ,                    (CASE WHEN sum(확정2_6_유지고) = 0 AND sum(확정2_6_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_6_유지고) = 0 OR sum(확정2_6_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_6_유지고) / 1000) / (sum(확정2_6_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_6
         ,sum(확정2_13_모집고)
         ,sum(확정2_13_유지고)
         ,                    (CASE WHEN sum(확정2_13_유지고) = 0 AND sum(확정2_13_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_13_유지고) = 0 OR sum(확정2_13_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_13_유지고) / 1000) / (sum(확정2_13_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_13
         ,sum(확정2_19_모집고)
         ,sum(확정2_19_유지고)
         ,                    (CASE WHEN sum(확정2_19_유지고) = 0 AND sum(확정2_19_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_19_유지고) = 0 OR sum(확정2_19_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_19_유지고) / 1000) / (sum(확정2_19_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_19
         ,sum(확정2_25_모집고)
         ,sum(확정2_25_유지고)
         ,                    (CASE WHEN sum(확정2_25_유지고) = 0 AND sum(확정2_25_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_25_유지고) = 0 OR sum(확정2_25_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_25_유지고) / 1000) / (sum(확정2_25_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_25
         ,sum(확정2_36_모집고)
         ,sum(확정2_36_유지고)
         ,                    (CASE WHEN sum(확정2_36_유지고) = 0 AND sum(확정2_36_모집고) = 0
        							THEN 0 ELSE
        								    (CASE	WHEN sum(확정2_36_유지고) = 0 OR sum(확정2_36_모집고) = 0
        									    	THEN 0 ELSE ROUND(((sum(확정2_36_유지고) / 1000) / (sum(확정2_36_모집고) / 1000)) * 100, 1, 1) END) 
        					  END) 유지율2_36
 from 계약_유지율_03_보험사별 a
 where 산출년월 =@산출년월 --and 모집사원코드='M000097'
   and a.보험사코드 like 'ISR2%'  -- 손보만
 group by 모집사원코드 
 --------------------------------------------------------------------------------------
  

  /*
   -- drop table 계약_유지율_기초자료
  create table 계약_유지율_01_기초자료(
  산출년월           varchar(6) not null,  
  보험사코드         varchar(10) not null,
  증권번호           varchar(30) not null,

  모집사원코드       varchar(10) not null,
  계약일자           varchar(8)  not null,
  계약상태           varchar(10) null,
  원보험료           numeric(18,0) default 0,
  월납P              numeric(18,0) default 0,
  도래회차           int default 0,
  납입주기           varchar(50) null,
  최종납입월도       varchar(6) null,
  최종납입회차       int  default 0,
  primary key (산출년월,보험사코드, 증권번호)
  )

  create table 계약_유지율_02_보험사항목별(
  산출년월           varchar(6) not null,  
  보험사코드         varchar(10) not null, 
  모집사원코드       varchar(10) not null,
  유지율구분         varchar(20) not null,
  모집고             float default 0,
  유지고             float default 0,
  유지율             float default 0, 
  primary key (산출년월, 보험사코드, 모집사원코드, 유지율구분)
  ) 

  create table 계약_유지율_03_보험사별(
  산출년월           varchar(6) not null,  
  보험사코드         varchar(10) not null, 
  모집사원코드       varchar(10) not null,

  확정2_모집고        float default 0,
  확정2_유지고        float default 0,
  확정2_유지율        float default 0,
  확정4_모집고        float default 0,
  확정4_유지고        float default 0,
  확정4_유지율        float default 0,
  확정7_모집고        float default 0,
  확정7_유지고        float default 0,
  확정7_유지율        float default 0,
  확정13_모집고       float default 0,
  확정13_유지고       float default 0,
  확정13_유지율       float default 0,
  확정14_모집고       float default 0,
  확정14_유지고       float default 0,
  확정14_유지율       float default 0,
  확정18_모집고       float default 0,
  확정18_유지고       float default 0,
  확정18_유지율       float default 0,
  확정19_모집고       float default 0,
  확정19_유지고       float default 0,
  확정19_유지율       float default 0,
  확정24_모집고       float default 0,
  확정24_유지고       float default 0,
  확정24_유지율       float default 0,
  확정25_모집고       float default 0,
  확정25_유지고       float default 0,
  확정25_유지율       float default 0,
  확정36_모집고       float default 0,
  확정36_유지고       float default 0,
  확정36_유지율       float default 0,
  
  확정2_6_모집고        float default 0,
  확정2_6_유지고        float default 0,
  확정2_6_유지율        float default 0,
  확정2_13_모집고       float default 0,
  확정2_13_유지고       float default 0,
  확정2_13_유지율       float default 0,
  확정2_19_모집고       float default 0,
  확정2_19_유지고       float default 0,
  확정2_19_유지율       float default 0,
  확정2_25_모집고       float default 0,
  확정2_25_유지고       float default 0,
  확정2_25_유지율       float default 0,
  확정2_36_모집고       float default 0,
  확정2_36_유지고       float default 0,
  확정2_36_유지율       float default 0, 
  primary key (산출년월, 보험사코드, 모집사원코드)
  )
  */