 
 --////////////  영업일보 - 당월 (당일자, 누계 ) 조회...////////////////////////////////////////////////////////////////////
-- Author:		kim in-chul
-- Create date: 2013.12.09
-- Description:	영업일보 조회.
-- drop proc sp_sales_영업일보 

/* 
   exec P_통계_영업일보_GA '20200101','20200131','0000000000','','전체','','',''  
   select 계약일자,* from 계약마스터_GA_2v where	계약일자 between '20191101' and '20191130'

   exec P_통계_영업일보_GA N'20200101',N'20200131',N'0000000000',N'',N'전체',N'N',N'ISR200',N''

   exec P_통계_영업일보 N'20200101',N'20200131',N'0000000010',N'',N'전체',N'L',N'ISR101',N''

   select * From 계약마스터 where 계약일자 between '20191101' and '20191130' and 증권번호 = '419120101309'
    
	
	exec P_통계_영업일보	N'20191201',N'20191231',N'0000000000',N'',N'전체',N'L',N'ISR100',N''
	exec P_통계_영업일보	N'20200301',N'20200331',N'0000000000',N'',N'전체',N'L',N'ISR100',N''

	select * from 계약마스터_통계V where 계약일자 between '20200301' and '20200331'

	exec P_통계_영업일보 N'20200401',N'20200401',N'0000000000',N'M216485',N'전체',N'',N'',N''

	exec P_통계_영업일보 N'20200401',N'20200401',N'0000002759',N'',N'전체',N'',N'',N''
		exec P_통계_영업일보 N'20190701',N'20200630',N'0000000000',N'',N'전체',N'',N'',N'월납'
    exec P_통계_영업일보_TEST N'20250301',N'20250310',N'0000000000',N'',N'전체',N'',N'',N''
	select 계약구분,보종코드,원보험료,* From 계약마스터_통계V where 증권번호 IN('104334449','3190628270571')
*/  


CREATE proc [dbo].[P_통계_영업일보_TEST]
	@시작일			char(10)='',		--N'20200101'				-- 기준일 : 조회시작일.
	@종료일			char(10)='',		--,N'20200131'				-- 조회종료일 
	@점포코드		varchar(20)='',		--,N'0000000000'				
	@사원코드		varchar(20)='',		--,N''
 	@구분			varchar(20)='',		--,N'전체'				-- 전체,장기,일반,자동차  
	@보험사구분		varchar(20) ='',	--,N'N'				-- 생보,손보
	@보험사코드		varchar(20) ='',	--,N'ISR200'				-- 보험사코드     
	@납방			varchar(20) = ''	--,N''				-- 월납여부... 
	--@레벨			varchar(15) = ''						
AS
BEGIN  

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE 
		@당월시작일 CHAR(10) ,
        @점포레벨   varchar(10)

		select @점포레벨 = 점포레벨  from 점포마스터(nolock) where 점포코드 = @점포코드
    
      
	-- drop table #tmp_daily 
	create table #tmp_daily(
		 계약일        char(10) null
		,계약구분      varchar(20) null
        ,월납화보험료  float default 0 -- 2025.04.07 추가
		,납입보험료    float default 0 
		,환산보험료    float default 0 
		,조정환산액    float default 0 
		,사원코드      varchar(20) null 
		,보종코드	   varchar(10) null 
		,사업단        varchar(10) null 
		,사업단명      varchar(80) null 
		,본부          varchar(10) null
		,본부명        varchar(80) null
		,지점          varchar(10) null
		,지점명        varchar(80) null
		,센터          varchar(10) null
		,센터명        varchar(80) null
		,팀          varchar(10) null
		,팀명        varchar(80) null
		,점포코드      varchar(10) null
	)   
 
 --select top 10000 * From 계약마스터2v order by 계약일자 DESC

