  /*
  DESC : MDRT 집계,  말일자, 15일날,  Job 으로 생성해야함.
         현재월에서, M-3월을 돌린다.
  2019.04.03
  IC,Kim

  select * from  SY_JOB_이력관리
  -- drop table SY_JOB_이력관리
  create table SY_JOB_이력관리(
  프로시저명       varchar(50) null,
  처리빈도         varchar(10) null,  -- D:daily, D2:일2회, D3:일3회..., T:timely, W:weekly, w1 :주1회,W2:주2회,M:monthly, M1,M2... 
  처리내용         varchar(100) null,
  처리구분         varchar(1) null,   -- ' S:시작 , E:종료 '
  처리시간         datetime default getdate(),
  처리메시지       varchar(100) null
  )
 --  select* from Promotion_MMC_Racing
  */
-- exec P_Promotion_MMC_집계 '2018'
-- exec P_Promotion_MMC_집계 '2019'

 CREATE proc [dbo].[P_Promotion_MMC_집계]
  @기준년도  varchar(4) 
 as

 set nocount on;
 SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

 declare @nowYY varchar(4),
         @nowDD varchar(2),
		 @시작년월 varchar(6),
		 @종료년월 varchar(6),
		 @수수료시작년월 varchar(6),
		 @유지율집계_1월 varchar(6),
		 @유지율집계_2월 varchar(6),
		 @유지율집계_3월 varchar(6),
		 @유지율집계_4월 varchar(6),
		 @유지율집계_5월 varchar(6),
		 @유지율집계_6월 varchar(6),
		 @유지율집계_7월 varchar(6),
		 @유지율집계_8월 varchar(6),
		 @유지율집계_9월 varchar(6),
		 @유지율집계_10월 varchar(6),
		 @유지율집계_11월 varchar(6),
		 @유지율집계_12월 varchar(6),
		 @유지율집계현시점 VARCHAR(6)	--현재 2019.06 이면 mmc조회데이터는 4월까지 나옴. 7월이면 5월까지.. 따라서 EXEC로 유지율SP 호출되는 매개변수(산출년월+1)에 의해 2019.06 + 1월 해줘야함. 

		 
		 select @시작년월 =  convert(varchar(4),dateadd(y,-1,@기준년도),112) + '12'
         select @종료년월 =  @기준년도 + '11'
		 select @유지율집계_1월 = @기준년도 + '01'	--2월로 집계실행시, 산출년월 1월로 추출되어 업적년월로 매핑이됨.
		 select @유지율집계_2월 = @기준년도 + '02'	--3월로 집계실행시, 산출년월 2월로 추출되어 업적년월로 매핑이됨.
		 select @유지율집계_3월 = @기준년도 + '03'	--4월로 집계실행시, 산출년월 3월로 추출되어 업적년월로 매핑이됨.
		 select @유지율집계_4월 = @기준년도 + '04'	--5월로 집계실행시, 산출년월 4월로 추출되어 업적년월로 매핑이됨.
		 select @유지율집계_5월 = @기준년도 + '05'	--6월로 집계실행시, 산출년월 5월로 추출되어 업적년월로 매핑이됨.
		 select @유지율집계_6월 = @기준년도 + '06'	--7월로 집계실행시, 산출년월 6월로 추출되어 업적년월로 매핑이됨.
		 select @유지율집계_7월 = @기준년도 + '07'	--8월로 집계실행시, 산출년월 7월로 추출되어 업적년월로 매핑이됨.
		 select @유지율집계_8월 = @기준년도 + '08'	--9월로 집계실행시, 산출년월 8월로 추출되어 업적년월로 매핑이됨.
		 select @유지율집계_9월 = @기준년도 + '09'	--10월로 집계실행시, 산출년월 9월로 추출되어 업적년월로 매핑이됨.
		 select @유지율집계_10월 = @기준년도 + '10'	--11월로 집계실행시, 산출년월 10월로 추출되어 업적년월로 매핑이됨.
		 select @유지율집계_11월 = @기준년도 + '11'	--12월로 집계실행시, 산출년월 11월로 추출되어 업적년월로 매핑이됨.
		 select @유지율집계_12월 = @기준년도 + '12'--convert(varchar(4),dateadd(y,1,@기준년도),112) + '01' --xxxx년+1.01월로 집계실행시, 산출년월 12월로 추출되어 업적년월로 매핑이됨.	
		 SELECT @유지율집계현시점 = left(convert(varchar(10),getdate(),112),6)--left(convert(varchar(10),dateadd(mm,1,getdate()),112),6)
		 
		 
  -- 매월 특정일에 돌릴것.
  --if @nowDD not in ('01','02','03','15','16','17') begin  
  --   return;
  --end;

 -- job 처리이력 생성
  exec P_SY_JOB_이력관리 'P_Promotion_MMC_집계','M3','MMC 월별집계생성','S','start'

  -- drop table   #tmp_Promotion_MMC_Racing
