
-- exec P_영업일보_사원상세_GA N'20200301',N'20200312',N'0000000003',N'',N'전체','',''

-- exec P_영업일보_사원상세_GA N'20200301',N'20200312',N'M430904',N'0000000003',N'',N'',N'월납'

-- exec P_영업일보_사원상세_GA N'20191201',N'20191231',N'M431358',N'전체',N'N',N'ISR200',N''

--select * From 계약마스터_GA_2v where 계약일자 between '20200101' and '20200131' and 계약상태 = 'c01'

CREATE proc [dbo].[P_통계_영업일보_사원상세_GA] 
	@시작일		char(10)='',    -- 기준일 : 조회시작일.
	@종료일		char(10)='',    -- 조회종료일 
	@점포코드   varchar(10) = '',
	@사원코드	varchar(20)='',
    @구분		varchar(20)='', -- 전체,장기,일반,자동차  
	@보험사구분	varchar(20) ='',-- 생보,손보
	@보험사코드	varchar(20) ='',-- 보험사코드     
	@납방		varchar(20) = ''-- 월납여부...
	AS
BEGIN  

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	declare
		@당월시작일 char(10) 

	if(@보험사코드 = '00000') set @보험사코드 =''  
	
	set @사원코드 = isnull(@사원코드,'')

	if @점포코드 ='0000000000' set @점포코드 =''
	--SET @납방 =  CASE WHEN @납방 = '' THEN '' ELSE '월납' END 

	create table #tmp_rst(
		증권번호	    varchar(50) null,
		수금사원명      varchar(30) null,
		보험사명        varchar(30) null,
		상품명          varchar(500) null,
		상품종류        varchar(30) null,
        월납화보험료    numeric(18,0) null, -- 2025.04.03 추가
		납입보험료      numeric(18,0) null,
		환산보험료      numeric(18,0) null,
		조정환산액      numeric(18,0) null,
		납입방법        varchar(30) null,
		계약일자        varchar(10) null,
		만기일자        varchar(10) null,
		계약상태        varchar(30) null,
		계약자          varchar(100) null,
		사업단명	    varchar(100) null,
		본부명		    varchar(100) null,
		지점명		    varchar(100) null,
		센터명		    varchar(100) null,
		팀명		    varchar(100) null
	)

	if @구분 = '전체' 
		insert into #tmp_rst
		select  증권번호,수금사원명,보험사명,상품명,상품종류
                ,isnull(월납화보험료,0)
                ,isnull(납입보험료,0)
                ,isnull(환산보험료,0)
                ,isnull(조정환산액,0)
                ,납입방법,계약일자,만기일자,계약상태,계약자   
			    ,a.사업단명,a.본부명,a.지점명,a.센터명,a.팀명
		from    계약마스터_통계V_GA a (nolock)
		inner join 
                F_ORG_TopDown(@점포코드) b 
        on      a.수금_직상점포 = b.점포코드 
		where   계약일자 between @시작일 and @종료일 
		and     수금사원코드 like @사원코드+'%'
		and     계약상태 in ('C01', '정상')    
	--	AND	    ISNULL(A.보험사구분,'') LIKE @보험사구분+ '%'
		and	    isnull(A.보험사코드,'') like case @보험사구분 
                                                when 'L' then 'ISR1%'
												when 'N' then 'ISR2%'
												when ''	 then  @보험사코드+'%'
								             end --isnull(제휴사,'') like @보험사코드+'%'
		and     납입방법 like @납방+'%'	 

	if @구분 = '장기' 
		insert into #tmp_rst
		select  증권번호,수금사원명,보험사명,상품명,상품종류
                ,isnull(월납화보험료,0)
                ,isnull(납입보험료,0)
                ,isnull(환산보험료,0)
                ,isnull(조정환산액,0)
                ,납입방법,계약일자,만기일자,계약상태,계약자   
			    ,a.사업단명,a.본부명,a.지점명,a.센터명,a.팀명
		from    계약마스터_통계V_GA   a (nolock)
		inner join 
                F_ORG_TopDown(@점포코드) b 
        on      a.수금_직상점포 = b.점포코드 
		where   계약일자 between @시작일 and @종료일 
		and     수금사원코드 like @사원코드+'%'
		and     계약상태 in ('C01', '정상')    
		and     계약구분 not in ('자동차','일반')
		--AND	ISNULL(A.보험사구분,'') LIKE @보험사구분+ '%'
		and	    isnull(A.보험사코드,'') like case @보험사구분 
                                                when 'L' then 'ISR1%'
												when 'N' then 'ISR2%'
												when ''	 then  @보험사코드+'%'
										     end --isnull(제휴사,'') like @보험사코드+'%'
		and     납입방법 like @납방+'%'	

	if @구분 = '일반' 
		insert into #tmp_rst
		select  증권번호,수금사원명,보험사명,상품명,상품종류
                ,isnull(월납화보험료,0)
                ,isnull(납입보험료,0)
                ,isnull(환산보험료,0)
                ,isnull(조정환산액,0)
                ,납입방법,계약일자,만기일자,계약상태,계약자   
			    ,a.사업단명,a.본부명,a.지점명,a.센터명,a.팀명
		from    계약마스터_통계V_GA   a (nolock)
		inner join 
                F_ORG_TopDown(@점포코드) b 
        on      a.수금_직상점포 = b.점포코드 
		where   계약일자 between @시작일 and @종료일 
		and     수금사원코드 like @사원코드+'%'
		and     계약상태 in ('C01', '정상')    
		and     계약구분 in ('일반')
	--	AND	    ISNULL(A.보험사구분,'') LIKE @보험사구분+ '%'
		and	    isnull(A.보험사코드,'') like case @보험사구분 
                                                when 'L' then 'ISR1%'
												when 'N' then 'ISR2%'
												when ''	 then  @보험사코드+'%'
										     end --isnull(제휴사,'') like @보험사코드+'%'
		and     납입방법 like @납방+'%'	

	if @구분 = '자동차' 
		insert into #tmp_rst
		select  증권번호,수금사원명,보험사명,상품명,상품종류
                ,isnull(월납화보험료,0)
                ,isnull(납입보험료,0)
                ,isnull(환산보험료,0)
                ,isnull(조정환산액,0)
                ,납입방법,계약일자,만기일자,계약상태,계약자   
			    ,a.사업단명,a.본부명,a.지점명,a.센터명,a.팀명
		from    계약마스터_통계V_GA   a (nolock)
		inner join 
                F_ORG_TopDown(@점포코드) b 
        on      a.수금_직상점포 = b.점포코드 
		where   계약일자 between @시작일 and @종료일 
		and     수금사원코드 like @사원코드+'%'
		and     계약상태 in ('C01', '정상')      
		and     계약구분 in ('자동차')
	--	AND	    ISNULL(A.보험사구분,'') LIKE @보험사구분+ '%'
		and	    isnull(A.보험사코드,'') like case @보험사구분 
                                                    when 'L' then 'ISR1%'
													when 'N' then 'ISR2%'
													when ''	 then  @보험사코드+'%'
									         end --isnull(제휴사,'') like @보험사코드+'%'
		and     납입방법 like @납방+'%'	
		 
	select * from #tmp_rst order by 계약일자

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
end