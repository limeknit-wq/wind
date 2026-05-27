
-- 보고서_02_지점별,보험사별수수료

/*
  정기보고서 - 2
   : 정기보고서_02_지점별.보험사별.수수료현황
  2020.10.26
  IC,Kim

*/

-- P_리스크_정기보고서_02_수수료현황 's','2020','3','admin'
--  
-- P_리스크_정기보고서_02_수수료현황 'g','','','admin'
 

CREATE proc [dbo].[P_리스크_정기보고서_02_수수료현황]  
@구분          varchar(1) = 'i',  -- i:생성, s:조회, g:Max 집계년월
@기준년도      varchar(4) = '',
@기준분기      varchar(1) = '',
@작업사원      varchar(10)=''

as 
  set nocount on;

 declare @분기종료일 varchar(8),
         @분기F  varchar(6),
		 @분기T  varchar(6)

  if @기준분기 = '1' begin
      set @분기종료일 = @기준년도+'0331'
	  --set @분기F = @기준년도 +'01'
	  set @분기T = @기준년도 +'03'
  end
  if @기준분기 = '2' begin
       set @분기종료일 = @기준년도+'0631'
	   --set @분기F = @기준년도 +'04'
	   set @분기T = @기준년도 +'06'
  end
  if @기준분기 = '3' begin
        set @분기종료일 = @기준년도+'0931'
		--set @분기F = @기준년도 +'07'
	    set @분기T = @기준년도 +'09'
  end
  if @기준분기 = '4' begin
       set @분기종료일 = @기준년도+'1231'
	   --set @분기F = @기준년도 +'10'
	   set @분기T = @기준년도 +'12'
  end

  -- 1분기부터 누적합산이기에, 시작분기는 1분기부터..무조건
  set @분기F = @기준년도 + '01';


  
if (@구분 = 'g') begin --- max 집계년월 --------------------------------------------------

	  SELECT TOP 1 MAX(A.년도) AS 최종년도, MAX(기준분기) AS 최종분기
	    FROM 리스크_정기보고서_02_수수료현황 AS B(nolock)
	   INNER JOIN
		(SELECT TOP 1 MAX(기준년도) AS 년도 FROM 리스크_정기보고서_02_수수료현황(nolock)) AS A
	    ON A.년도 = B.기준년도

 end