create table #tmp_Promotion_MMC_Racing(
업적년월               varchar(6) not null,
사원코드               varchar(10) not null,
위촉일자               varchar(8) null,

모집MC_MET             numeric(18,0) default 0,
NMC_MET                numeric(18,0) default 0,
NMC_PB                 numeric(18,0) default 0,
NMC_타생보             numeric(18,0) default 0,
NMC_TOTAL              numeric(18,0) default 0,  -- 성적이월NMC (합계)
환수예정MC_MET         numeric(18,0) default 0,
환수예정MC_타생보      numeric(18,0) default 0,
유지율_정산마감        numeric(6,2)  default 0,   -- 2~13회 통산유지율 정산마감
유지율_월마감          numeric(6,2)  default 0    -- 2~13회 통산유지율 월마감
)
-- select * from #tmp_Promotion_MMC_Racing

  -- 1. 성적이월NMC , 유지율 
  -- ※성적이월NMC : 성적이월되지 않는 NMC (당월MC - 환수성적 + 부활성적 +(-) 대체성적) 
  -- 성적이월NMC는 당월 성적값.(이월 되지 않는 값)모집MC_MET + NMC_MET + NMC_PB + NMC_타생보
  insert into #tmp_Promotion_MMC_Racing(업적년월, 사원코드, 모집MC_MET, NMC_MET,NMC_타생보 )--환수예정MC ,
  select 산출년월, 사원코드,
		 sum(case when 보험사코드 = 'ISR112' then MC ELSE 0 END) AS 모집MC, 
         --sum(case when 보험사코드 = 'ISR112' then 본인계약제외NMC else 0 end) as MMC_MET,  -- 본인계약 제외..
		 sum(case when 보험사코드 = 'ISR112' then (성적이월NMC - 본인계약MC) else 0 end) as MMC_MET,  -- 본인계약 제외..

         --sum(case when 보험사코드 = 'ISR112' then 0 else 성적이월NMC end) as MMC_타생보
		 sum(case when 보험사코드 = 'ISR112' then 0 else (성적이월NMC - 본인계약MC) end) as MMC_타생보

		 --sum(환수성적) 환수성적,		 
		 --case when SUM(확정13모집) = 0 then 0 else ROUND(((SUM(확정13유지) / 1000) / (SUM(확정13모집) / 1000)) * 100, 1, 1) end as 유지율 
    from 계약_유지율_보험사별 a  
         inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만. 
   where 산출년월 between @시작년월  and @종료년월
   group by 산출년월, 사원코드 
   
  --1-1 유지율상세_정산마감 , 유지율상세_월마감
	create table #유지율상세_정산마감(
	산출년월		varchar(6)
	,본부명			nvarchar(50)
	,지점명			nvarchar(50)
	,사원코드		nvarchar(10)
	,사원명			nvarchar(40)
	,보험사코드		nvarchar(10)
	,보험사명		nvarchar(10)
	,증권번호		nvarchar(50)
	,상품명			nvarchar(200)
	,계약자명		nvarchar(100)
	,계약일자		nvarchar(8)
	,계약상태		nvarchar(20)
	,경과회차		int
	,최종납입월도	int
	,최종납입회차	int
	,모집고			numeric(18,0)
	,유지고			numeric(18,0)
	)

	create table #유지율상세_월마감(
	산출년월		varchar(6)
	,본부명			nvarchar(50)
	,지점명			nvarchar(50)
	,사원코드		nvarchar(10)
	,사원명			nvarchar(40)
	,보험사코드		nvarchar(10)
	,보험사명		nvarchar(10)
	,증권번호		nvarchar(50)
	,상품명			nvarchar(200)
	,계약자명		nvarchar(100)
	,계약일자		nvarchar(8)
	,계약상태		nvarchar(20)
	,경과회차		int
	,최종납입월도	int
	,최종납입회차	int
	,모집고			numeric(18,0)
	,유지고			numeric(18,0)
	)
  --1-2 유지율상세 insert
	if @유지율집계현시점 >= @유지율집계_1월	--현재 집계일자가 2019.06 이라면 @유지율집계현시점:201906, @유지율집계_1월:201901
	begin
	insert into #유지율상세_정산마감
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_1월 , '확정', 2, 13	--결과 : 산출년월201812

	insert into #유지율상세_월마감
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_1월 , '응당', 2, 13	--결과 : 산출년월201812
	end

	if @유지율집계현시점 >= @유지율집계_2월	--현재 집계일자가 2019.06 이라면 @유지율집계현시점:201906, @유지율집계_2월:201902
	begin
	insert into #유지율상세_정산마감														 	    
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_2월 , '확정', 2, 13	--결과 : 산출년월201901

	insert into #유지율상세_월마감														 	    
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_2월 , '응당', 2, 13	--결과 : 산출년월201901
	end

	if @유지율집계현시점 >= @유지율집계_3월	--현재 집계일자가 2019.06 이라면 @유지율집계현시점:201906, @유지율집계_3월:201903
	begin
	insert into #유지율상세_정산마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_3월 , '확정', 2, 13	--결과 : 산출년월201902

	insert into #유지율상세_월마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_3월 , '응당', 2, 13	--결과 : 산출년월201902
	end
	
	if @유지율집계현시점 >= @유지율집계_4월	--현재 집계일자가 2019.06 이라면 @유지율집계현시점:201906, @유지율집계_4월:201904
	begin
	insert into #유지율상세_정산마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_4월 , '확정', 2, 13	--결과 : 산출년월201903

	insert into #유지율상세_월마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_4월 , '응당', 2, 13	--결과 : 산출년월201903
	end
	
	if @유지율집계현시점 >= @유지율집계_5월	--현재 집계일자가 2019.06 이라면 @유지율집계현시점:201906, @유지율집계_5월:201905
	begin
	insert into #유지율상세_정산마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_5월 , '확정', 2, 13	--결과 : 산출년월201904

	insert into #유지율상세_월마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_5월 , '응당', 2, 13	--결과 : 산출년월201904
	end

	if @유지율집계현시점 >= @유지율집계_6월	--현재 집계일자가 2019.06 이라면 @유지율집계현시점:201906, @유지율집계_6월:201906
	begin
	insert into #유지율상세_정산마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_6월 , '확정', 2, 13	--결과 : 산출년월201905

	insert into #유지율상세_월마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_6월 , '응당', 2, 13	--결과 : 산출년월201905
	end
	
	if @유지율집계현시점 >= @유지율집계_7월	--현재 집계일자가 2019.06 이라면 @유지율집계현시점:201906, @유지율집계_7월:201907
	begin
	insert into #유지율상세_정산마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_7월 , '확정', 2, 13	--결과 : 산출년월201906

	insert into #유지율상세_월마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_7월 , '응당', 2, 13	--결과 : 산출년월201906
	end

	if @유지율집계현시점 >= @유지율집계_8월	--현재 집계일자가 2019.06 이라면 @유지율집계현시점:201906, @유지율집계_8월:201908
	begin
	insert into #유지율상세_정산마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_8월 , '확정', 2, 13	--결과 : 산출년월201907

	insert into #유지율상세_월마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_8월 , '응당', 2, 13	--결과 : 산출년월201907
	end

	if @유지율집계현시점 >= @유지율집계_9월	--현재 집계일자가 2019.06 이라면 @유지율집계현시점:201906, @유지율집계_9월:201909
	begin
	insert into #유지율상세_정산마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_9월 , '확정', 2, 13	--결과 : 산출년월201908

	insert into #유지율상세_월마감														 		 	  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_9월 , '응당', 2, 13	--결과 : 산출년월201908
	end

	if @유지율집계현시점 >= @유지율집계_10월--현재 집계일자가 2019.06 이라면 @유지율집계현시점:201906, @유지율집계_10월:201910
	begin
	insert into #유지율상세_정산마감																		  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_10월, '확정', 2, 13	--결과 : 산출년월201909

	insert into #유지율상세_월마감																		  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_10월, '응당', 2, 13	--결과 : 산출년월201909
	end

	if @유지율집계현시점 >= @유지율집계_11월--현재 집계일자가 2019.06 이라면 @유지율집계현시점:201906, @유지율집계_11월:201911
	begin
	insert into #유지율상세_정산마감																		  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_11월, '확정', 2, 13	--결과 : 산출년월201910

	insert into #유지율상세_월마감																		  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_11월, '응당', 2, 13	--결과 : 산출년월201910
	end
	
	if @유지율집계현시점 >= @유지율집계_12월--현재 집계일자가 2019.06 이라면 @유지율집계현시점:201906, @유지율집계_11월:201912
	begin
	insert into #유지율상세_정산마감																		  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_12월, '확정', 2, 13	--결과 : 산출년월201911

	insert into #유지율상세_월마감																		  
	EXEC P_ContractKeepRatePer_유지율상세_조회 '0000000001', '', @유지율집계_12월, '응당', 2, 13	--결과 : 산출년월201911
	end