-- #계약 :  자료..../////////////////////////////////////////////////////////////////////////////////////////////////////////

	-- 2.1   --------------------------------------------------------------------------------------------------------------------

	if @구분 = '전체'
	BEGIN
		insert into #tmp_daily 
		select	A.계약일자
		        ,case when isnull(A.계약구분,'') = '' then '기타' else A.계약구분 end as 계약구분
                , case when A.납입주기 = '일시납' then 0 else isnull(A.월납화보험료,0) end AS 월납화보험료
				, isnull(A.원보험료,0) AS 납입보험료
				, isnull(A.보험사환산P_1차년도,0) AS 환산보험료
				, isnull(A.조정환산액,0) AS 조정환산액
				,A.수금사원코드
				,A.보종코드
				,OG.사업단, OG.사업단명
				,isnull(OG.본부,''),	isnull(OG.본부명,'')
				,isnull(OG.지점,''),	isnull(OG.지점명,'') 
				,isnull(OG.센터,''),	isnull(OG.센터명,'') 
				,isnull(OG.팀,''),		isnull(OG.팀명,'') 
				,isnull(A.수금_직상점포,'') as 점포코드
		from	계약마스터_통계V A (nolock)  
		        inner join F_ORG_TopDown(@점포코드) OG on A.수금_직상점포 = OG.점포코드 
				--left outer JOIN	SY_HRCODE AS b on	a.보종코드 = b.CD_CODE AND b.CL_CODE = 'IS22'
		where	A.계약일자 between  @시작일 and @종료일 
		and		isnull(계약상태,'') in ('C01')   
		AND		ISNULL(A.보험사구분,'') LIKE @보험사구분+ '%'
		and		isnull(보험사코드,'') like case @보험사코드	when 'ISR100' then 'ISR1%'
															when 'ISR200' then 'ISR2%'
															else  @보험사코드+'%'
											 end
		and		수금사원코드 like isnull(@사원코드,'')+'%' 
		and		isnull(납입주기,'') like @납방+'%'
	END

	if @구분 = '장기'
	BEGIN
		insert into #tmp_daily 
		select	A.계약일자
		        ,case when isnull(A.계약구분,'') = '' then '기타' else A.계약구분 end as 계약구분
                , case when A.납입주기 = '일시납' then 0 else isnull(A.월납화보험료,0) end AS 월납화보험료
				, isnull(A.원보험료,0) AS 납입보험료
				, isnull(A.보험사환산P_1차년도,0) AS 환산보험료
				, isnull(A.조정환산액,0) AS 조정환산액
				,A.수금사원코드
				,A.보종코드
				,OG.사업단, OG.사업단명
				,isnull(OG.본부,''),	isnull(OG.본부명,'')
				,isnull(OG.지점,''),	isnull(OG.지점명,'')
				,isnull(OG.센터,''),	isnull(OG.센터명,'') 
				,isnull(OG.팀,''),		isnull(OG.팀명,'') 
				,isnull(A.수금_직상점포,'') as 점포코드
		from	계약마스터_통계V A (nolock)  
		inner join 
                F_ORG_TopDown(@점포코드) OG 
        on      A.수금_직상점포 = OG.점포코드    
		where	A.계약일자 between @시작일 and @종료일 
		and		isnull(계약상태,'') in ('C01')   
		--and 상품종류 not in ('개인용','업무용','영업용','이륜차','자동차기타','일반')
		and		계약구분 not in ('자동차','일반')
		AND		ISNULL(A.보험사구분,'') LIKE @보험사구분+ '%'
		and		isnull(보험사코드,'') like case @보험사코드	when 'ISR100' then 'ISR1%'
															when 'ISR200' then 'ISR2%'
															else  @보험사코드+'%'
											 end
		and		수금사원코드 like isnull(@사원코드,'')+'%' 
		and		isnull(납입주기,'') like @납방+'%'
	END

	if @구분 = '일반'
	BEGIN
		insert into #tmp_daily 
		select	A.계약일자
		        ,case when isnull(A.계약구분,'') = '' then '기타' else A.계약구분 end as 계약구분
                , case when A.납입주기 = '일시납' then 0 else isnull(A.월납화보험료,0) end AS 월납화보험료
				, isnull(A.원보험료,0) AS 납입보험료
				, isnull(A.보험사환산P_1차년도,0) AS 환산보험료
				, isnull(A.조정환산액,0) AS 조정환산액
				,A.수금사원코드
				,A.보종코드
				,OG.사업단, OG.사업단명
				,isnull(OG.본부,''),	isnull(OG.본부명,'')
				,isnull(OG.지점,''),	isnull(OG.지점명,'')
				,isnull(OG.센터,''),	isnull(OG.센터명,'') 
				,isnull(OG.팀,''),		isnull(OG.팀명,'')
				,isnull(A.수금_직상점포,'') as 점포코드
		from	계약마스터_통계V A (nolock)  
		inner join 
                F_ORG_TopDown(@점포코드) OG 
        on      A.수금_직상점포 = OG.점포코드    
		where	A.계약일자 between @시작일 and @종료일 
		and		isnull(계약상태,'') in ('C01')   
		and		계약구분 = '일반'
		AND		ISNULL(A.보험사구분,'') LIKE @보험사구분+ '%'
		and		isnull(보험사코드,'') like case @보험사코드	when 'ISR100' then 'ISR1%'
															when 'ISR200' then 'ISR2%'
															else  @보험사코드+'%'
											 end
		and		수금사원코드 like isnull(@사원코드,'')+'%' 
		and		isnull(납입주기,'') like @납방+'%'
	END
	 
	 

