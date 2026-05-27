/*
 DESC : DashBoard 조회용 PRoc
 IC,Kim  2019.05.21
*/

 -- P_SY_DashBoard_조회 '00','99','000064'
 -- P_SY_DashBoard_조회 '01','99','000020'
 -- P_SY_DashBoard_조회 '02','99','000020'
 -- P_SY_DashBoard_조회 '04','99','000020'
 -- P_SY_DashBoard_조회 '00','05','','0000000477'
 -- P_SY_DashBoard_조회 '01','05','','0000000477'
 -- P_SY_DashBoard_조회 '04','05','','0000000477'

 -- 회사전체...
 -- P_SY_DashBoard_조회 '00','00','','0000000001'
 
 -- 본부레벨
 -- P_SY_DashBoard_조회 '00','02','','0000000765'

 -------  지점별 리스트 ...
 
 -- 본부별...
 -- P_SY_DashBoard_조회 '01','02','','0000000765'
 -- P_SY_DashBoard_조회 '02','02','','0000000765'
 -- P_SY_DashBoard_조회 '03','02','','0000000566'
 -- P_SY_DashBoard_조회 '04','02','','0000000566'
 -- P_SY_DashBoard_조회 '05','00','','0000000001'
 -- P_SY_DashBoard_조회 '06','02','','0000000566'
 -- P_SY_DashBoard_조회 '07','02','','0000000765'

 -- 회사전체...
 -- P_SY_DashBoard_조회 '00','05','','0000000341'
 -- P_SY_DashBoard_조회 '02','00','','0000000566'


-- exec P_SY_DashBoard_조회 '01','00','','0000000001'
-- exec P_SY_DashBoard_조회 '02','00','','0000000001'
-- exec P_SY_DashBoard_조회 '03','00','','0000000001'
-- exec P_SY_DashBoard_조회 '04','00','','0000000001'
-- exec P_SY_DashBoard_조회 '05','00','','0000000001'


-- exec P_SY_DashBoard_조회 '04','99','000020'
-- exec P_SY_DashBoard_조회 '04','05','','0000000477'


--select * from dbo.F_Promotion_MMC_조회('0000000001','201904','000064','')


-- 권한코드 권한명(사원마스터)
-- 00009	EP
-- 00002	ADMIN
-- 00022	AMP
-- 00027	일반
-- 00032	독립
-- 00024	OM
-- 00001	임원
-- 00005	팀장
-- 00023	Mentor
-- 00021	MP
-- 00008	팀원
-- 00030	CM
-- 00025	Mentee

-- 초기화 
/*
 declare @집계일자 varchar(8) = '20190805'
  delete from  SY_DashBoard_일일집계_FP where 집계일자         = @집계일자 
  delete from SY_DashBoard_일일집계_본부지점 where 집계일자    = @집계일자 
  delete from SY_DashBoard_직책별월별재직  where 집계일자      = @집계일자 
  delete from SY_DashBoard_일일집계_회사본부  where 집계일자   = @집계일자 
  delete from SY_DashBoard_일일집계_유지율 where 집계일자      = @집계일자 
  delete from SY_DashBoard_일일집계_유지율_지점 where 집계일자 = @집계일자
*/

