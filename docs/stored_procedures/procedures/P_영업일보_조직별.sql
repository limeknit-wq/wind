 
 --////////////  영업일보 - 당월 (당일자, 누계 ) 조회...////////////////////////////////////////////////////////////////////
-- Author:		kim in-chul
-- Create date: 2013.12.09
-- Description:	영업일보 조회.
-- drop proc sp_sales_영업일보 
/* 
   exec P_영업일보_GA '20191220','20191231','','','','','','전체','','','f'
   exec P_영업일보_조직별 N'20191101',N'20191130',N'',N'',N'',N'',N'',N'전체',N'',N'',N'',N'사업단'
   
   select 계약일자,* from 계약마스터2v where	계약일자 between '20191101' and '20191130'
    
*/  
CREATE proc [dbo].[P_영업일보_조직별]
	@시작일			char(10)='',	-- 기준일 : 조회시작일.
	@종료일			char(10)='',	-- 조회종료일 
	@사업단코드		varchar(20)='',
	@본부코드		varchar(20)='',
	@지점코드		varchar(20)='',
	@센터코드		varchar(20)='',
--	@팀코드			varchar(20)='',
	@사원코드		varchar(20)='',
 	@구분			varchar(20)='', -- 전체,장기,일반,자동차  
	@보험사구분		varchar(20) ='',-- 생보,손보
	@보험사코드		varchar(20) ='',-- 보험사코드     
	@납방			varchar(20) = '',-- 월납여부...
	@레벨			varchar(15) = ''	
AS
BEGIN  

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE 
		@당월시작일 CHAR(10) 
 
	--if(@보험사코드 = '00000') set @보험사코드 = ''

	--SET @납방 =  CASE WHEN @납방 = '' THEN '' ELSE '월납' END 

      
	-- drop table #tmp_daily 
	create table #tmp_daily(
		계약일        char(10) null
		,계약구분      varchar(20) null
		,납입보험료	   float default 0 
		,환산보험료    float default 0 
		,조정환산액    float default 0 
		,사원코드      varchar(20) null 
		,보종코드	   varchar(10) null 
	)   
 
-- #계약 :  자료..../////////////////////////////////////////////////////////////////////////////////////////////////////////

	-- 2.1   --------------------------------------------------------------------------------------------------------------------

	if @구분 = '전체'
	BEGIN
		insert into #tmp_daily 
		select	A.계약일자,case when isnull(A.계약구분,'') = '' then '기타' else A.계약구분 end
				, isnull(A.원보험료,0)
				, 0 AS 환산보험료
				, 0 AS 조정환산액
				--,isnull(A.환산보험료,0)
				--,isnull(A.조정환산액,0)
				,A.수금사원코드
				,a.보종코드
		from	계약마스터2v A (nolock)  
		where	A.계약일자 between @시작일 and @종료일 
		and		isnull(계약상태,'') in ('정상','C01')   
		and		isnull(보험사구분,'') like @보험사구분+'%'
		and		isnull(보험사코드,'') like @보험사코드+'%'
		and		isnull(납입주기,'') like @납방+'%'
	END

	if @구분 = '장기'
	BEGIN
		insert into #tmp_daily 
		select	A.계약일자,A.계약구분
				,A.원보험료
				, 0 AS 환산보험료
				, 0 AS 조정환산액
				--,isnull(A.환산보험료,0)
				--,isnull(A.조정환산액,0)
				,A.수금사원코드
				,a.보종코드
		from	계약마스터2v A (nolock)  
		where	A.계약일자 between @시작일 and @종료일 
		and		isnull(계약상태,'') in ('정상','C01')   
		--and 상품종류 not in ('개인용','업무용','영업용','이륜차','자동차기타','일반')
		and		계약구분 not in ('자동차','일반')
		and		보험사구분 like @보험사구분+'%'
		and		보험사코드 like @보험사코드+'%'
		and		납입주기 like @납방+'%'
	END

	if @구분 = '일반'
	BEGIN
		insert into #tmp_daily 
		select	A.계약일자,A.계약구분
				,A.원보험료
				, 0 AS 환산보험료
				, 0 AS 조정환산액
				--,isnull(A.환산보험료,0)
				--,isnull(A.조정환산액,0)
				,A.수금사원코드
				,a.보종코드
		from	계약마스터2v A (nolock)  
		where	A.계약일자 between @시작일 and @종료일 
		and		isnull(계약상태,'') in ('정상','C01')   
		and		계약구분 = '일반'
		and		보험사구분 like @보험사구분+'%'
		and		보험사코드 like @보험사코드+'%'
		and		납입주기 like @납방+'%'
	END

	--if @구분 = '자동차'
	--BEGIN
	--	insert into #tmp_daily 
	--	select	A.계약일자,A.계약구분,A.원보험료,A.환산보험료,A.조정환산액,A.수금사원코드 ,a.보종코드
	--	from	계약마스터2v A (nolock)  
	--	where	A.계약일자 between @시작일 and @종료일 
	--	and		isnull(계약상태,'') in ('정상')   
	--	--and 상품종류 in ('개인용','업무용','영업용','이륜차','자동차기타')
	--	and		계약구분 = '자동차'
	--	and		보험사구분 like @보험사구분+'%'
	--	and		보험사코드 like @보험사코드+'%' 
	--	and		납입주기 like @납방+'%'      
	--END
	--exec P_영업일보_조직별 N'20191101',N'20191130',N'',N'',N'',N'',N'',N'전체',N'',N'',N'',N'사업단'