if (@구분 = 's') begin  -- 조회 -------------------------------------------------------------------------
 
    declare @MSG varchar(100)

    if not exists( select 1 from 리스크_정기보고서_02_수수료현황 (nolock)  where 기준년도 = @기준년도   and 기준분기 = @기준분기) 
	BEGIN
			SET @MSG = '[' + @기준년도 +  '-'+@기준분기+'분기] 아직 자료생성이 되지 않았습니다.';

			RAISERROR(@MSG,16,-1)
			RETURN
	END
    
	--	select CASE WHEN b.사업단명 is null THEN '전체' ELSE b.사업단명 END AS 사업단명 , a.*
		select a.*
		  into #tmp_결과  -- drop table #tmp_결과
		 from 리스크_정기보고서_02_수수료현황 a (nolock)
		  where 기준년도 = @기준년도
		    and 기준분기 = @기준분기
			order by a.순서3
		 
		--  select * from #tmp_결과

		-- 동적 Pivot 적용 -------------------------------------

		declare @COLUMNS varchar(Max)
		declare @SQL     varchar(MAx)

		--1. 컬럼셋팅
		set @COLUMNS = '' --'[지점명],[지점코드],';

		select @COLUMNS = @COLUMNS + '['+보험사명+'],'
		  from (
		        select distinct 보험사명 ,보험사코드 from #tmp_결과 where 보험사명 is not null  
			   ) as Insu
		  order by 보험사코드 
		
		set @COLUMNS = left(@COLUMNS,len(@COLUMNS) -1)
		-- print @COLUMNS

		-- 2. 데이터 추출 (동적처리)
		set @SQL =' 
		    select * 
			   from (
			          select  사업단명, 지점명, 지점코드, 보험사명  ,지급수수료 --, 순서3
					    from #tmp_결과
					) as result
			 pivot ( 
			         sum(지급수수료) 
					 for 보험사명 in (' +@COLUMNS+ ')
					) as pivot_result
			order by 지점코드
		   '
         exec(@SQL);
  


 end
 
 if (@구분 = 'i')  begin  -- 생성   ------------------------------------------------------------------------------------------   
 
        -- 대상 지점 가져오기...
         select @기준년도 as 기준년도, @기준분기 as 기준분기, 점포코드 , 사업단명, 점포명 as 지점명, 협회지점번호 as 지점코드 , 순서3  
		    into #tmp_지점수수료
			from 점포마스터v a
			left outer join SY_HRCODE b(nolock) on a.지역코드 = b.CD_CODE and b.CL_CODE ='IS20'
			where 점포분류 = '04'
			  and 협회등록유무 = 'T'
			  and ( isnull(a.협회폐쇄일,'') = '' or a.협회폐쇄일 >  @기준년도+@분기종료일 )
			order by 순서3
			 
			-- select * from #tmp_지점수수료
      /*  -- 지급수수료 기준.
		select isnull(a.사업단명,'') 사업단명, a.점포코드,a.지점명, a.지점코드, b.제휴사 as 보험사코드, b.제휴사명 as 보험사명, a.순서3,  sum(b.지급액) 지급수수료 
		  into #tmp_지점별보험사별  -- drop table #tmp_지점별보험사별
		  from #tmp_지점수수료 a
		  --inner join 사원마스터v_상세 a2(nolock) on a.지점코드 = a2.협회지점번호
		  inner join 수수료상세_사원V b(nolock) on a.점포코드 = b.지점코드 
		 where 업적년월 between @분기F and @분기T
		   and isnull(b.제휴사,'') <> ''
		   --and isnull(a.사업단명,'') <> ''
		 group by isnull(a.사업단명,''), a.점포코드,a.지점명, a.지점코드,b.제휴사, b.제휴사명, a.순서3 
		 -- order by a.순서3
		  -- 14초
    */
	    -- 수입수수료기준으로 변경.
	    select isnull(a.사업단명,'') 사업단명, a.점포코드,a.지점명, a.지점코드, b.제휴사 as 보험사코드, b.제휴사명 as 보험사명, a.순서3
		      ,  sum(isnull(초회수수료,0)+isnull(유지수수료,0)+ISNULL(환수수수료,0) + ISNULL(기타수수료,0)) 지급수수료 
		  into #tmp_지점별보험사별  -- drop table #tmp_지점별보험사별
		  from #tmp_지점수수료 a 
		  inner join Pay_증권번호별수수료v b(nolock) on a.점포코드 = b.지점코드 
		 where b.업적년월 between @분기F and @분기T
		   and isnull(b.제휴사,'') <> ''
		   --and isnull(a.사업단명,'') <> ''
		 group by isnull(a.사업단명,''), a.점포코드,a.지점명, a.지점코드,b.제휴사, b.제휴사명, a.순서3 
		 -- order by a.순서3
		  -- 14초

		  
		  -- 수입수수료 기준...
		  --select top 1000 지점코드, isnull(초회수수료,0)+isnull(유지수수료,0)+ISNULL(환수수수료,0) + ISNULL(기타수수료,0),* from Pay_증권번호별수수료v where 업적년월 ='202105'  



		 -- 0-1.회사전체 합계
		  insert into #tmp_지점별보험사별(사업단명, 점포코드, 지점명, 지점코드, 보험사코드, 보험사명, 순서3,지급수수료)
		   select '전체' , '0' 점포코드,'전체' 지점명, '0' 지점코드, 보험사코드,  보험사명, 0 순서3, sum(지급수수료) 지급수수료
		   from #tmp_지점별보험사별  
		    where 보험사코드 like 'ISR%'
		   group by 보험사코드, 보험사명


		-- 0-2. 지점별 : 생보소계, 손보소계, 전체합계 넣기
		 --  전체합계 넣기
		insert into #tmp_지점별보험사별(사업단명, 점포코드, 지점명, 지점코드, 보험사코드, 보험사명, 순서3,지급수수료)
		select 사업단명,'3',지점명, 지점코드, 'ISR399', '합계', 1 순서3, sum(지급수수료) 지급수수료
		  from #tmp_지점별보험사별 
		 where 보험사코드 like 'ISR%'
		 group by 사업단명,지점명, 지점코드
		-- 생보소계 
		insert into #tmp_지점별보험사별(사업단명,점포코드, 지점명, 지점코드, 보험사코드, 보험사명, 순서3,지급수수료)
		select 사업단명,'1',지점명, 지점코드, 'ISR199', '생보소계', 순서3, sum(지급수수료) 지급수수료
		  from #tmp_지점별보험사별
		 where 보험사코드 like 'ISR1%'
		 group by 사업단명,지점명, 지점코드,순서3
		 --  손보소계 
		insert into #tmp_지점별보험사별(사업단명,점포코드, 지점명, 지점코드, 보험사코드, 보험사명, 순서3,지급수수료)
		select 사업단명,'2',지점명, 지점코드, 'ISR299', '손보소계', 순서3, sum(지급수수료) 지급수수료
		  from #tmp_지점별보험사별
		 where 보험사코드 like 'ISR2%'
		 group by 사업단명,지점명, 지점코드,순서3
		

		 -- 기자료 삭제
		 delete 리스크_정기보고서_02_수수료현황 where 기준년도 = @기준년도 and 기준분기 = @기준분기 
		 
		 -- 신규등록.
		 insert into 리스크_정기보고서_02_수수료현황(
		             기준년도, 기준분기,사업단명, 점포코드, 보험사코드, 지점명, 지점코드
					 , 보험사명, 지급수수료, 순서3, 등록사원코드, 등록일자)
		 select @기준년도,@기준분기,사업단명, 점포코드, 보험사코드, 지점명, 지점코드,
		        보험사명, 지급수수료, 순서3, 'admin', getdate()
		  from #tmp_지점별보험사별
		 where 보험사코드 <> '00000'
		   
		
 end 

 /*
    -- drop table 리스크_정기보고서_02_수수료현황
  	create table 리스크_정기보고서_02_수수료현황(
	기준년도            varchar(4) not null,
	기준분기			varchar(1) not null,
	사업단명            varchar(80) not null,
	점포코드            varchar(10) not null,
	지점코드            varchar(20) not null,
	보험사코드          varchar(20) not null,
	
	지점명				varchar(100) null,	  
	보험사명            varchar(30) null,
	지급수수료          numeric(18,0) default 0,
	순서3               numeric(18,0) default 0,
	등록사원코드        varchar(10) not null,
	등록일자            datetime default getdate(),
	primary key(기준년도, 기준분기, 점포코드, 지점코드, 보험사코드)
	)
	*/