
/*************************************************************************************************************
* exec P_통계_영업일보_총괄  '20221001','20221016', '0000000000', '','','', 'M613334','','','사업단'
* exec P_통계_영업일보_총괄  '20200301','20200320', '0000000000', '','','', 'M230153','','','사업단'
* select distinct 점포레벨 from 점포마스터 order by 점포레벨
* select * from 점포마스터 order by 점포레벨
*
* 0 회사
* 1 사업단
* 2 본부
* 4 지점
* 5 센터(팀)
* 6 팀
*************************************************************************************************************/


CREATE procedure [dbo].[P_통계_영업일보_총괄_백업_20240912]
     @시작일자		VARCHAR(8) = ''			
	,@종료일자		VARCHAR(10) = '' 
	,@점포코드	    VARCHAR(10) = '' 

	,@보험사구분	VARCHAR(20) = ''
	,@보험사코드	VARCHAR(20) = '' 
	,@상품구분		VARCHAR(20) = ''
	,@사원코드      VARCHAR(15) = ''

	,@계약상태		VARCHAR(50) = ''
	,@재직구분		VARCHAR(50) = ''
	,@본사구분		VARCHAR(50) = ''		--  사업단 / 본사   
	,@납입방법		varchar(10) = '' -- 월납
AS

	SET NOCOUNT ON;  
	 
--	if @팀코드		= '0000000000' set @팀코드 = ''
	set @보험사코드 = isnull(@보험사코드,'');
	set @재직구분 = isnull(@재직구분,'');
	set @계약상태 = isnull(@계약상태,'');
	set @사원코드 = isnull(@사원코드,'');
	set @상품구분 = isnull(@상품구분,'');
	set @보험사구분 = isnull(@보험사구분,'');
	 
	declare
		@당월시작일	char(10) 
		,@권한명	varchar(20) 
		,@말일		varchar(8)
 
	-- 당월영업일기준 => 전월 영업일자 구하기.. ------------------------------- 
	
	declare 
		@전월영업종료일		varchar(8)
	    ,@전월영업시작일	varchar(8)
	    ,@현월영업일수		int
		,@당월				char(6)
		,@전월				char(6)
		,@전월비여부		char(1)='Y'
       , @점포레벨   varchar(10)

	select @점포레벨 = 점포레벨  from 점포마스터(nolock) where 점포코드 = @점포코드
	set @당월 = left(@시작일자,6)
	  
	
	if (@사원코드 <> '' )
	select	@점포코드	= 직상점포코드 
	from	사원마스터V
	where	사원코드 = @사원코드
  