-- drop table #사원별자료 
create table #사원별자료 (
    사업단코드    varchar(20) null,
	사업단명      varchar(50) default '',
	본부코드      varchar(20) null,
	본부명        varchar(50) default '', 
    지점코드      varchar(20) null,
	지점명        varchar(50) default '',
	센터코드      varchar(20) null,
	센터명        varchar(50) default '', 
	팀코드		  varchar(20) null,
	팀명		  varchar(50) default '', 
	사원코드      varchar(10) null,
	사원명        varchar(50) null,
	순서3         numeric(18,0) default 0,
	순서4         numeric(18,0) default 0,
	점포코드      varchar(10) null,
  --  레벨          int   default 0,
  --  하위여부      int   default 0,    -- 하위없으면, 1
    
    전체_건수           int   default 0,
    전체_월납화보험료   numeric(10,0) default 0, -- 2025.04.07 추가
	전체_보험료         numeric(10,0) default 0,
	전체_환산           numeric(10,0) default 0,
	전체_조정환산       numeric(10,0) default 0,

	보장_건수           int default 0,
    보장_월납화보험료   numeric(10,0) default 0, -- 2025.04.07 추가
    보장_보험료         numeric(10,0) default 0, 
	보장_환산           numeric(10,0) default 0,
	보장_조정환산       numeric(10,0) default 0,
                        
	저축_건수           int default 0,
    저축_월납화보험료   numeric(10,0) default 0, -- 2025.04.07 추가
    저축_보험료         numeric(10,0) default 0,
	저축_환산           numeric(10,0) default 0,
	저축_조정환산       numeric(10,0) default 0,
                        
    장기_건수           int default 0,
    장기_월납화보험료   numeric(10,0) default 0, -- 2025.04.07 추가
    장기_보험료         numeric(10,0) default 0,
	장기_환산           numeric(10,0) default 0,
	장기_조정환산       numeric(10,0) default 0,
	                    
    일반_건수           int default 0,
    일반_월납화보험료   numeric(10,0) default 0, -- 2025.04.07 추가
    일반_보험료         numeric(10,0) default 0, 
	일반_환산           numeric(10,0) default 0,
	일반_조정환산       numeric(10,0) default 0,     
	                    
                        
	기타_건수           int default 0,
    기타_월납화보험료   numeric(10,0) default 0, -- 2025.04.07 추가
    기타_보험료         numeric(10,0) default 0,
	기타_환산           numeric(10,0) default 0,
	기타_조정환산       numeric(10,0) default 0  
)  