--  select 
--	산출년월,사원코드
--	, case when sum(모집고) = 0 then 0 else ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) end as 유지율
--  into #tmp_유지율
--  from 계약_유지율_보험사항목별 a
--  inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T' and c.STR_RELATION2 = 'L' -- 생보만.
--  where 산출년월 between  @시작년월  and @종료년월 and 유지율구분 = '확정2~13' --and 보험사코드 != 'ISR112' 
--  group by 산출년월,사원코드,유지율구분

  --1-3 유지율상세에서 모집고,유지고 sum하여 유지율 추출.
  --산출기준 : 계약기간이 전년도 11월 ~ 현재년도 10월까지
  --정산마감
	select 
		산출년월
		, 사원코드
		,  case when sum(모집고) = 0 then 0 else ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) end as 유지율_정산마감
	into #유지율추출_정산마감 
	from #유지율상세_정산마감
	where LEFT(계약일자,6) >= convert(varchar(4),dateadd(yy,-1,@기준년도),112)+'11' and LEFT(계약일자,6) <= @기준년도+'10' 
	group by 산출년월,사원코드

  --월마감
	select 
		산출년월--LEFT(convert(varchar,dateadd(m,1,convert(date,산출년월+'01')),112),6) 산출년월
		, 사원코드
		,  case when sum(모집고) = 0 then 0 else ROUND(((SUM(유지고) / 1000) / (SUM(모집고) / 1000)) * 100, 1, 1) end as 유지율_월마감
	into #유지율추출_월마감 
	from #유지율상세_월마감
	where LEFT(계약일자,6) >= convert(varchar(4),dateadd(yy,-1,@기준년도),112)+'11' and LEFT(계약일자,6) <= @기준년도+'10'
	group by 산출년월,사원코드

  --1-4 유지율 update
  --정산마감
  update a
      set 유지율_정산마감 = b.유지율_정산마감
   from #tmp_Promotion_MMC_Racing a
   left outer join #유지율추출_정산마감 b on a.사원코드 = b.사원코드 and a.업적년월 = LEFT(convert(varchar,dateadd(m,1,convert(date,b.산출년월+'01')),112),6)	--EXEC P_ContractKeepRatePer_유지율상세_조회 위에서 실행결과로 산출년월(업적년월-1월)이 나와서 +1로 업적년월에 맞춘다.

  --월마감
  update a
      set 유지율_월마감 = b.유지율_월마감
   from #tmp_Promotion_MMC_Racing a
   left outer join #유지율추출_월마감 b on a.사원코드 = b.사원코드 and a.업적년월 = LEFT(convert(varchar,dateadd(m,1,convert(date,b.산출년월+'01')),112),6)		--EXEC P_ContractKeepRatePer_유지율상세_조회 위에서 실행결과로 산출년월(업적년월-1월)이 나와서 +1로 업적년월에 맞춘다.