--//////////////////////////////////////////////////////////  데이터 작업 START ////////////////////////////////////////////////////////////////////////////////////////
     
	-- drop table #tmp_실적
	create table #tmp_실적(
		구분         nvarchar(10) null,
		사업단코드	 nvarchar(15) null,
		본부코드	 nvarchar(15) null,
		지점코드     nvarchar(15) null,
		센터코드     nvarchar(15) null,
		팀코드       nvarchar(15) null,
		점포코드     varchar(10) null,
		사원코드     nvarchar(20) null, 
		재직구분     nvarchar(20) null,
		계약일자     nvarchar(10) null,
		보험사구분   nvarchar(20) null, 
		보종상세     nvarchar(50) null,
		
		초회보험료   numeric(18,0) default 0, 
		월납보험료   numeric(18,0) default 0,  

		납입주기     varchar(10) null,
		원보험료     varchar(10) null,

		월납화보험료 numeric(18,0) default 0,
		계약구분	 varchar(10) 
	)   

	 

 -- select * from 계약마스터_GA_2V where 계약일자 >='20190101'
	
	set @납입방법 = case when @납입방법 = '월납' then '월납' else '' end;

	-- 당월실적 ===========================================
	if @본사구분 = '사업단'   -- 사업단 입력.
	begin
		insert into #tmp_실적
		select	'당월'
				,사업단코드,본부코드,지점코드,센터코드, 팀코드  --case when 센터코드='' and 팀코드 <> '' then 팀코드 else 센터코드 end 센터코드 
				, A.수금_직상점포 AS 점포코드 
				,수금사원코드
				,재직구분,계약일자,보험사구분,보종상세,납입보험료
				,계약구분
	    from	계약마스터_GA_2V AS A (nolock) 
		     inner join F_ORG_TopDown(@점포코드) B on A.수금_직상점포 = B.점포코드 
		where	계약일자 between  @시작일자 and @종료일자
		and		isnull(보험사구분,'') like case @보험사구분	  when 'L' then '생보'
															  when 'N' then '손보'
															  when ''	 then  @보험사구분+'%'
											 end
		and		isnull(보험사코드,'') like case @보험사코드	when 'ISR100' then 'ISR1%'
															when 'ISR200' then 'ISR2%'
															else  @보험사코드+'%'
											 end
		and		수금사원코드 like isnull(@사원코드,'')+'%' 
		and		계약상태 like isnull(@계약상태,'')+'%' 
		and		납입방법 like @납입방법+'%'
	end else 
	begin
		insert into #tmp_실적
		select	'당월'
				,수금_사업단 AS 사업단코드
				,수금_본부 AS 본부코드
				,수금_지점 AS 지점코드
				,수금_센터 AS 센터코드  --,case when isnull(수금_센터,'')='' and isnull(수금_팀,'') <> '' then 수금_팀 else 수금_센터 end 센터코드
				,수금_팀 AS 팀코드
				,수금_직상점포 AS 점포코드
				,수금사원코드
				,재직구분
				,계약일자
				,보험사구분
				,상품종류 AS 보종상세
				,원보험료 AS 납입보험료
				,(case when 납입주기 ='월납' then 원보험료 else 0 end) 월납보험료 
				,계약구분
		from	계약마스터_통계V AS A (nolock)  
		 inner join F_ORG_TopDown(@점포코드) B on A.수금_직상점포 = B.점포코드  
		where	계약일자 between  @시작일자 and @종료일자
		and		isnull(보험사코드,'') like case @보험사코드	when 'ISR100' then 'ISR1%'
															when 'ISR200' then 'ISR2%'
															else  @보험사코드+'%'
											 end
		and		보험사구분 like isnull(@보험사구분,'')+'%'   
		and		수금사원코드 like isnull(@사원코드,'')+'%' 
		and		계약상태 like isnull(@계약상태,'')+'%' 
		and		납입주기 like @납입방법+'%'
		
	end
	  
	-- if @전월비여부 = 'N' select @당월='%'      

	-- 상품종류별..
 
	if @상품구분 = '장기' 
		delete from #tmp_실적 where 계약구분 in ('자동차','일반')
	if @상품구분 = '자동차'
		delete from #tmp_실적 where 계약구분 not in ('자동차')
	if @상품구분 = '일반'
		delete from #tmp_실적 where 계약구분 not in ('일반')    
	  

	if @재직구분 = '100' -- HU202 : 재직  
		delete from #tmp_실적 where 재직구분 not in ('001','100') --('재직','위촉')
	   
	if @재직구분 = '101' -- HU202 : 퇴직  
		delete from #tmp_실적 where 재직구분 not in ('002','101') -- ('퇴직','해촉')

	if @재직구분 = '102' -- HU202 : 후보자  
		delete from #tmp_실적 where 재직구분 not in ('003','102') -- ('후보자','후보자')
		 

  -- 사원별 집계 ///////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////// 

  -- select * from 계약마스터_GA where 증권번호 ='20201185390'

	select  사원코드 ,
	                    sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') then 1 else 0 end ) as         생보_건수,
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') then 초회보험료 else 0 end) as 생보_초회보험료,
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') then 월납보험료 else 0 end) as 생보_월납보험료,
						sum(case when 구분 = '전월' and 보험사구분 in ('L','생보') then 1 else 0 end) as          생보_전월건수,
						sum(case when 구분 = '전월' and 보험사구분 in ('L','생보') then 초회보험료 else 0 end) as 생보_전월초회보험료,
																   
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') and 보종상세 = '연금' then 1 else 0 end) as          생보_연금,
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') and 보종상세 = '연금' then 초회보험료 else 0 end) as 생보_연금보험료,
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') and 보종상세 = '저축' then 1 else 0 end) as          생보_저축,
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') and 보종상세 = '저축' then 초회보험료 else 0 end) as 생보_저축보험료,
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') and 보종상세 = '보장' then 1 else 0 end) as          생보_보장,
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') and 보종상세 = '보장' then 초회보험료 else 0 end) as 생보_보장보험료,
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') and 보종상세 = '종신' then 1 else 0 end) as          생보_종신,
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') and 보종상세 = '종신' then 초회보험료 else 0 end) as 생보_종신보험료,
                        -- 2024.03.29 이단희 담당자 요청 : 변액연금, VA 포함되도록 요청
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') and 보종상세 in ('변액','VUL', 'VA', '변액연금') then 1 else 0 end) as          생보_변액,
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') and 보종상세 in ('변액','VUL', 'VA', '변액연금') then 초회보험료 else 0 end) as 생보_변액보험료,
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') and 보종상세 = '기타' then 1 else 0 end) as          생보_기타,
						sum(case when 구분 = '당월' and 보험사구분 in ('L','생보') and 보종상세 = '기타' then 초회보험료 else 0 end) as 생보_기타보험료,
																    
						sum(case when 구분 = '당월' and 보험사구분 in ('N','손보') and 보종상세 not in ('자동차','일반')  then 1 else 0 end ) as         손보_건수,
						sum(case when 구분 = '당월' and 보험사구분 in ('N','손보') and 보종상세 not in ('자동차','일반')  then 초회보험료 else 0 end) as 손보_초회보험료,
						sum(case when 구분 = '당월' and 보험사구분 in ('N','손보') and 보종상세 not in ('자동차','일반')  then 월납보험료 else 0 end) as 손보_월납보험료,
						sum(case when 구분 = '전월' and 보험사구분 in ('N','손보') and 보종상세 not in ('자동차','일반')  then 1 else 0 end) as          손보_전월건수,
						sum(case when 구분 = '전월' and 보험사구분 in ('N','손보') and 보종상세 not in ('자동차','일반')  then 초회보험료 else 0 end) as 손보_전월초회보험료,
																    
						sum(case when 구분 = '당월' and 보험사구분 in ('N','손보') and 보종상세 in ('연금','연금성') then 1 else 0 end) as          손보_연금,
						sum(case when 구분 = '당월' and 보험사구분 in ('N','손보') and 보종상세 in ('연금','연금성') then 초회보험료 else 0 end) as 손보_연금보험료,
						sum(case when 구분 = '당월' and 보험사구분 in ('N','손보') and 보종상세 in ('저축','저축성') then 1 else 0 end) as          손보_저축,
						sum(case when 구분 = '당월' and 보험사구분 in ('N','손보') and 보종상세 in ('저축','저축성') then 초회보험료 else 0 end) as 손보_저축보험료,
						sum(case when 구분 = '당월' and 보험사구분 in ('N','손보') and 보종상세 = '보장' then 1 else 0 end) as          손보_보장,
						sum(case when 구분 = '당월' and 보험사구분 in ('N','손보') and 보종상세 = '보장' then 초회보험료 else 0 end) as 손보_보장보험료,
						sum(case when 구분 = '당월' and 보험사구분 in ('N','손보') and 보종상세 in ('재물','재물성') then 1 else 0 end) as          손보_재물,
						sum(case when 구분 = '당월' and 보험사구분 in ('N','손보') and 보종상세 in ('재물','재물성') then 초회보험료 else 0 end) as 손보_재물보험료, 
						sum(case when 구분 = '당월' and 보험사구분 in ('N','손보') and 보종상세 = '기타' then 1 else 0 end) as          손보_기타,
						sum(case when 구분 = '당월' and 보험사구분 in ('N','손보') and 보종상세 = '기타' then 초회보험료 else 0 end) as 손보_기타보험료,

						sum(case when 구분 = '당월' and 보종상세 ='자동차' then 1 else 0 end ) as         자동차_건수,
						sum(case when 구분 = '당월' and 보종상세 ='자동차' then 초회보험료 else 0 end) as 자동차_원수보험료, 
						sum(case when 구분 = '전월' and 보종상세 ='자동차' then 1 else 0 end) as          자동차_전월건수,
						sum(case when 구분 = '전월' and 보종상세 ='자동차' then 초회보험료 else 0 end) as 자동차_전월원수보험료,

						sum(case when 구분 = '당월' and 보종상세 ='일반' then 1 else 0 end ) as         일반_건수,
						sum(case when 구분 = '당월' and 보종상세 ='일반' then 초회보험료 else 0 end) as 일반_원수보험료, 
						sum(case when 구분 = '전월' and 보종상세 ='일반' then 1 else 0 end) as          일반_전월건수,
						sum(case when 구분 = '전월' and 보종상세 ='일반' then 초회보험료 else 0 end) as 일반_전월원수보험료
	into	#tmp_사원합계   -- drop table #tmp_사원합계
	from	#tmp_실적
	group by 사원코드 
	 
		 
 
   --	drop table #tmp_사원별합계
   create table #tmp_사원별합계(
    사업단코드                    varchar(10)  null,
	본부코드                      varchar(10)  null,
	지점코드                      varchar(10)  null,
	센터코드                      varchar(10)  null,
    팀코드                        varchar(10)  null,
	사업단명                      varchar(80)  null,
	본부명                        varchar(80)  null,
	지점명                        varchar(80)  null,
	센터명                        varchar(80)  null,
    팀명                          varchar(80)  null,
	사원코드                      varchar(10) null,
	사원명                        varchar(80) null,
	재직구분                      varchar(10) null,
	당월재적                      numeric(18,0) default 0,
	가동율                        numeric(5,1),
	순서                          numeric(18,0) default 0,
	순서4						  numeric(18,0) default 0,
	점포레벨                      int default 9,
	점포코드                      varchar(10) null,

	당월가동			    	  numeric(13,0) default 0,
	전월가동			    	  numeric(13,0) default 0,	
	생보_건수			    	  numeric(13,0) default 0,
	생보_초회보험료		    	  numeric(13,0) default 0,
	생보_월납보험료	     	      numeric(13,0) default 0,
	생보_전월건수     	  		  numeric(13,0) default 0,
	생보_전월초회보험료 	   	  numeric(13,0) default 0,
	생보_연금    		    	  numeric(13,0) default 0,
	생보_연금보험료 		 	  numeric(13,0) default 0,
	생보_저축 				 	  numeric(13,0) default 0,
	생보_저축보험료 		 	  numeric(13,0) default 0,
	생보_보장 			    	  numeric(13,0) default 0,
	생보_보장보험료 		 	  numeric(13,0) default 0,
	생보_종신 				 	  numeric(13,0) default 0,
	생보_종신보험료 		 	  numeric(13,0) default 0,
	생보_변액 			    	  numeric(13,0) default 0,
	생보_변액보험료 		 	  numeric(13,0) default 0,
	생보_기타 				 	  numeric(13,0) default 0,
	생보_기타보험료 	 	 	  numeric(13,0) default 0,
	손보_건수 			    	  numeric(13,0) default 0,
	손보_초회보험료 		 	  numeric(13,0) default 0,
	손보_월납보험료 	     	  numeric(13,0) default 0,
	손보_전월건수      	  		  numeric(13,0) default 0,
	손보_전월초회보험료 	   	  numeric(13,0) default 0,
	손보_연금 			    	  numeric(13,0) default 0,
	손보_연금보험료 		 	  numeric(13,0) default 0,
	손보_저축 				 	  numeric(13,0) default 0,
	손보_저축보험료 		 	  numeric(13,0) default 0,
	손보_보장 			    	  numeric(13,0) default 0,
	손보_보장보험료 		 	  numeric(13,0) default 0,
	손보_재물 				 	  numeric(13,0) default 0,
	손보_재물보험료  		 	  numeric(13,0) default 0,
	손보_기타 			    	  numeric(13,0) default 0,
	손보_기타보험료 		 	  numeric(13,0) default 0,
	자동차_건수 		    	  numeric(13,0) default 0,
	자동차_원수보험료 	    	  numeric(13,0) default 0,
	자동차_전월건수 	      	  numeric(13,0) default 0,
	자동차_전월원수보험료   	  numeric(13,0) default 0,
	일반_건수 			    	  numeric(13,0) default 0,
	일반_원수보험료 		 	  numeric(13,0) default 0,
	일반_전월건수 		       	  numeric(13,0) default 0,
	일반_전월원수보험료	   		  numeric(13,0) default 0
   )
	insert into #tmp_사원별합계 
	select	b.사업단, b.본부, b.지점,b.센터, b.팀, b.사업단명, b.본부명, b.지점명, isnull(b.센터명,''), isnull(b.팀명,'')
	        ,b.사원코드,    (b.사원명+'['+b.사원코드+']') as 사원명 ,b.재직구분,0 당월재적, 0 가동율, 9 순서, 10 순서4, 99 점포레벨, b.직상점포코드,
			case when 생보_건수 + 손보_건수 > 0         then 1 else 0 end 당월가동,
			case when 생보_전월건수 + 손보_전월건수 > 0 then 1 else 0 end 전월가동,
			a.생보_건수  
			,a.생보_초회보험료		    
			,a.생보_월납보험료	     	
			,a.생보_전월건수     	  	
			,a.생보_전월초회보험료 	
			,a.생보_연금    		    
			,a.생보_연금보험료 		
			,a.생보_저축 				
			,a.생보_저축보험료 		
			,a.생보_보장 			    
			,a.생보_보장보험료 		
			,a.생보_종신 				
			,a.생보_종신보험료 		
			,a.생보_변액 			    
			,a.생보_변액보험료 		
			,a.생보_기타 				
			,a.생보_기타보험료 	 	
			,a.손보_건수 			    
			,a.손보_초회보험료 		
			,a.손보_월납보험료 	    
			,a.손보_전월건수      	  	
			,a.손보_전월초회보험료 	
			,a.손보_연금 			    
			,a.손보_연금보험료 		
			,a.손보_저축 				
			,a.손보_저축보험료 		
			,a.손보_보장 			    
			,a.손보_보장보험료 		
			,a.손보_재물 				
			,a.손보_재물보험료  		
			,a.손보_기타 			    
			,a.손보_기타보험료 		
			,a.자동차_건수 		    
			,a.자동차_원수보험료 	    
			,a.자동차_전월건수 	    
			,a.자동차_전월원수보험료   
			,a.일반_건수 			    
			,a.일반_원수보험료 		
			,a.일반_전월건수 		    
			,a.일반_전월원수보험료	   	
	from	#tmp_사원합계 AS a
	INNER JOIN	사원마스터v AS b(nolock) ON	a.사원코드 = b.사원코드 
	 

 --//////////////////////////////////////////////////////////  데이터 작업 end ////////////////////////////////////////////////////////////////////////////////////////