-- 사원별 상품별 통계치로 작업...  
insert into #사원별자료     
select 사업단, 사업단명, 본부, 본부명, 지점, 지점명, 센터, 센터명, 팀, 팀명, 사원코드,'' 사원명, 0 순서3,10 순서4, 점포코드, 0,0,0,0,0, 
       -- 보장성
	   sum(case when a.계약구분 in ('보장') then 1 else 0 end),
       sum(case when a.계약구분 in ('보장') then 월납화보험료 else 0 end),
       sum(case when a.계약구분 in ('보장') then 납입보험료 else 0 end),
	   sum(case when a.계약구분 in ('보장') then 환산보험료 else 0 end),
	   sum(case when a.계약구분 in ('보장') then 조정환산액 else 0 end),
       -- 저축성	  
       sum(case when a.계약구분 in ('저축') then 1 else 0 end) ,
       sum(case when a.계약구분 in ('저축') then 월납화보험료 else 0 end),
       sum(case when a.계약구분 in ('저축') then 납입보험료 else 0 end),
	   sum(case when a.계약구분 in ('저축') then 환산보험료 else 0 end),
	   sum(case when a.계약구분 in ('저축') then 조정환산액 else 0 end),
	   -- 장기	    
       sum(case when a.계약구분 in ('장기') then 1 else 0 end) ,
       sum(case when a.계약구분 in ('장기') then 월납화보험료 else 0 end),
       sum(case when a.계약구분 in ('장기') then 납입보험료 else 0 end),
	   sum(case when a.계약구분 in ('장기') then 환산보험료 else 0 end),
	   sum(case when a.계약구분 in ('장기') then 조정환산액 else 0 end),
	   -- 일반	    
       sum(case when a.계약구분 in ('일반') then 1 else 0 end) ,
       sum(case when a.계약구분 in ('일반') then 월납화보험료 else 0 end),
       sum(case when a.계약구분 in ('일반') then 납입보험료 else 0 end),
	   sum(case when a.계약구분 in ('일반') then 환산보험료 else 0 end),
	   sum(case when a.계약구분 in ('일반') then 조정환산액 else 0 end),
        
       sum(case when 계약구분 = '기타' then 1 else 0 end) ,
       sum(case when 계약구분 = '기타' then 월납화보험료 else 0 end),
       sum(case when 계약구분 = '기타' then 납입보험료 else 0 end),
	   sum(case when 계약구분 = '기타' then 환산보험료 else 0 end),
	   sum(case when 계약구분 = '기타' then 조정환산액 else 0 end)  	    
  from #tmp_daily a   
 group by 사업단, 사업단명, 본부, 본부명, 지점, 지점명, 센터, 센터명, 팀, 팀명,사원코드, 점포코드 
   
	update	a 
	set		전체_건수         = (보장_건수+     저축_건수+    장기_건수      +일반_건수     + 기타_건수  ),
            전체_월납화보험료 = (보장_월납화보험료+   저축_월납화보험료+  장기_월납화보험료   +일반_월납화보험료   + 기타_월납화보험료),
			전체_보험료       = (보장_보험료+   저축_보험료+  장기_보험료   +일반_보험료   + 기타_보험료),
			전체_환산         = (보장_환산+     저축_환산+    장기_환산     +일반_환산     + 기타_환산  ),
			전체_조정환산     = (보장_조정환산+ 저축_조정환산+장기_조정환산 +일반_조정환산 +기타_조정환산)
	from	#사원별자료 a 
	  