-- drop table #조직자료 
create table #조직자료 (
    사업단코드    varchar(20) null,
	본부코드      varchar(20) null,
    지점코드      varchar(20) null,
	센터코드      varchar(20) null,  
 --   팀코드        varchar(20) null,  
    사원코드      varchar(10) null,

	사업단명      varchar(50) default '',
	본부명        varchar(50) default '',    
    지점명        varchar(50) default '',
	센터명        varchar(50) default '',
    팀명          varchar(50) default '',
    사원명        varchar(50) default '',
    명칭          varchar(50) null,  -- 조직 및 사원명... 
    직급명        varchar(25) null,
    소속직급명    varchar(25) null, 

  --  레벨          int   default 0,
  --  하위여부      int   default 0,    -- 하위없으면, 1
    
    전체_건수     int   default 0,
	전체_보험료   numeric(10,0) default 0,
	전체_환산     numeric(10,0) default 0,
	전체_조정환산 numeric(10,0) default 0,

	보장_건수        int default 0,
    보장_보험료      numeric(10,0) default 0, 
	보장_환산        numeric(10,0) default 0,
	보장_조정환산    numeric(10,0) default 0,

	저축_건수        int default 0,
    저축_보험료      numeric(10,0) default 0,
	저축_환산        numeric(10,0) default 0,
	저축_조정환산    numeric(10,0) default 0,

    장기_건수        int default 0,
    장기_보험료      numeric(10,0) default 0,
	장기_환산        numeric(10,0) default 0,
	장기_조정환산    numeric(10,0) default 0,
	 
    일반_건수        int default 0,
    일반_보험료      numeric(10,0) default 0, 
	일반_환산        numeric(10,0) default 0,
	일반_조정환산    numeric(10,0) default 0,     

    자동차_건수      int default 0,
    자동차_보험료    numeric(10,0) default 0, 
    자동차_환산      numeric(10,0) default 0,
	자동차_조정환산    numeric(10,0) default 0,

	기타_건수        int default 0,
    기타_보험료      numeric(10,0) default 0,
	기타_환산        numeric(10,0) default 0,
	기타_조정환산    numeric(10,0) default 0  
) 

update	a
set		a.계약구분 = b.STR_RELATION2
from	#tmp_daily AS a
INNER JOIN
		SY_HRCODE AS b
ON		a.보종코드 = b.CD_CODE
AND		b.CL_CODE = 'IS22'

--select * From SY_HRCODE where CL_CODE = 'IS22'
--select distinct 계약구분,보종코드 from 계약마스터2v
 