--//////////////////////////////////////////////////////////  사업단 / 본부/지사/지점/팀 합계 금액 작업 START ///////////////////////////////////////////////////////////////////

 --	drop table #tmp_사원조직별합계
   create table #tmp_사원조직별합계(
    사업단코드                    varchar(10)  null,
	본부코드                      varchar(10)  null,
	지점코드                      varchar(10)  null,
	센터코드                      varchar(10)  null,
    팀코드                        varchar(10)  null,
	사업단명                      varchar(100)  null,
	본부명                        varchar(100)  null,
	지점명                        varchar(100)  null,
	센터명                        varchar(100)  null,
    팀명                          varchar(100)  null,
	사원코드                      varchar(10) null,
	사원명                        varchar(80) null,
	재직구분                      varchar(10) null,
	당월재적                      numeric(18,0) default 0,
	가동율                        numeric(5,1),
	순서                          numeric(18,0) default 0, 
	순서4                          numeric(18,0) default 0, 
	점포레벨                      int default 9,
	점포코드                      varchar(10) null,

	당월가동			    	  numeric(13,0) default 0,
	전월가동			    	  numeric(13,0) default 0,	
	생보_건수			    	  numeric(13,0) default 0,
	생보_초회보험료		    	  numeric(13,0) default 0,
	생보_월납보험료	     	      numeric(13,0) default 0,
	생보_전월건수     	  		  numeric(13,0) default 0,
	생보_전월초회보험료 	   	  numeric(13,0) default 0,
	생보_연금    		    	  numeric(13,0) default 0,
	생보_연금보험료 		 	  numeric(13,0) default 0,
	생보_저축 				 	  numeric(13,0) default 0,
	생보_저축보험료 		 	  numeric(13,0) default 0,
	생보_보장 			    	  numeric(13,0) default 0,
	생보_보장보험료 		 	  numeric(13,0) default 0,
	생보_종신 				 	  numeric(13,0) default 0,
	생보_종신보험료 		 	  numeric(13,0) default 0,
	생보_변액 			    	  numeric(13,0) default 0,
	생보_변액보험료 		 	  numeric(13,0) default 0,
	생보_기타 				 	  numeric(13,0) default 0,
	생보_기타보험료 	 	 	  numeric(13,0) default 0,
	손보_건수 			    	  numeric(13,0) default 0,
	손보_초회보험료 		 	  numeric(13,0) default 0,
	손보_월납보험료 	     	  numeric(13,0) default 0,
	손보_전월건수      	  		  numeric(13,0) default 0,
	손보_전월초회보험료 	   	  numeric(13,0) default 0,
	손보_연금 			    	  numeric(13,0) default 0,
	손보_연금보험료 		 	  numeric(13,0) default 0,
	손보_저축 				 	  numeric(13,0) default 0,
	손보_저축보험료 		 	  numeric(13,0) default 0,
	손보_보장 			    	  numeric(13,0) default 0,
	손보_보장보험료 		 	  numeric(13,0) default 0,
	손보_재물 				 	  numeric(13,0) default 0,
	손보_재물보험료  		 	  numeric(13,0) default 0,
	손보_기타 			    	  numeric(13,0) default 0,
	손보_기타보험료 		 	  numeric(13,0) default 0,
	자동차_건수 		    	  numeric(13,0) default 0,
	자동차_원수보험료 	    	  numeric(13,0) default 0,
	자동차_전월건수 	      	  numeric(13,0) default 0,
	자동차_전월원수보험료   	  numeric(13,0) default 0,
	일반_건수 			    	  numeric(13,0) default 0,
	일반_원수보험료 		 	  numeric(13,0) default 0,
	일반_전월건수 		       	  numeric(13,0) default 0,
	일반_전월원수보험료	   		  numeric(13,0) default 0
   )
     
	-- 회사전체
	if (@점포코드 ='0000000000')  
	-- drop table #전체합계
	insert into #tmp_사원조직별합계
	select  '0000000000' 사업단코드, '' 본부코드, '' 지점코드, '' 센터코드, '' 팀코드
	        ,' 회사계 ' 사업단명,  '' 본부명,'' 지점명, '' 센터명, '' 팀명, '' 사원코드, '' 사원명, '' 재직구분, 0 당월재적, 0 가동율, 0 순서, 0 순서4, 0 조직레벨, 	'0000000000'  점포코드,
			sum(당월가동) 당월가동,			sum(전월가동) 전월가동, 
			sum(생보_건수) 생보_건수,		sum(생보_초회보험료) 생보_초회보험료,		sum(생보_월납보험료) 생보_월납보험료,	sum(생보_전월건수) 생보_전월건수,   sum(생보_전월초회보험료) 생보_전월초회보험료,
			sum(생보_연금) 생보_연금,		sum(생보_연금보험료) 생보_연금보험료,		sum(생보_저축) 생보_저축,				sum(생보_저축보험료) 생보_저축보험료,
			sum(생보_보장) 생보_보장,		sum(생보_보장보험료) 생보_보장보험료,		sum(생보_종신) 생보_종신,				sum(생보_종신보험료) 생보_종신보험료,
			sum(생보_변액) 생보_변액,		sum(생보_변액보험료) 생보_변액보험료,		sum(생보_기타) 생보_기타,				sum(생보_기타보험료) 생보_기타보험료,	 	
			sum(손보_건수) 손보_건수,		sum(손보_초회보험료) 손보_초회보험료,		sum(손보_월납보험료) 손보_월납보험료,	sum(손보_전월건수) 손보_전월건수,   sum(손보_전월초회보험료) 손보_전월초회보험료,
			sum(손보_연금) 손보_연금,		sum(손보_연금보험료) 손보_연금보험료,		sum(손보_저축) 손보_저축,				sum(손보_저축보험료) 손보_저축보험료,
			sum(손보_보장) 손보_보장,		sum(손보_보장보험료) 손보_보장보험료,		sum(손보_재물) 손보_재물,				sum(손보_재물보험료) 손보_재물보험료, 
			sum(손보_기타) 손보_기타,		sum(손보_기타보험료) 손보_기타보험료,
			sum(자동차_건수) 자동차_건수,	sum(자동차_원수보험료) 자동차_원수보험료,	sum(자동차_전월건수) 자동차_전월건수,	sum(자동차_전월원수보험료) 자동차_전월원수보험료,
			sum(일반_건수) 일반_건수,		sum(일반_원수보험료) 일반_원수보험료,		sum(일반_전월건수) 일반_전월건수,		sum(일반_전월원수보험료) 일반_전월원수보험료 
	from	#tmp_사원별합계  
	 

	--1-1. 팀 합계금액 조회 
   if (@점포레벨 <= 6) 
   insert into #tmp_사원조직별합계
	select	사업단코드, 본부코드, 지점코드, 센터코드, 팀코드 
	        ,사업단명,  본부명, 지점명, 센터명, 팀명,'' 사원코드, '' 사원명, '' 재직구분, 0 당월재적, 0 가동율, 0 순서, 5 순서4,6 조직레벨, 팀코드 as 점포코드,	
			sum(당월가동) 당월가동,  sum(전월가동) 전월가동, 
			sum(생보_건수) 생보_건수, sum(생보_초회보험료) 생보_초회보험료,	sum(생보_월납보험료) 생보_월납보험료,sum(생보_전월건수) 생보_전월건수,   sum(생보_전월초회보험료) 생보_전월초회보험료,
			sum(생보_연금) 생보_연금, sum(생보_연금보험료) 생보_연금보험료,	sum(생보_저축) 생보_저축,	     sum(생보_저축보험료) 생보_저축보험료,
			sum(생보_보장) 생보_보장, sum(생보_보장보험료) 생보_보장보험료,	sum(생보_종신) 생보_종신,	     sum(생보_종신보험료) 생보_종신보험료,
			sum(생보_변액) 생보_변액, sum(생보_변액보험료) 생보_변액보험료,	sum(생보_기타) 생보_기타,	     sum(생보_기타보험료) 생보_기타보험료,	 	
			sum(손보_건수) 손보_건수, sum(손보_초회보험료) 손보_초회보험료,	sum(손보_월납보험료) 손보_월납보험료,sum(손보_전월건수) 손보_전월건수,   sum(손보_전월초회보험료) 손보_전월초회보험료,
			sum(손보_연금) 손보_연금, sum(손보_연금보험료) 손보_연금보험료,	sum(손보_저축) 손보_저축,      sum(손보_저축보험료) 손보_저축보험료,
			sum(손보_보장) 손보_보장, sum(손보_보장보험료) 손보_보장보험료,	sum(손보_재물) 손보_재물,      sum(손보_재물보험료) 손보_재물보험료, 
			sum(손보_기타) 손보_기타, sum(손보_기타보험료) 손보_기타보험료,

			sum(자동차_건수) 자동차_건수,sum(자동차_원수보험료) 자동차_원수보험료, sum(자동차_전월건수) 자동차_전월건수,  sum(자동차_전월원수보험료) 자동차_전월원수보험료,
			sum(일반_건수) 일반_건수,	 sum(일반_원수보험료) 일반_원수보험료,	 sum(일반_전월건수) 일반_전월건수,	sum(일반_전월원수보험료) 일반_전월원수보험료 
	from	#tmp_사원별합계 
	where  팀코드 <> '' 
	group by 사업단코드,본부코드, 지점코드, 센터코드, 팀코드,사업단명,  본부명, 지점명, 센터명, 팀명
  


	--2-1. 센터 합계금액 조회
	if (@점포레벨 <= 5) 
	insert into #tmp_사원조직별합계
	select	사업단코드, 본부코드, 지점코드, 센터코드, '' 팀코드 
	        ,사업단명,  본부명, 지점명, 센터명, '' 팀명, '' 사원코드, '' 사원명, '' 재직구분, 0 당월재적,0 가동율, 0 순서, 4 순서4, 5 조직레벨, 센터코드 as 점포코드,
			sum(당월가동) 당월가동,  sum(전월가동) 전월가동, 
			sum(생보_건수) 생보_건수, sum(생보_초회보험료) 생보_초회보험료,	sum(생보_월납보험료) 생보_월납보험료,sum(생보_전월건수) 생보_전월건수,   sum(생보_전월초회보험료) 생보_전월초회보험료,
			sum(생보_연금) 생보_연금, sum(생보_연금보험료) 생보_연금보험료,	sum(생보_저축) 생보_저축,	     sum(생보_저축보험료) 생보_저축보험료,
			sum(생보_보장) 생보_보장, sum(생보_보장보험료) 생보_보장보험료,	sum(생보_종신) 생보_종신,	     sum(생보_종신보험료) 생보_종신보험료,
			sum(생보_변액) 생보_변액, sum(생보_변액보험료) 생보_변액보험료,	sum(생보_기타) 생보_기타,	     sum(생보_기타보험료) 생보_기타보험료,	 	
			sum(손보_건수) 손보_건수, sum(손보_초회보험료) 손보_초회보험료,	sum(손보_월납보험료) 손보_월납보험료,sum(손보_전월건수) 손보_전월건수,   sum(손보_전월초회보험료) 손보_전월초회보험료,
			sum(손보_연금) 손보_연금, sum(손보_연금보험료) 손보_연금보험료,	sum(손보_저축) 손보_저축,      sum(손보_저축보험료) 손보_저축보험료,
			sum(손보_보장) 손보_보장, sum(손보_보장보험료) 손보_보장보험료,	sum(손보_재물) 손보_재물,      sum(손보_재물보험료) 손보_재물보험료, 
			sum(손보_기타) 손보_기타, sum(손보_기타보험료) 손보_기타보험료,
			sum(자동차_건수) 자동차_건수,sum(자동차_원수보험료) 자동차_원수보험료, sum(자동차_전월건수) 자동차_전월건수,  sum(자동차_전월원수보험료) 자동차_전월원수보험료,
			sum(일반_건수) 일반_건수,	 sum(일반_원수보험료) 일반_원수보험료,	 sum(일반_전월건수) 일반_전월건수,	sum(일반_전월원수보험료) 일반_전월원수보험료 
	from	#tmp_사원별합계 
	where (센터코드 <> '' )
	group by 사업단코드, 본부코드, 지점코드, 센터코드, 사업단명,  본부명, 지점명, 센터명
  

	--3-1. 지점 합계금액 조회
	if (@점포레벨 <= 4) 
	insert into #tmp_사원조직별합계
	select	사업단코드, 본부코드, 지점코드, '' 센터코드, '' 팀코드
	        ,사업단명,  본부명, 지점명, '' 센터명, '' 팀명, '' 사원코드, '' 사원명, '' 재직구분, 0 당월재적, 0 가동율,  0 순서, 3 순서4,4 조직레벨, 지점코드 as 점포코드,
			sum(당월가동) 당월가동,  sum(전월가동) 전월가동, 
			sum(생보_건수) 생보_건수, sum(생보_초회보험료) 생보_초회보험료,	sum(생보_월납보험료) 생보_월납보험료,sum(생보_전월건수) 생보_전월건수,   sum(생보_전월초회보험료) 생보_전월초회보험료,
			sum(생보_연금) 생보_연금, sum(생보_연금보험료) 생보_연금보험료,	sum(생보_저축) 생보_저축,	     sum(생보_저축보험료) 생보_저축보험료,
			sum(생보_보장) 생보_보장, sum(생보_보장보험료) 생보_보장보험료,	sum(생보_종신) 생보_종신,	     sum(생보_종신보험료) 생보_종신보험료,
			sum(생보_변액) 생보_변액, sum(생보_변액보험료) 생보_변액보험료,	sum(생보_기타) 생보_기타,	     sum(생보_기타보험료) 생보_기타보험료,	 	
			sum(손보_건수) 손보_건수, sum(손보_초회보험료) 손보_초회보험료,	sum(손보_월납보험료) 손보_월납보험료,sum(손보_전월건수) 손보_전월건수,   sum(손보_전월초회보험료) 손보_전월초회보험료,
			sum(손보_연금) 손보_연금, sum(손보_연금보험료) 손보_연금보험료,	sum(손보_저축) 손보_저축,      sum(손보_저축보험료) 손보_저축보험료,
			sum(손보_보장) 손보_보장, sum(손보_보장보험료) 손보_보장보험료,	sum(손보_재물) 손보_재물,      sum(손보_재물보험료) 손보_재물보험료, 
			sum(손보_기타) 손보_기타, sum(손보_기타보험료) 손보_기타보험료,
			sum(자동차_건수) 자동차_건수,sum(자동차_원수보험료) 자동차_원수보험료, sum(자동차_전월건수) 자동차_전월건수,  sum(자동차_전월원수보험료) 자동차_전월원수보험료,
			sum(일반_건수) 일반_건수,	 sum(일반_원수보험료) 일반_원수보험료,	 sum(일반_전월건수) 일반_전월건수,	sum(일반_전월원수보험료) 일반_전월원수보험료 
	from	#tmp_사원별합계 
	where (지점코드 <> '' )
	group by 사업단코드, 본부코드, 지점코드,사업단명,  본부명, 지점명 
  

	--4-1. 본부 합계금액 조회
	if (@점포레벨 <= 2)
	insert into #tmp_사원조직별합계
	select 사업단코드, 본부코드, '' 지점코드,	'' 센터코드, '' 팀코드
	        ,사업단명,  본부명, '' 지점명, '' 센터명, '' 팀명, '' 사원코드, '' 사원명, '' 재직구분, 0 당월재적,0 가동율,  0 순서, 2 순서4, 2 조직레벨, 본부코드 as 점포코드,
			sum(당월가동) 당월가동,  sum(전월가동) 전월가동, 
			sum(생보_건수) 생보_건수, sum(생보_초회보험료) 생보_초회보험료,	sum(생보_월납보험료) 생보_월납보험료,sum(생보_전월건수) 생보_전월건수,   sum(생보_전월초회보험료) 생보_전월초회보험료,
			sum(생보_연금) 생보_연금, sum(생보_연금보험료) 생보_연금보험료,	sum(생보_저축) 생보_저축,	     sum(생보_저축보험료) 생보_저축보험료,
			sum(생보_보장) 생보_보장, sum(생보_보장보험료) 생보_보장보험료,	sum(생보_종신) 생보_종신,	     sum(생보_종신보험료) 생보_종신보험료,
			sum(생보_변액) 생보_변액, sum(생보_변액보험료) 생보_변액보험료,	sum(생보_기타) 생보_기타,	     sum(생보_기타보험료) 생보_기타보험료,	 	
			sum(손보_건수) 손보_건수, sum(손보_초회보험료) 손보_초회보험료,	sum(손보_월납보험료) 손보_월납보험료,sum(손보_전월건수) 손보_전월건수,   sum(손보_전월초회보험료) 손보_전월초회보험료,
			sum(손보_연금) 손보_연금, sum(손보_연금보험료) 손보_연금보험료,	sum(손보_저축) 손보_저축,      sum(손보_저축보험료) 손보_저축보험료,
			sum(손보_보장) 손보_보장, sum(손보_보장보험료) 손보_보장보험료,	sum(손보_재물) 손보_재물,      sum(손보_재물보험료) 손보_재물보험료, 
			sum(손보_기타) 손보_기타, sum(손보_기타보험료) 손보_기타보험료,
			sum(자동차_건수) 자동차_건수,sum(자동차_원수보험료) 자동차_원수보험료, sum(자동차_전월건수) 자동차_전월건수,  sum(자동차_전월원수보험료) 자동차_전월원수보험료,
			sum(일반_건수) 일반_건수,	 sum(일반_원수보험료) 일반_원수보험료,	 sum(일반_전월건수) 일반_전월건수,	sum(일반_전월원수보험료) 일반_전월원수보험료 
	from	#tmp_사원별합계 
	where 본부코드 <> ''
	group by 사업단코드,본부코드,사업단명,  본부명 
	 

	--5-1. 사업단 합계금액 조회
	if (@점포레벨 <= 1)
	insert into #tmp_사원조직별합계
	select 사업단코드,	'' 본부코드, '' 지점코드,	'' 센터코드, '' 팀코드
	       ,사업단명, '' 본부명,'' 지점명,'' 센터명, '' 팀명, '' 사원코드, '' 사원명, '' 재직구분, 0 당월재적,0 가동율, 0 순서, 1 순서4, 1 조직레벨, 사업단코드 as 점포코드,
			sum(당월가동) 당월가동,  sum(전월가동) 전월가동, 
			sum(생보_건수) 생보_건수, sum(생보_초회보험료) 생보_초회보험료,	sum(생보_월납보험료) 생보_월납보험료,sum(생보_전월건수) 생보_전월건수,   sum(생보_전월초회보험료) 생보_전월초회보험료,
			sum(생보_연금) 생보_연금, sum(생보_연금보험료) 생보_연금보험료,	sum(생보_저축) 생보_저축,	     sum(생보_저축보험료) 생보_저축보험료,
			sum(생보_보장) 생보_보장, sum(생보_보장보험료) 생보_보장보험료,	sum(생보_종신) 생보_종신,	     sum(생보_종신보험료) 생보_종신보험료,
			sum(생보_변액) 생보_변액, sum(생보_변액보험료) 생보_변액보험료,	sum(생보_기타) 생보_기타,	     sum(생보_기타보험료) 생보_기타보험료,	 	
			sum(손보_건수) 손보_건수, sum(손보_초회보험료) 손보_초회보험료,	sum(손보_월납보험료) 손보_월납보험료,sum(손보_전월건수) 손보_전월건수,   sum(손보_전월초회보험료) 손보_전월초회보험료,
			sum(손보_연금) 손보_연금, sum(손보_연금보험료) 손보_연금보험료,	sum(손보_저축) 손보_저축,      sum(손보_저축보험료) 손보_저축보험료,
			sum(손보_보장) 손보_보장, sum(손보_보장보험료) 손보_보장보험료,	sum(손보_재물) 손보_재물,      sum(손보_재물보험료) 손보_재물보험료, 
			sum(손보_기타) 손보_기타, sum(손보_기타보험료) 손보_기타보험료,
			sum(자동차_건수) 자동차_건수,sum(자동차_원수보험료) 자동차_원수보험료, sum(자동차_전월건수) 자동차_전월건수,  sum(자동차_전월원수보험료) 자동차_전월원수보험료,
			sum(일반_건수) 일반_건수,	 sum(일반_원수보험료) 일반_원수보험료,	 sum(일반_전월건수) 일반_전월건수,	sum(일반_전월원수보험료) 일반_전월원수보험료 
	from	#tmp_사원별합계 
	where 사업단코드 <> ''
	group by 사업단코드,사업단명 
  

   -- 재적인원구하기  --------------------------------------------------------------
   -- 0. 회사전체...
    -- select A.점포코드, b.재직인원
	 update A set 당월재적 = 
	        ( select count(*) from  F_재적기준('0000000000',left(@종료일자,6)) where  집계대상 = 'Y'  and 재적대상여부 ='Y' ) 
	   from	#tmp_사원조직별합계  A  
	   where 점포코드 ='0000000000'		  

	     /*
		  select b.사업단 , count(*) 재적
		    from  F_재적기준('0000000000',left('20210630',6)) a
		   inner join 점포마스터v b on a.직상점포코드= b.점포코드 
		   where  집계대상 = 'Y'  and 재적대상여부 ='Y'
		   group by b.사업단

		     select b.본부 , count(*) 재적
		    from  F_재적기준('0000000000',left('20210630',6)) a
		   inner join 점포마스터v b on a.직상점포코드= b.점포코드 
		   where  집계대상 = 'Y'  and 재적대상여부 ='Y'
		   group by b.본부
		   */

   -- 1. 사업단.
    -- select A.점포코드, b.재직인원
	 update A set 당월재적 = 재직인원 
	   from	#tmp_사원조직별합계  A 
	  inner join (  
	       select b.사업단 as 점포코드 , count(*) 재직인원
		     from  F_재적기준('0000000000',left(@종료일자,6)) a
		     inner join 점포마스터v b on a.직상점포코드= b.점포코드 
		     where  집계대상 = 'Y'  and 재적대상여부 ='Y'
		    group by b.사업단 
	    ) B on A.점포코드 = B.점포코드 
     where   점포레벨 = 1

   -- 2. 본부.
    -- select A.점포코드, b.재직인원
	 update A set 당월재적 = 재직인원 
	from	#tmp_사원조직별합계  A 
	  inner join ( 
	      select b.본부 as 점포코드 , count(*) 재직인원
		     from  F_재적기준('0000000000',left(@종료일자,6)) a
		     inner join 점포마스터v b on a.직상점포코드= b.점포코드 
		     where  집계대상 = 'Y'  and 재적대상여부 ='Y'
		    group by b.본부 
	    ) B on A.점포코드 = B.점포코드 
     where   점포레벨 = 2

	 -- 3. 지점.
    -- select A.점포코드, b.재직인원
	 update A set 당월재적 = 재직인원 
	from	#tmp_사원조직별합계  A 
	  inner join ( 
	      select b.지점 as 점포코드 , count(*) 재직인원
		     from  F_재적기준('0000000000',left(@종료일자,6)) a
		     inner join 점포마스터v b on a.직상점포코드= b.점포코드 
		     where  집계대상 = 'Y'  and 재적대상여부 ='Y'
		    group by b.지점 
	    ) B on A.점포코드 = B.점포코드 
     where   점포레벨 = 4

	-- 4. 센터..
    -- select A.점포코드, b.재직인원
	 update A set 당월재적 = 재직인원 
	from	#tmp_사원조직별합계  A 
	  inner join ( 
	      select b.센터 as 점포코드 , count(*) 재직인원
		     from  F_재적기준('0000000000',left(@종료일자,6)) a
		     inner join 점포마스터v b on a.직상점포코드= b.점포코드 
		     where  집계대상 = 'Y'  and 재적대상여부 ='Y'
		    group by b.센터 
	    ) B on A.점포코드 = B.점포코드 
     where   점포레벨 = 5

	 -- 5. 팀..
    -- select A.점포코드, b.재직인원
	  update A set 당월재적 = 재직인원 
	from	#tmp_사원조직별합계  A 
	  inner join ( 
	      select b.팀 as 점포코드 , count(*) 재직인원
		     from  F_재적기준('0000000000',left(@종료일자,6)) a
		     inner join 점포마스터v b on a.직상점포코드= b.점포코드 
		     where  집계대상 = 'Y'  and 재적대상여부 ='Y'
		    group by b.팀 
	    ) B on A.점포코드 = B.점포코드 
     where   점포레벨 = 6
	 --------------------------------------------------------------------------------------
	  
	 
	-- 가동율 구하기. 
	/*	update	A
		set	  가동율 = case when 당월가동 > 0 and 당월재적 > 0 then (당월가동 / 당월재적) * 100 else 0 end 
				--인당생산성 = (월초_보험료 / 당월재적) 
		from	#tmp_사원별합계  A
		*/
		update	A
		set		가동율 = case when 당월가동 > 0 and 당월재적 > 0 then (당월가동 / 당월재적) * 100 else 0 end
				--인당생산성 = (월초_보험료 / 당월재적) 
		from	#tmp_사원조직별합계  A
		  


	update a set 센터명 = 팀명 , 팀명 = '', 점포레벨 = 5
	from #tmp_사원조직별합계 a
	where 팀코드 <> '' and 센터코드 = ''
	
	update a set 센터명 = 팀명 , 팀명 = '',점포레벨 = 5
	from #tmp_사원별합계 a
	where 팀코드 <> '' and 센터코드 = ''
	 
	
	-- 순서셋팅 
	update a set 순서  =   b.순서3 , 사원코드 = ''
	   from #tmp_사원조직별합계 a 
	  inner join 점포마스터 b on a.점포코드 = b.점포코드 
 
    -- 순서셋팅 
	update a set 순서  = b.순서3
	   from #tmp_사원별합계 a 
	  inner join 점포마스터 b on a.점포코드 = b.점포코드 
     

    -- 최종결과조회
	   SELECT 	* ,'1' AS sup_사업단, '1' AS sup_본부, '1' AS sup_지점, '1' as sup_센터, '1' as sup_팀
			FROM	(
			            SELECT	*
						FROM	#tmp_사원조직별합계
						UNION ALL
						SELECT	*
						FROM	#tmp_사원별합계   
					) AS AA 
			ORDER BY 순서 

 