-- drop table #조직별_합계 
create table #조직별_합계 (
    사업단코드    varchar(20) null,
	사업단명      varchar(50) default '',
	본부코드      varchar(20) null,
	본부명        varchar(50) default '', 
    지점코드      varchar(20) null,
	지점명        varchar(50) default '', 
	센터코드      varchar(20) null,
	센터명        varchar(50) default '', 
	팀코드		  varchar(20) null,
	팀명		  varchar(50) default '', 
	사원코드      varchar(10) null,
	사원명        varchar(50) null,
	순서3         numeric(18,0) default 0,
	순서4         numeric(18,0) default 0,
	점포코드      varchar(10) null,
	 
    전체_건수           bigint   default 0,
    전체_월납화보험료   numeric(18,0) default 0, -- 2025.04.07 추가
	전체_보험료         numeric(18,0) default 0,
	전체_환산           numeric(18,0) default 0,
	전체_조정환산       numeric(18,0) default 0,

	보장_건수           int default 0,
    보장_월납화보험료   numeric(18,0) default 0, -- 2025.04.07 추가
    보장_보험료         numeric(18,0) default 0, 
	보장_환산           numeric(18,0) default 0,
	보장_조정환산       numeric(18,0) default 0,
                        
	저축_건수           int default 0,
    저축_월납화보험료   numeric(18,0) default 0, -- 2025.04.07 추가
    저축_보험료         numeric(18,0) default 0,
	저축_환산           numeric(18,0) default 0,
	저축_조정환산       numeric(18,0) default 0,
                        
    장기_건수           int default 0,
    장기_월납화보험료   numeric(18,0) default 0, -- 2025.04.07 추가
    장기_보험료         numeric(18,0) default 0,
	장기_환산           numeric(18,0) default 0,
	장기_조정환산       numeric(18,0) default 0,
	                    
    일반_건수           int default 0,
    일반_월납화보험료   numeric(18,0) default 0, -- 2025.04.07 추가
    일반_보험료         numeric(18,0) default 0, 
	일반_환산           numeric(18,0) default 0,
	일반_조정환산       numeric(18,0) default 0, 
                        
	기타_건수           int default 0,
    기타_월납화보험료   numeric(18,0) default 0, -- 2025.04.07 추가
    기타_보험료         numeric(18,0) default 0,
	기타_환산           numeric(18,0) default 0,
	기타_조정환산       numeric(18,0) default 0  
)  

 
	-- 1. 사업단 레벨 집계
   if (@점포레벨 <= 1)
	    insert into #조직별_합계
		select	사업단코드,사업단명
				, '' AS 본부코드, '' AS 본부명
				, '' AS 지점코드, '' AS 지점명
				, '' AS 센터코드, '' AS 센터명
				, '' AS 팀코드, '' AS 팀명
				, 사업단코드 as 사원코드, '' 사원명
				, 0, 1 AS 순서4, 사업단코드 as 점포코드
                -- 전체
                , sum(전체_건수) 전체_건수
                , sum(전체_월납화보험료) 전체_월납화보험료
                , sum(전체_보험료) 전체_보험료
                , sum(전체_환산) 전체_환산
                , sum(전체_조정환산) 전체_조정환산
                -- 보장
                , sum(보장_건수) 보장_건수
                , sum(보장_월납화보험료) 보장_월납화보험료
                , sum(보장_보험료) 보장_보험료
                , sum(보장_환산) 보장_환산
                , sum(보장_조정환산) 보장_조정환산
                -- 저축
                , sum(저축_건수) 저축_건수
                , sum(저축_월납화보험료) 저축_월납화보험료
                , sum(저축_보험료) 저축_보험료
                , sum(저축_환산) 저축_환산
                , sum(저축_조정환산) 저축_조정환산
                -- 장기
                , sum(장기_건수) 장기_건수
                , sum(장기_월납화보험료) 장기_월납화보험료
                , sum(장기_보험료) 장기_보험료
                , sum(장기_환산) 장기_환산
                , sum(장기_조정환산) 장기_조정환산
                -- 일반
                , sum(일반_건수) 일반_건수
                , sum(일반_월납화보험료) 일반_월납화보험료
                , sum(일반_보험료) 일반_보험료
                , sum(일반_환산) 일반_환산
                , sum(일반_조정환산) 일반_조정환산
                -- 기타
                , sum(기타_건수) 기타_건수
                , sum(기타_월납화보험료) 기타_월납화보험료
                , sum(기타_보험료) 기타_보험료
                , sum(기타_환산) 기타_환산
                , sum(기타_조정환산) 기타_조정환산 
		from	#사원별자료 
		group by 사업단코드,사업단명
		order by 사업단명
		 

	-- 2. 본부 레벨 집계
	if (@점포레벨 <= 2)
	    insert into #조직별_합계
		select	사업단코드,사업단명
				, 본부코드, 본부명
				, '' AS 지점코드, '' AS 지점명
				, '' AS 센터코드, '' AS 센터명
				, '' AS 팀코드, '' AS 팀명
				, 본부코드 as 사원코드,'' 사원명
				, 0 , 2 AS 순서4, 본부코드 as 점포코드
                -- 전체
                , sum(전체_건수) 전체_건수
                , sum(전체_월납화보험료) 전체_월납화보험료
                , sum(전체_보험료) 전체_보험료
                , sum(전체_환산) 전체_환산
                , sum(전체_조정환산) 전체_조정환산
                -- 보장
                , sum(보장_건수) 보장_건수
                , sum(보장_월납화보험료) 보장_월납화보험료
                , sum(보장_보험료) 보장_보험료
                , sum(보장_환산) 보장_환산
                , sum(보장_조정환산) 보장_조정환산
                -- 저축
                , sum(저축_건수) 저축_건수
                , sum(저축_월납화보험료) 저축_월납화보험료
                , sum(저축_보험료) 저축_보험료
                , sum(저축_환산) 저축_환산
                , sum(저축_조정환산) 저축_조정환산
                -- 장기
                , sum(장기_건수) 장기_건수
                , sum(장기_월납화보험료) 장기_월납화보험료
                , sum(장기_보험료) 장기_보험료
                , sum(장기_환산) 장기_환산
                , sum(장기_조정환산) 장기_조정환산
                -- 일반
                , sum(일반_건수) 일반_건수
                , sum(일반_월납화보험료) 일반_월납화보험료
                , sum(일반_보험료) 일반_보험료
                , sum(일반_환산) 일반_환산
                , sum(일반_조정환산) 일반_조정환산
                -- 기타
                , sum(기타_건수) 기타_건수
                , sum(기타_월납화보험료) 기타_월납화보험료
                , sum(기타_보험료) 기타_보험료
                , sum(기타_환산) 기타_환산
                , sum(기타_조정환산) 기타_조정환산 
		from	#사원별자료
		where   본부코드 <> ''
		group by 사업단코드,사업단명,본부코드,본부명
	  

	-- 3. 지점 레벨 집계
	if (@점포레벨 <= 4)
	    insert into #조직별_합계
		select	사업단코드,사업단명
				, 본부코드, 본부명
				, 지점코드, 지점명
				, '' AS 센터코드, '' AS 센터명
				, '' AS 팀코드, '' AS 팀명
				,  지점코드  AS 사원코드,'' 사원명
				, 0 , 3 AS 순서4 , 지점코드 as 점포코드
                -- 전체
                , sum(전체_건수) 전체_건수
                , sum(전체_월납화보험료) 전체_월납화보험료
                , sum(전체_보험료) 전체_보험료
                , sum(전체_환산) 전체_환산
                , sum(전체_조정환산) 전체_조정환산
                -- 보장
                , sum(보장_건수) 보장_건수
                , sum(보장_월납화보험료) 보장_월납화보험료
                , sum(보장_보험료) 보장_보험료
                , sum(보장_환산) 보장_환산
                , sum(보장_조정환산) 보장_조정환산
                -- 저축
                , sum(저축_건수) 저축_건수
                , sum(저축_월납화보험료) 저축_월납화보험료
                , sum(저축_보험료) 저축_보험료
                , sum(저축_환산) 저축_환산
                , sum(저축_조정환산) 저축_조정환산
                -- 장기
                , sum(장기_건수) 장기_건수
                , sum(장기_월납화보험료) 장기_월납화보험료
                , sum(장기_보험료) 장기_보험료
                , sum(장기_환산) 장기_환산
                , sum(장기_조정환산) 장기_조정환산
                -- 일반
                , sum(일반_건수) 일반_건수
                , sum(일반_월납화보험료) 일반_월납화보험료
                , sum(일반_보험료) 일반_보험료
                , sum(일반_환산) 일반_환산
                , sum(일반_조정환산) 일반_조정환산
                -- 기타
                , sum(기타_건수) 기타_건수
                , sum(기타_월납화보험료) 기타_월납화보험료
                , sum(기타_보험료) 기타_보험료
                , sum(기타_환산) 기타_환산
                , sum(기타_조정환산) 기타_조정환산 
		from	#사원별자료
		where   지점코드 <> ''
		group by 사업단코드,사업단명,본부코드,본부명,지점코드,지점명


	-- 4. 센터 레벨 집계
	if (@점포레벨 <= 5)
	    insert into #조직별_합계
		select	사업단코드,사업단명
				, 본부코드, 본부명
				, 지점코드, 지점명
				, 센터코드, 센터명
				, '' AS 팀코드, '' AS 팀명
				,  센터코드  AS 사원코드,'' 사원명
				, 0 , 4 AS 순서4 , 센터코드 as 점포코드
                -- 전체
                , sum(전체_건수) 전체_건수
                , sum(전체_월납화보험료) 전체_월납화보험료
                , sum(전체_보험료) 전체_보험료
                , sum(전체_환산) 전체_환산
                , sum(전체_조정환산) 전체_조정환산
                -- 보장
                , sum(보장_건수) 보장_건수
                , sum(보장_월납화보험료) 보장_월납화보험료
                , sum(보장_보험료) 보장_보험료
                , sum(보장_환산) 보장_환산
                , sum(보장_조정환산) 보장_조정환산
                -- 저축
                , sum(저축_건수) 저축_건수
                , sum(저축_월납화보험료) 저축_월납화보험료
                , sum(저축_보험료) 저축_보험료
                , sum(저축_환산) 저축_환산
                , sum(저축_조정환산) 저축_조정환산
                -- 장기
                , sum(장기_건수) 장기_건수
                , sum(장기_월납화보험료) 장기_월납화보험료
                , sum(장기_보험료) 장기_보험료
                , sum(장기_환산) 장기_환산
                , sum(장기_조정환산) 장기_조정환산
                -- 일반
                , sum(일반_건수) 일반_건수
                , sum(일반_월납화보험료) 일반_월납화보험료
                , sum(일반_보험료) 일반_보험료
                , sum(일반_환산) 일반_환산
                , sum(일반_조정환산) 일반_조정환산
                -- 기타
                , sum(기타_건수) 기타_건수
                , sum(기타_월납화보험료) 기타_월납화보험료
                , sum(기타_보험료) 기타_보험료
                , sum(기타_환산) 기타_환산
                , sum(기타_조정환산) 기타_조정환산 
		from	#사원별자료
		where   센터코드 <> ''
		group by 사업단코드,사업단명,본부코드,본부명,지점코드,지점명, 센터코드, 센터명


	-- 5. 팀 레벨 집계
	if (@점포레벨 <= 6)
	    insert into #조직별_합계
		select	사업단코드,사업단명
				, 본부코드, 본부명
				, 지점코드, 지점명
				, 센터코드, 센터명
				, 팀코드, 팀명
				, 팀코드  AS 사원코드,'' 사원명
				, 0 , 5 AS 순서4 , 팀코드 as 점포코드
                -- 전체
                , sum(전체_건수) 전체_건수
                , sum(전체_월납화보험료) 전체_월납화보험료
                , sum(전체_보험료) 전체_보험료
                , sum(전체_환산) 전체_환산
                , sum(전체_조정환산) 전체_조정환산
                -- 보장
                , sum(보장_건수) 보장_건수
                , sum(보장_월납화보험료) 보장_월납화보험료
                , sum(보장_보험료) 보장_보험료
                , sum(보장_환산) 보장_환산
                , sum(보장_조정환산) 보장_조정환산
                -- 저축
                , sum(저축_건수) 저축_건수
                , sum(저축_월납화보험료) 저축_월납화보험료
                , sum(저축_보험료) 저축_보험료
                , sum(저축_환산) 저축_환산
                , sum(저축_조정환산) 저축_조정환산
                -- 장기
                , sum(장기_건수) 장기_건수
                , sum(장기_월납화보험료) 장기_월납화보험료
                , sum(장기_보험료) 장기_보험료
                , sum(장기_환산) 장기_환산
                , sum(장기_조정환산) 장기_조정환산
                -- 일반
                , sum(일반_건수) 일반_건수
                , sum(일반_월납화보험료) 일반_월납화보험료
                , sum(일반_보험료) 일반_보험료
                , sum(일반_환산) 일반_환산
                , sum(일반_조정환산) 일반_조정환산
                -- 기타
                , sum(기타_건수) 기타_건수
                , sum(기타_월납화보험료) 기타_월납화보험료
                , sum(기타_보험료) 기타_보험료
                , sum(기타_환산) 기타_환산
                , sum(기타_조정환산) 기타_조정환산 
		from	#사원별자료
		where   팀코드 <> ''
		group by 사업단코드,사업단명,본부코드,본부명,지점코드,지점명, 센터코드, 센터명, 팀코드, 팀명


	-- 회사전체
	if (@점포코드 ='0000000000') begin
	  insert into #조직별_합계
	    select	'0000000000' 사업단코드, ' <회사전체>' 사업단명, '' AS 본부코드, '' AS 본부명,'' AS 지점코드,'' AS 지점명,'' AS 센터코드,'' AS 센터명,'' AS 팀코드,'' AS 팀명, '' 사원코드, '' 사원명, 0 , 0 순서4, '0000000000' 점포코드
                -- 전체
                , sum(전체_건수) 전체_건수
                , sum(전체_월납화보험료) 전체_월납화보험료
                , sum(전체_보험료) 전체_보험료
                , sum(전체_환산) 전체_환산
                , sum(전체_조정환산) 전체_조정환산
                -- 보장
                , sum(보장_건수) 보장_건수
                , sum(보장_월납화보험료) 보장_월납화보험료
                , sum(보장_보험료) 보장_보험료
                , sum(보장_환산) 보장_환산
                , sum(보장_조정환산) 보장_조정환산
                -- 저축
                , sum(저축_건수) 저축_건수
                , sum(저축_월납화보험료) 저축_월납화보험료
                , sum(저축_보험료) 저축_보험료
                , sum(저축_환산) 저축_환산
                , sum(저축_조정환산) 저축_조정환산
                -- 장기
                , sum(장기_건수) 장기_건수
                , sum(장기_월납화보험료) 장기_월납화보험료
                , sum(장기_보험료) 장기_보험료
                , sum(장기_환산) 장기_환산
                , sum(장기_조정환산) 장기_조정환산
                -- 일반
                , sum(일반_건수) 일반_건수
                , sum(일반_월납화보험료) 일반_월납화보험료
                , sum(일반_보험료) 일반_보험료
                , sum(일반_환산) 일반_환산
                , sum(일반_조정환산) 일반_조정환산
                -- 기타
                , sum(기타_건수) 기타_건수
                , sum(기타_월납화보험료) 기타_월납화보험료
                , sum(기타_보험료) 기타_보험료
                , sum(기타_환산) 기타_환산
                , sum(기타_조정환산) 기타_조정환산 
		from	#사원별자료
    end



	update a set 센터명 = 팀명 , 팀명 = ''--, 점포레벨 = 5
	from #조직별_합계 a
	where 팀코드 <> '' and 센터코드 = ''
	
	update a set 센터명 = 팀명 , 팀명 = ''--,점포레벨 = 5
	from #조직별_합계 a
	where 팀코드 <> '' and 센터코드 = ''

	-- 순서셋팅 
	update a set 순서3 = b.순서3 , 사원코드 = ''
	   from #조직별_합계 a 
	  inner join 점포마스터 b on a.점포코드 = b.점포코드 
 
    -- 순서셋팅 
	update a set 순서3 = b.순서3
	   from #사원별자료 a 
	  inner join 점포마스터 b on a.점포코드 = b.점포코드 
   
   -- 사원명 셋팅 
	update a set 사원명 = (b.사원명+'['+b.사원코드+']')
	   from #사원별자료 a 
	  inner join 사원마스터 b on a.사원코드 = b.사원코드 

    -- 최종결과조회
	   SELECT	* ,'1' AS sup_사업단, '1' AS sup_본부, '1' AS sup_지점, '1' AS sup_센터, '1' AS sup_팀
			FROM	(
			            SELECT	*
						FROM	#조직별_합계
						UNION ALL
						SELECT	*
						FROM	#사원별자료   
					) AS AA 
			ORDER BY 순서3, 순서4 


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

End