--  update a
--      set 유지율 = b.유지율
--	 from #tmp_Promotion_MMC_Racing a
--	 inner join #tmp_유지율 b on a.사원코드 = b.사원코드 and a.업적년월 = b.산출년월 

  -- 2.PB(지급/환수/적립액도 포함되어야 함으로 : 2019.07.05 백성흠 수정)
  -- insert into #tmp_Promotion_MMC_Racing(업적년월, 사원코드,NMC_PB) 
  ------------------------------------------------------------------------------------------------------------//시작
    /*
     select LEFT(convert(varchar,dateadd(m,-1,convert(date,지급년월+'01')),112),6) as 지급년월, 사원코드,
	        sum(지급액) PB
	  into #tmp_PB
	  from Pay_지급수수료_수수료합계 
    where LEFT(convert(varchar,dateadd(m,-1,convert(date,지급년월+'01')),112),6) between @시작년월  and @종료년월  -- 수수료의 지급년도는 업적년월 +1 월임.
	  and 수수료코드 ='MT00002'-- Met PB1
	  group by 지급년월, 사원코드
    */  
	
	--PB(지급/환수/적립액도 포함되어야 함으로 : 2019.07.05 백성흠 수정)
     SELECT CONVERT(VARCHAR(6),DATEADD(M,-1,지급년월+'01'),112) AS 지급년월, 사원코드, SUM(지급액) AS PB
	  INTO #tmp_PB
	  FROM Pay_지급수수료_인명별항목 (NOLOCK) 
     WHERE CONVERT(VARCHAR(6),DATEADD(M,-1,지급년월+'01'),112) BETWEEN @시작년월  AND @종료년월  -- 수수료의 지급년도는 업적년월 +1 월임.
	   AND 수수료코드 = 'MT00002'-- MET PB1
	 GROUP BY 지급년월, 사원코드
  ------------------------------------------------------------------------------------------------------------//끝

   update a
      set NMC_PB = b.PB
	 from #tmp_Promotion_MMC_Racing a
	 inner join #tmp_PB b on a.사원코드 = b.사원코드 and a.업적년월 = b.지급년월 

    DROP TABLE #tmp_PB;

  -- 3.환수성적(MET)
	  select LEFT(convert(varchar,dateadd(m,-2,convert(date,산출년월+'01')),112),6) as 산출년월,사원코드,환수성적
	  into #tmp_환수성적_MET
	  from
	  (
		select LEFT(convert(varchar,dateadd(m,2,convert(date,산출년월+'01')),112),6) 산출년월, 사원코드,--LEFT(convert(varchar,dateadd(m,2,convert(date,산출년월+'01')),112),6)
			sum(case when (a.보험사코드 = 'ISR112') then 환수성적 else 0 end) as 환수성적	--생보(MET)
		from 계약_유지율_보험사별 a  
	   inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T'  and c.STR_RELATION2 = 'L' -- 생보만. 
	   where 산출년월 between @시작년월 and @종료년월 
	   group by 산출년월, 사원코드     
	   )A
	

	 --환수(MET) update
	 update a
      set 환수예정MC_MET = b.환수성적
	 from #tmp_Promotion_MMC_Racing a
	 left outer join #tmp_환수성적_MET b on a.사원코드 = b.사원코드 and a.업적년월 = b.산출년월 

  -- 3.환수성적(타생보)
	  select LEFT(convert(varchar,dateadd(m,-2,convert(date,산출년월+'01')),112),6) as 산출년월,사원코드,환수성적
	  into #tmp_환수성적_타생보
	  from
	  (
		select LEFT(convert(varchar,dateadd(m,2,convert(date,산출년월+'01')),112),6) 산출년월, 사원코드,--LEFT(convert(varchar,dateadd(m,2,convert(date,산출년월+'01')),112),6)
			 sum(case when (a.보험사코드 <> 'ISR112') then 환수성적 else 0 end) as 환수성적	--타생보
		from 계약_유지율_보험사별 a  
	   inner join sy_hrcode c on a.보험사코드 = c.CD_CODE and c.cl_code = 'IS01' and c.yn_use = 'T'  and c.STR_RELATION2 = 'L' -- 생보만. 
	   where 산출년월 between @시작년월 and @종료년월
	   group by 산출년월, 사원코드     
	   )A



	 --환수(타생보) update
	 update a
      set 환수예정MC_타생보 = b.환수성적
	 from #tmp_Promotion_MMC_Racing a
	 left outer join #tmp_환수성적_타생보 b on a.사원코드 = b.사원코드 and a.업적년월 = b.산출년월
 /*
     select *
	  from #tmp_PB a
	 left outer join #tmp_Promotion_MMC_Racing b on a.사원코드 = b.사원코드 and a.지급년월 = b.업적년월 
	 where b.사원코드 is  null
	   and a.PB <> 0
	   */ 

  -- 00. Point : Total 값셋팅
   update a
    set NMC_TOTAL =  NMC_MET + NMC_PB + NMC_타생보--모집MC_MET + 
   from #tmp_Promotion_MMC_Racing a

  
   delete a from Promotion_MMC_Racing a
     where 기준년도 = @기준년도

    insert into Promotion_MMC_Racing(기준년도, 업적년월,사원코드, 모집MC_MET,NMC_MET,NMC_PB,NMC_타생보, Point, 환수예정MC_MET, 환수예정MC_타생보, 통산유지율_정산마감, 통산유지율_월마감, 등록사원코드)
    select @기준년도, 업적년월, 사원코드, 모집MC_MET, NMC_MET,NMC_PB,NMC_타생보,NMC_TOTAL, 환수예정MC_MET, 환수예정MC_타생보, 유지율_정산마감, 유지율_월마감,  'admin'
	 from #tmp_Promotion_MMC_Racing
	
	
	-- 작업이력...E end  
	declare @errMSG varchar(100) = ERROR_MESSAGE(); 
	exec P_SY_JOB_이력관리 'P_Promotion_MMC_집계','M3','MMC 월별집계생성','E',@errMSG
	 
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;