CREATE proc [dbo].[P_SY_DashBoard_조회]
@조회구분         varchar(2)=''	,	  -- 00: 기본, 01: 생산성 그래프용, 02: MMC 그래프용
@레벨구분         varchar(2) = '99',  -- FP, MP, EP, CP (회사) 
@사원코드         varchar(10)='',
@점포코드         varchar(10)=''
as
  set nocount on;

   if @레벨구분 ='00'
      set @점포코드 = '0000000001'

   declare 
     -- 임시로 날짜 셋팅..
     @조회년월  varchar(6),  -- = '201904' --  convert(varchar(6),getdate(),112)
	 @집계일자  varchar(8)

	 select @조회년월 = max(집계일자), @집계일자 = max(집계일자) from SY_DashBoard_일일집계_FP

   --- DashBoard : 사원 한명 조회시....
   --- Daily Job 에서 문제발생으로 안나올경우를 대비해, 항상, Max(집계일자) 것을 기준으로 가져오면됨.
   if (@레벨구분 = '99' and @조회구분 = '00')
	    select 사원코드,위촉일자, 건수, FLOOR(MC/ 1000) AS MC, FLOOR(MIP/ 1000) AS MIP
		      , a.건수1, FLOOR(a.MC1 / 1000) AS MC1, FLOOR(a.MIP1 / 1000) AS MIP1
			  , a.건수2, a.MC2, a.MIP2
			  , a.건수3, a.MC3, a.MIP3
			  , a.건수4, a.MC4, a.MIP4
			  , a.건수5, a.MC5, a.MIP5
			  , a.건수6, a.MC6, a.MIP6 
		      , 유지율_2_6응당 , FLOOR(유지율_2_6응당_유지 / 1000)  AS 유지율_2_6응당_유지,  FLOOR(유지율_2_6응당_모집 / 1000) AS 유지율_2_6응당_모집
			  , 유지율_2_13확정 , FLOOR(유지율_2_13확정_유지 / 1000) AS 유지율_2_13확정_유지, FLOOR(유지율_2_13확정_모집 / 1000) AS 유지율_2_13확정_모집
			  , 유지율_2_25IQA  , FLOOR(유지율_2_25IQA_유지 / 1000)  AS 유지율_2_25IQA_유지,  FLOOR(유지율_2_25IQA_모집 / 1000) AS 유지율_2_25IQA_모집
	          , FLOOR(MMC_Point / 1000)		AS MMC_Point
			  , 달성율_Point --FLOOR(달성율_Point / 1000)	AS 달성율_Point
			  , FLOOR(잔여_MMC / 1000) AS 잔여MMC
			  , MMC_유지율 AS MMC_유지율
			  , 0 AS MMC_유지율_모집MC
			  , 0 AS MMC_유지율_유지MC
			  --, FLOOR(AvgCase / 1000)		AS AvgCase
			  , AvgCase
			  , FLOOR(AvgMC / 1000)			AS AvgMC
			  , FLOOR(AvgMIP / 1000)		AS AvgMIP
			  , 집계일자
	     from SY_DashBoard_일일집계_FP a
	     where a.사원코드 =  @사원코드
		   and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_FP where 사원코드 = a.사원코드 )
  
   -- 최종결과

    if (@레벨구분 = '99' and @조회구분 = '01') begin   -- 그래프...생산성,
     --1. 생산성지표 ( 6개월치 자료...
  
         create table #tmp_생산성(
			 사원코드       varchar(10) not null,
			 생산성년월     varchar(8) null,
			 건수           int default 0,
			 MC             numeric(18,0) default 0,
			 MIP            numeric(18,0) default 0
		 )

		 insert into #tmp_생산성
		 select 사원코드,
		        convert(varchar(6),dateadd(M,-1,@조회년월+'01'),112)+'01' ,
		        건수1
				, FLOOR(MC1 / 1000) AS MC1 
				, FLOOR(MIP1/ 1000)	AS MIP1
         from SY_DashBoard_일일집계_FP a
	     where a.사원코드 = @사원코드
		   and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_FP where 사원코드 = a.사원코드 )

		   insert into #tmp_생산성
		 select 사원코드,
		        convert(varchar(6),dateadd(M,-2,@조회년월+'01'),112)+'01' ,
		        건수2
				, FLOOR(MC2 / 1000) AS MC2 
				, FLOOR(MIP2/ 1000) AS MIP2
         from SY_DashBoard_일일집계_FP a
	     where a.사원코드 = @사원코드
		   and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_FP where 사원코드 = a.사원코드 )

		   insert into #tmp_생산성
		 select 사원코드,
		        convert(varchar(6),dateadd(M,-3,@조회년월+'01'),112)+'01' ,
		        건수3
				, FLOOR(MC3	/ 1000) AS MC3 
				, FLOOR(MIP3/ 1000) AS MIP3
         from SY_DashBoard_일일집계_FP a
	     where a.사원코드 = @사원코드
		   and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_FP where 사원코드 = a.사원코드 )

         insert into #tmp_생산성
		 select 사원코드,
		        convert(varchar(6),dateadd(M,-4,@조회년월+'01'),112)+'01' ,
		        건수4
				, FLOOR(MC4 / 1000) AS MC4 
				, FLOOR(MIP4/ 1000)	AS MIP4
         from SY_DashBoard_일일집계_FP a
	     where a.사원코드 =@사원코드
		   and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_FP where 사원코드 = a.사원코드 )

		   insert into #tmp_생산성
		 select 사원코드,
		        convert(varchar(6),dateadd(M,-5,@조회년월+'01'),112)+'01' ,
		        건수5
				, FLOOR(MC5 / 1000) AS MC5 
				, FLOOR(MIP5/ 1000)	AS MIP5
         from SY_DashBoard_일일집계_FP a
	     where a.사원코드 = @사원코드
		   and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_FP where 사원코드 = a.사원코드 )

		   insert into #tmp_생산성
		 select 사원코드,
		        convert(varchar(6),dateadd(M,-6,@조회년월+'01'),112)+'01' ,
		        건수6
				, FLOOR(MC6 / 1000) AS MC6 
				, FLOOR(MIP6/ 1000)	AS MIP6
         from SY_DashBoard_일일집계_FP a
	     where a.사원코드 = @사원코드
		   and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_FP where 사원코드 = a.사원코드 )
		            
		 select * from  #tmp_생산성
		  order by 생산성년월 
     end

	 -- 2. MMC  -- 그래프
	 
    --if (@레벨구분 = '99' and @조회구분 = '02') begin   -- 그래프...생산성,
	-- -- drop table #tmp_MMC
	-- create table #tmp_MMC(
	--		 사원코드       varchar(10) not null, 
	--		 구분           varchar(10) null,
	--		 달성율_Point        numeric(5,1) default 0,
	--		 MMC_유지율          numeric(5,1) default 0
	-- )
	--
	--  insert into #tmp_MMC
	--  select 사원코드, '달성', 달성율_Point, MMC_유지율
    --     from SY_DashBoard_일일집계_FP a
	--     where a.사원코드 = @사원코드
	--	   and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_FP where 사원코드 = a.사원코드 )
	--
	--  insert into #tmp_MMC
	--  select 사원코드, '기준', 100 - 달성율_Point, 100 - MMC_유지율
    --     from SY_DashBoard_일일집계_FP a
	--     where a.사원코드 = @사원코드
	--	   and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_FP where 사원코드 = a.사원코드 )
	--
	--  select * from #tmp_MMC
	-- 
	-- end
	 
	 
	 -- MP 지점레벨 조회 ///////////////////////////////////////////////////////////  

	 if (@레벨구분 = '05' and @조회구분 = '00') begin

         select   a.집계일자, a.본부, a.지점, a.지점명
				  , a.재적, a.위촉, a.해촉 --, a.재적BP대비_당월
				  , case when 재적BP대비_당월 > 0 then '+'+재적BP대비_당월 else 재적BP대비_당월 end as 재적BP대비_당월
				  , case when 재적BP대비_6월 > 0 then '+'+재적BP대비_6월 else 재적BP대비_6월 end as 재적BP대비_6월
			      , case when 재적BP대비_12월 > 0 then '+'+재적BP대비_12월 else 재적BP대비_12월 end as 재적BP대비_12월
				  --, a.재적BP대비_6월, a.재적BP대비_12월
				  , a.가동율, a.가동율_멘토, a.가동율_독립, a.가동율_멘티, a.가동율_일반
				  , a.총건수, a.인당건수, a.인당건수_멘토, a.인당건수_독립, a.인당건수_멘티, a.인당건수_일반
				  , FLOOR(a.총MIP			/ 1000) AS 총MIP			
				  , FLOOR(a.인당MIP			/ 1000) AS 인당MIP		
				  , FLOOR(a.인당MIP_멘토	/ 1000) AS 인당MIP_멘토
				  , FLOOR(a.인당MIP_독립	/ 1000) AS 인당MIP_독립
				  , FLOOR(a.인당MIP_멘티	/ 1000) AS 인당MIP_멘티
				  , FLOOR(a.인당MIP_일반	/ 1000) AS 인당MIP_일반
				  , A.유지율_2_13응당		
				  , FLOOR(a.유지율_2_13응당_모집	/ 1000) AS 유지율_2_13응당_모집
				  , FLOOR(a.유지율_2_13응당_유지	/ 1000) AS 유지율_2_13응당_유지
				  , A.유지율_13확정		
				  , FLOOR(a.유지율_13확정_모집		/ 1000) AS 유지율_13확정_모집	
				  , FLOOR(a.유지율_13확정_유지		/ 1000) AS 유지율_13확정_유지	
				  , A.유지율_25확정		
				  , FLOOR(a.유지율_25확정_모집		/ 1000) AS 유지율_25확정_모집	
				  , FLOOR(a.유지율_25확정_유지		/ 1000) AS 유지율_25확정_유지
				  , a.순서, a.등록일자
		   from SY_DashBoard_일일집계_본부지점 a
		  where a.지점 =  @점포코드 
		    and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_본부지점 where 지점 = a.지점 )

    end
   
    if (@레벨구분 = '05' and @조회구분 = '01') begin  -- 지점레벨, 월별 재적...
	   
	   select * from SY_DashBoard_직책별월별재직 a
	     where a.지점 = @점포코드 
	       and a.집계일자 = ( select max(집계일자) from SY_DashBoard_직책별월별재직 where 지점 = a.지점 )
		   ORDER BY 월구분

    end


	--if (@레벨구분 = '05' and @조회구분 = '02') begin   -- 지점레벨, 그래프...생산성,
	-- -- drop table #tmp_MMC
	-- create table #tmp_지점별유지율(
	--		 점포코드			varchar(10) not null, 
	--		 구분				varchar(10) null,
	--		 유지율_2_13응당	numeric(5,1) default 0,
	--		 유지율_13확정		numeric(5,1) default 0,
	--		 유지율_25확정		numeric(5,1) default 0
	-- )
	--
	--  insert into #tmp_지점별유지율
	--  select  지점, '달성', 유지율_2_13응당, 유지율_13확정, 유지율_25확정
    --     from SY_DashBoard_일일집계_본부지점 a
	--     where  a.지점 = @점포코드
	--	   and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_본부지점 where 지점 = a.지점 )
	--
	--  insert into #tmp_지점별유지율
	--  select 지점, '기준', 100 - 유지율_2_13응당 , 100 - 유지율_13확정,100 - 유지율_25확정
    --     from SY_DashBoard_일일집계_본부지점 a
	--     where a.지점 = @점포코드
	--	   and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_본부지점 where 지점 = a.지점 )
	--
	--  select * from #tmp_지점별유지율
	-- 
	-- end

   --  본부, 회사 레벨 조회 EP  /////////////////////////////////////////////////////////////////////////////////////////

   if (@레벨구분 in ('02','00') and @조회구분 = '00') begin 
     
	  if (@레벨구분 = '02') begin

			  select 집계일자, a.본부, a.본부명
					, case when 재적BP대비_당월 > 0 then '+'+재적BP대비_당월 else 재적BP대비_당월 end as 재적BP대비_당월
					, 재적
					, case when 재적BP대비_6월 > 0 then '+'+재적BP대비_6월 else 재적BP대비_6월 end as 재적BP대비_6월
					, case when 재적BP대비_12월 > 0 then '+'+재적BP대비_12월 else 재적BP대비_12월 end as 재적BP대비_12월
					  --, 재적BP대비_6월, 재적BP대비_12월
					, 가동율, 총건수, 인당건수
					, FLOOR(총MIP	/ 1000) AS 총MIP			
					, FLOOR(인당MIP	/ 1000) AS 인당MIP

					, G.유지율_2_13응당	, FLOOR(G.유지율_2_13응당_유지고 / 1000) AS 유지율_2_13응당_유지 , FLOOR(G.유지율_2_13응당_모집고 / 1000) AS 유지율_2_13응당_모집
					, G2.유지율_13확정		, FLOOR(G2.유지율_13확정_유지고	/ 1000) AS 유지율_13확정_유지	, FLOOR(G2.유지율_13확정_모집고  / 1000) AS 유지율_13확정_모집
					, G3.유지율_25확정		, FLOOR(G3.유지율_25확정_유지고	/ 1000) AS 유지율_25확정_유지	, FLOOR(G3.유지율_25확정_모집고  / 1000) AS 유지율_25확정_모집
					, 등록일자 
				from SY_DashBoard_일일집계_회사본부 a
				left outer join ( 		
					select  @점포코드 as 본부,  ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_2_13응당  ,
							 sum(유지고) 유지율_2_13응당_유지고, sum(모집고) 유지율_2_13응당_모집고
					   from [dbo].[계약_유지율_보험사항목별] a 
					   INNER JOIN	DBO.F_재적기준(@점포코드,  convert(varchar(6),dateadd(m, -1, @집계일자),112))  AS E ON a.사원코드 = E.사원코드 AND E.집계대상 = 'Y' 
						where a.산출년월 = convert(varchar(6),dateadd(m, -1, @집계일자),112)
						and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6','응당7','응당8','응당9','응당10','응당11','응당12','응당13')
				  and 보험사코드 like 'ISR1%' ) G on a.본부 = G.본부   -- 응당 2~13 유지율

				left outer join ( 		
					select  @점포코드 as 본부,  ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_13확정  ,
							 sum(유지고) 유지율_13확정_유지고, sum(모집고) 유지율_13확정_모집고
					   from [dbo].[계약_유지율_보험사항목별] a 
					   INNER JOIN	DBO.F_재적기준(@점포코드,  convert(varchar(6),dateadd(m, -1, @집계일자),112))  AS E ON a.사원코드 = E.사원코드 AND E.집계대상 = 'Y' 
						where a.산출년월 = convert(varchar(6),dateadd(m, -1, @집계일자),112)
						and 유지율구분 in ('확정13')
				  and 보험사코드 like 'ISR1%' ) G2 on a.본부 = G2.본부   -- 확정 13 유지율

				left outer join ( 		
					select  @점포코드 as 본부,  ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_25확정  ,
							 sum(유지고) 유지율_25확정_유지고, sum(모집고) 유지율_25확정_모집고
					   from [dbo].[계약_유지율_보험사항목별] a 
					   INNER JOIN	DBO.F_재적기준(@점포코드,  convert(varchar(6),dateadd(m, -1, @집계일자),112))  AS E ON a.사원코드 = E.사원코드 AND E.집계대상 = 'Y' 
						where a.산출년월 = convert(varchar(6),dateadd(m, -1, @집계일자),112)
						and 유지율구분 in ('확정25')
				  and 보험사코드 like 'ISR1%' ) G3 on a.본부 = G3.본부   -- 확정 25 유지율

			   where a.본부 = @점포코드
				and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_회사본부 where 본부 = a.본부 )
			 end
 
       if (@레벨구분 = '00') begin

			  select 집계일자, a.본부, a.본부명
					, case when 재적BP대비_당월 > 0 then '+'+재적BP대비_당월 else 재적BP대비_당월 end as 재적BP대비_당월
					, 재적
					, case when 재적BP대비_6월 > 0 then '+'+재적BP대비_6월 else 재적BP대비_6월 end as 재적BP대비_6월
					, case when 재적BP대비_12월 > 0 then '+'+재적BP대비_12월 else 재적BP대비_12월 end as 재적BP대비_12월
					  --, 재적BP대비_6월, 재적BP대비_12월
					, 가동율, 총건수, 인당건수
					, FLOOR(총MIP	/ 1000) AS 총MIP			
					, FLOOR(인당MIP	/ 1000) AS 인당MIP

					, G.유지율_2_13응당	, FLOOR(G.유지율_2_13응당_유지고 / 1000) AS 유지율_2_13응당_유지 , FLOOR(G.유지율_2_13응당_모집고 / 1000) AS 유지율_2_13응당_모집
					, G2.유지율_13확정		, FLOOR(G2.유지율_13확정_유지고	/ 1000) AS 유지율_13확정_유지	, FLOOR(G2.유지율_13확정_모집고  / 1000) AS 유지율_13확정_모집
					, G3.유지율_25확정		, FLOOR(G3.유지율_25확정_유지고	/ 1000) AS 유지율_25확정_유지	, FLOOR(G3.유지율_25확정_모집고  / 1000) AS 유지율_25확정_모집
					, 등록일자 
				from SY_DashBoard_일일집계_회사본부 a
				left outer join ( 		
					select  @점포코드 as 본부,  ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_2_13응당  ,
							 sum(유지고) 유지율_2_13응당_유지고, sum(모집고) 유지율_2_13응당_모집고
					   from [dbo].[계약_유지율_보험사항목별] a  
						where a.산출년월 = convert(varchar(6),dateadd(m, -1, @집계일자),112)
						and 유지율구분 in ('응당2','응당3','응당4','응당5','응당6','응당7','응당8','응당9','응당10','응당11','응당12','응당13')
				  and 보험사코드 like 'ISR1%' ) G on a.본부 = G.본부   -- 응당 2~13 유지율

				left outer join ( 		
					select  @점포코드 as 본부,  ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_13확정  ,
							 sum(유지고) 유지율_13확정_유지고, sum(모집고) 유지율_13확정_모집고
					   from [dbo].[계약_유지율_보험사항목별] a  
						where a.산출년월 = convert(varchar(6),dateadd(m, -1, @집계일자),112)
						and 유지율구분 in ('확정13')
				  and 보험사코드 like 'ISR1%' ) G2 on a.본부 = G2.본부   -- 확정 13 유지율

				left outer join ( 		
					select  @점포코드 as 본부,  ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) 유지율_25확정  ,
							 sum(유지고) 유지율_25확정_유지고, sum(모집고) 유지율_25확정_모집고
					   from [dbo].[계약_유지율_보험사항목별] a  
						where a.산출년월 = convert(varchar(6),dateadd(m, -1, @집계일자),112)
						and 유지율구분 in ('확정25')
				  and 보험사코드 like 'ISR1%' ) G3 on a.본부 = G3.본부   -- 확정 25 유지율

			   where a.본부 = @점포코드
				and a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_회사본부 where 본부 = a.본부 )
			 end

	 -- select distinct 직책 From 사원마스터V 
	 -- select distinct 직책코드 From 사원마스터V 
	 -- select distinct 권한코드,권한명 From 사원마스터V 
	 -- select distinct 직책 From SY_DashBoard_일일집계_FP
	 -- 
	 -- exec P_SY_DashBoard_조회 '01','00','','0000000001'
   end

  -- 지점별 리스트  

 -- 점포별 재적
  if (@레벨구분 in ('02','00') and @조회구분 = '01')  
     select -- a.지점명,
	       a.지점, a.지점명+'( '+ isnull(convert(varchar,bp.재적bp_당월),0)+' )' as 지점명,
	        b.권한명 as 직책, 
			case a.직책 when '00023' then 1
			            when '00032' then 2
						when '00025' then 3
						else 4 end 멘토순서,							
			 sum(재적대상여부) 재적 ,
			 max(og.순서3) 점포순서
			  
	  from SY_DashBoard_일일집계_FP a(nolock) 
		   inner join 점포마스터 og on a.지점 = og.점포코드 AND 사용여부 = 'T'
		   inner join SY_권한관리 b on a.직책 = b.권한코드 
		   left outer join ( 
			select 
			  점포코드,
			  case substring(@집계일자,5,2)    when '01' then  p.재적_1월 
										 when '02' then  p.재적_2월
										 when '03' then  p.재적_3월
										 when '04' then  p.재적_4월
										 when '05' then  p.재적_5월
										 when '06' then  p.재적_6월
										 when '07' then  p.재적_7월
										 when '08' then  p.재적_8월
										 when '09' then  p.재적_9월
										 when '10' then  p.재적_10월
										 when '11' then  p.재적_11월
										 when '12' then  p.재적_12월
				else '' end 재적bp_당월
			  from SY_점포KPI p where 목표년도 = left(@조회년월,4)
			  ) bp on a.지점 = bp.점포코드 
	  where a.집계일자 =  @집계일자
	    and a.본부 =  case when @레벨구분 = '02' then @점포코드 else a.본부 end
	    and a.직책  in ('00023','00032','00025','00027')
		--and a.본부  = case when @레벨구분 = '02' then @점포코드 else a.본부 end
	 group by a.지점명,a.지점, a.직책, b.권한명  ,bp.재적bp_당월
	 order by 점포순서, 멘토순서 ASC