-- 사원별 상품별 통계치로 작업...  
insert into #조직자료     
select '','','','',사원코드,'','','','','','','','','',0,0,0,0, 
       -- 보장성
	   sum(case when a.계약구분 in ('보장') then 1 else 0 end)
       ,sum(case when a.계약구분 in ('보장') then 납입보험료 else 0 end)
	   ,sum(case when a.계약구분 in ('보장') then 환산보험료 else 0 end)
	   ,sum(case when a.계약구분 in ('보장') then 조정환산액 else 0 end)
       -- 저축성	  
       ,sum(case when a.계약구분 in ('저축') then 1 else 0 end)
       ,sum(case when a.계약구분 in ('저축') then 납입보험료 else 0 end)
	   ,sum(case when a.계약구분 in ('저축') then 환산보험료 else 0 end)
	   ,sum(case when a.계약구분 in ('저축') then 조정환산액 else 0 end)
	   -- 장기	    
       ,sum(case when a.계약구분 in ('장기') then 1 else 0 end)
       ,sum(case when a.계약구분 in ('장기') then 납입보험료 else 0 end)
	   ,sum(case when a.계약구분 in ('장기') then 환산보험료 else 0 end)
	   ,sum(case when a.계약구분 in ('장기') then 조정환산액 else 0 end)
	   -- 일반	    
       ,sum(case when a.계약구분 in ('일반') then 1 else 0 end)
       ,sum(case when a.계약구분 in ('일반') then 납입보험료 else 0 end)
	   ,sum(case when a.계약구분 in ('일반') then 환산보험료 else 0 end)
	   ,sum(case when a.계약구분 in ('일반') then 조정환산액 else 0 end)
       -- 자동차	  
       ,sum(case when a.계약구분 in ('자동차') then 1 else 0 end)
       ,sum(case when a.계약구분 in ('자동차') then 납입보험료 else 0 end)
	   ,sum(case when a.계약구분 in ('자동차') then 환산보험료 else 0 end)
	   ,sum(case when a.계약구분 in ('자동차') then 조정환산액 else 0 end)

       ,sum(case when 계약구분 = '기타' then 1 else 0 end)
       ,sum(case when 계약구분 = '기타' then 납입보험료 else 0 end)
	   ,sum(case when 계약구분 = '기타' then 환산보험료 else 0 end)
	   ,sum(case when 계약구분 = '기타' then 조정환산액 else 0 end)  	    	    
  from #tmp_daily a   
 group by 사원코드 


 
	 --  사원마스터v 조직으로 update
	update	a 
	set		사업단코드 = b.사업단
			,본부코드 = b.본부
			,지점코드 = b.지점
			,센터코드 = b.센터
			--  팀코드 = b.팀
			,직급명 = b.직급명_new 
	from	#조직자료 as a
	INNER JOIN
			사원마스터V b (nolock)
	ON		a.사원코드 = b.사원코드 
    


 
	--/////////   조직레벨별 집계 ///////////////////////////////////
  
	update a set 사업단명 = b.사업단명	from #조직자료 a , 사원마스터V b (nolock) where  a.사업단코드	= b.사업단
	update a set 본부명	 = b.본부명		from #조직자료 a , 사원마스터V b (nolock) where  a.본부코드		= b.본부
	update a set 지점명	 = b.지점명		from #조직자료 a , 사원마스터V b (nolock) where  a.지점코드		= b.지점     --and '20131206' between b.운영시작일자 and b.운영종료일자
	update a set 센터명	 = b.센터명		from #조직자료 a , 사원마스터V b (nolock) where  a.센터코드		= b.센터 
	--update a set 팀명	 = b.팀명		from #조직자료 a , 사원마스터V b (nolock) where  a.팀코드		= b.팀       --and '20131206' between b.운영시작일자 and b.운영종료일자
   
	update a set 사원명 = b.사원명 from #조직자료 a , 사원마스터V b (nolock) where  a.사원코드 = b.사원코드
   
	update	a 
	set		전체_건수      = (보장_건수+     저축_건수+    장기_건수     +일반_건수     + 자동차_건수   + 기타_건수  ),
			전체_보험료     = (보장_보험료+   저축_보험료+  장기_보험료   +일반_보험료   + 자동차_보험료 + 기타_보험료),
			전체_환산       = (보장_환산+     저축_환산+    장기_환산     +일반_환산     + 자동차_환산   + 기타_환산  ),
			전체_조정환산   = (보장_조정환산+ 저축_조정환산+장기_조정환산 +일반_조정환산 + 자동차_조정환산+기타_조정환산)
	from	#조직자료 a 
	
	if @사원코드 <> ''
	begin
		select * from #조직자료 where 사원코드 = @사원코드 and 사업단코드 <> '' order by 사업단코드,본부코드,지점코드,센터코드,직급명 --,팀코드
		return
	end

	--if @사업단코드	= '00000' set @사업단코드 = ''
	--if @본부코드	= '00000' set @본부코드 = '' 
	--if @지점코드	= '00000' set @지점코드 = ''
	--if @센터코드	= '00000' set @센터코드 = ''
	-- if @팀코드		= '00000' set @팀코드	= ''

	update	a 
	set		사업단코드='', 본부코드='', 지점코드='', 센터코드='', 직급명=''
	from	#조직자료 a
	where	(사업단코드 is null) or (사업단코드 = '')


	if @레벨 = '사업단'
	BEGIN
		select	사업단코드,사업단명, '' AS 본부코드, '' AS 본부명,'' AS 지점코드,'' AS 지점명,'' AS 센터코드,'' AS 센터명,'' AS 팀코드,'' AS 팀명, 
				sum(전체_건수      ) 전체_건수     , sum(전체_보험료    ) 전체_보험료   ,sum(전체_환산      ) 전체_환산,	sum(전체_조정환산      ) 전체_조정환산    , 
				sum(보장_건수      ) 보장_건수     , sum(보장_보험료    ) 보장_보험료   ,sum(보장_환산      ) 보장_환산,
				sum(저축_건수      ) 저축_건수     , sum(저축_보험료    ) 저축_보험료   ,sum(저축_환산      ) 저축_환산,			
				sum(장기_건수      ) 장기_건수     , sum(장기_보험료    ) 장기_보험료   ,sum(장기_환산      ) 장기_환산,
				sum(일반_건수      ) 일반_건수     , sum(일반_보험료    ) 일반_보험료   ,sum(일반_환산      ) 일반_환산,
				sum(자동차_건수    ) 자동차_건수   , sum(자동차_보험료  ) 자동차_보험료 ,sum(자동차_환산    ) 자동차_환산,
				sum(기타_건수      ) 기타_건수     , sum(기타_보험료    ) 기타_보험료   ,sum(기타_환산      ) 기타_환산
		into	#rst_sa
		from	#조직자료
		group by 사업단코드,사업단명
		order by 사업단명


		select	*,'1' AS sup_사업단, '1' AS sup_본부, '1' AS sup_지점, '1' AS sup_센터
		from	#rst_sa 
		where	ISNULL(사업단코드,'')like @사업단코드+'%'
		and		ISNULL(본부코드,'')	like @본부코드+'%'
		and		ISNULL(지점코드,'')	like @지점코드+'%'
		and		ISNULL(센터코드,'')	like @센터코드+'%'
		-- and 팀코드		like @팀코드+'%'	   
		order by 사업단코드
	END

	if @레벨 = '본부'
	BEGIN
		select	사업단코드,사업단명, 본부코드, 본부명,'' AS 지점코드,'' AS 지점명,'' AS 센터코드,'' AS 센터명,'' AS 팀코드,'' AS 팀명, 
				sum(전체_건수      ) 전체_건수     , sum(전체_보험료    ) 전체_보험료   ,sum(전체_환산      ) 전체_환산,	sum(전체_조정환산      ) 전체_조정환산    , 
				sum(보장_건수      ) 보장_건수     , sum(보장_보험료    ) 보장_보험료   ,sum(보장_환산      ) 보장_환산,
				sum(저축_건수      ) 저축_건수     , sum(저축_보험료    ) 저축_보험료   ,sum(저축_환산      ) 저축_환산,			
				sum(장기_건수      ) 장기_건수     , sum(장기_보험료    ) 장기_보험료   ,sum(장기_환산      ) 장기_환산,
				sum(일반_건수      ) 일반_건수     , sum(일반_보험료    ) 일반_보험료   ,sum(일반_환산      ) 일반_환산,
				sum(자동차_건수    ) 자동차_건수   , sum(자동차_보험료  ) 자동차_보험료 ,sum(자동차_환산    ) 자동차_환산,
				sum(기타_건수      ) 기타_건수     , sum(기타_보험료    ) 기타_보험료   ,sum(기타_환산      ) 기타_환산
		into	#rst_bon
		from	#조직자료
		group by 사업단코드,사업단명,본부코드,본부명
		order by 사업단명,본부명


		select	*,'1' AS sup_사업단, '1' AS sup_본부, '1' AS sup_지점, '1' AS sup_센터
		from	#rst_bon
		where	ISNULL(사업단코드,'')like @사업단코드+'%'
		and		ISNULL(본부코드,'')	like @본부코드+'%'
		and		ISNULL(지점코드,'')	like @지점코드+'%'
		and		ISNULL(센터코드,'')	like @센터코드+'%'
		-- and 팀코드		like @팀코드+'%'	   
		order by 사업단코드,본부코드
	END

	if @레벨 = '지점'
	BEGIN
		select	사업단코드,사업단명, 본부코드, 본부명, 지점코드, 지점명,'' AS 센터코드,'' AS 센터명,'' AS 팀코드,'' AS 팀명, 
				sum(전체_건수      ) 전체_건수     , sum(전체_보험료    ) 전체_보험료   ,sum(전체_환산      ) 전체_환산,	sum(전체_조정환산      ) 전체_조정환산    , 
				sum(보장_건수      ) 보장_건수     , sum(보장_보험료    ) 보장_보험료   ,sum(보장_환산      ) 보장_환산,
				sum(저축_건수      ) 저축_건수     , sum(저축_보험료    ) 저축_보험료   ,sum(저축_환산      ) 저축_환산,			
				sum(장기_건수      ) 장기_건수     , sum(장기_보험료    ) 장기_보험료   ,sum(장기_환산      ) 장기_환산,
				sum(일반_건수      ) 일반_건수     , sum(일반_보험료    ) 일반_보험료   ,sum(일반_환산      ) 일반_환산,
				sum(자동차_건수    ) 자동차_건수   , sum(자동차_보험료  ) 자동차_보험료 ,sum(자동차_환산    ) 자동차_환산,
				sum(기타_건수      ) 기타_건수     , sum(기타_보험료    ) 기타_보험료   ,sum(기타_환산      ) 기타_환산
		into	#rst_ji
		from	#조직자료
		group by 사업단코드,사업단명,본부코드,본부명,지점코드,지점명
		order by 사업단명,본부명,지점명


		select	*,'1' AS sup_사업단, '1' AS sup_본부, '1' AS sup_지점, '1' AS sup_센터
		from	#rst_ji
		where	ISNULL(사업단코드,'')like @사업단코드+'%'
		and		ISNULL(본부코드,'')	like @본부코드+'%'
		and		ISNULL(지점코드,'')	like @지점코드+'%'
		and		ISNULL(센터코드,'')	like @센터코드+'%'
		-- and 팀코드		like @팀코드+'%'	   
		order by 사업단코드,본부코드,지점코드
	END

	if @레벨 = '센터'
	BEGIN
		select	사업단코드,사업단명, 본부코드, 본부명, 지점코드, 지점명, 센터코드, 센터명,'' AS 팀코드,'' AS 팀명, 
				sum(전체_건수      ) 전체_건수     , sum(전체_보험료    ) 전체_보험료   ,sum(전체_환산      ) 전체_환산,	sum(전체_조정환산      ) 전체_조정환산    , 
				sum(보장_건수      ) 보장_건수     , sum(보장_보험료    ) 보장_보험료   ,sum(보장_환산      ) 보장_환산,
				sum(저축_건수      ) 저축_건수     , sum(저축_보험료    ) 저축_보험료   ,sum(저축_환산      ) 저축_환산,			
				sum(장기_건수      ) 장기_건수     , sum(장기_보험료    ) 장기_보험료   ,sum(장기_환산      ) 장기_환산,
				sum(일반_건수      ) 일반_건수     , sum(일반_보험료    ) 일반_보험료   ,sum(일반_환산      ) 일반_환산,
				sum(자동차_건수    ) 자동차_건수   , sum(자동차_보험료  ) 자동차_보험료 ,sum(자동차_환산    ) 자동차_환산,
				sum(기타_건수      ) 기타_건수     , sum(기타_보험료    ) 기타_보험료   ,sum(기타_환산      ) 기타_환산
		into	#rst_cen
		from	#조직자료
		group by 사업단코드,사업단명,본부코드,본부명,지점코드,지점명,센터코드,센터명
		order by 사업단명,본부명,지점명,센터명


		select	*,'1' AS sup_사업단, '1' AS sup_본부, '1' AS sup_지점, '1' AS sup_센터
		from	#rst_cen
		where	ISNULL(사업단코드,'')like @사업단코드+'%'
		and		ISNULL(본부코드,'')	like @본부코드+'%'
		and		ISNULL(지점코드,'')	like @지점코드+'%'
		and		ISNULL(센터코드,'')	like @센터코드+'%'
		-- and 팀코드		like @팀코드+'%'	   
		order by 사업단코드,본부코드,지점코드,센터코드
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

End