-- 점포별  목표BP 대비 구하기
  -- 가동율, 인당건수, 인당MIP
  if (@레벨구분 in ('02','00') and @조회구분 = '02')  
   select a.지점명, a.지점
		 , case when a.가동율 >= 75.0 then a.가동율 else a.가동율 * -1 end 가동율
		 , case when a.인당건수 >= 3.0 then a.인당건수 else a.인당건수 * -1 end 인당건수
		 , case when a.인당MIP >= 500000.0 then FLOOR(a.인당MIP/ 1000) else FLOOR((a.인당MIP * -1)/ 1000) end 인당MIP
		 , og.순서3
         from SY_DashBoard_일일집계_본부지점 a
		inner join 점포마스터 og on a.지점 = og.점포코드 and og.사용여부 ='T'
		 left outer join SY_점포KPI b on a.지점 = b.점포코드 and b.목표년도 = left(a.집계일자,4)
	     where a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_본부지점 where 지점 = a.지점 )
		   and a.본부 =  case when @레벨구분 = '02' then @점포코드 else a.본부 end
		 order by 순서3

  -- 유지율_2_13응당, 유지율_13확정, 유지율_25확정 그래프
  if (@레벨구분 in ('02','00') and @조회구분 = '03')  
       select a.지점명, a.지점, a.유지율_2_13응당, a.유지율_13확정, a.유지율_25확정, og.순서3
         from SY_DashBoard_일일집계_본부지점 a
		 inner join 점포마스터 og on a.지점 = og.점포코드 and og.사용여부 ='T'
		 left outer join SY_점포KPI b on a.지점 = b.점포코드 and b.목표년도 = left(a.집계일자,4)
	     where a.집계일자 = ( select max(집계일자) from SY_DashBoard_일일집계_본부지점 where 지점 = a.지점 )
		   and a.본부 =  case when @레벨구분 = '02' then @점포코드 else a.본부 end
		  order by 순서3


  -- 유지율 6개월간 그래프 자료 생성
  if (@레벨구분 = '99' and @조회구분 = '04')  -- 설계사 레벨, 유지율 본인 6개월간 추가
     select 사원코드, 기준년월+'01' AS 기준년월, 유지율26응당, 유지율213확정, 유지율_225IQA
	  from SY_DashBoard_일일집계_유지율 
	   where 집계일자 = @집계일자
	     and 사원코드 = @사원코드 
		order by 기준년월 
		 
		
   if (@레벨구분 = '05' and @조회구분 = '04')  -- 지점 레벨, 유지율   6개월간 추가
--     select 지점코드, 기준년월+'01' AS 기준년월, 유지율26응당, 유지율213확정, 유지율_225IQA
	  select 지점코드, 기준년월+'01' AS 기준년월, 유지율_213응당, 유지율_13확정, 유지율_25확정
	  from SY_DashBoard_일일집계_유지율_지점 
	   where 집계일자 = @집계일자
	     and 지점코드 = @점포코드 
		order by 기준년월		   
	  



	--  select 유지율26응당, 유지율213확정, 유지율_225IQA,* from SY_DashBoard_일일집계_유지율 where 사원코드 = '000894' AND 집계일자 = '20190531' order by 기준년월