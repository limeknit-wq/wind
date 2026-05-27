


-- exec P_영업일보_사원상세 N'20191220',N'20191231',N'M430904',N'전체',N'',N'',N'월납'

-- exec P_영업일보_사원상세 N'20200301',N'20200310',N'0000000003','',N'전체',N'',N'',N''

-- exec P_영업일보_사원상세 N'20191101',N'20191130',N'M430029',N'전체',N'',N'',N''

--select * From 계약마스터_GA_2v where 계약일자 between '20200101' and '20200131' and 계약상태 = 'c01'

--select * from 계약마스터_통계V where 모집사원코드 = 'M430029' AND 계약상태 = 'C01' order by 계약일자 DESC
--
--select * from 계약마스터_통계V where 증권번호 = '114887026' order by 계약일자 DESC

create proc [dbo].[P_통계_영업일보_사원상세_백업_20250403] 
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

	--IF @보험사구분 = ''
	--BEGIN
	--	SET @보험사코드 = 'ISR100'
	--END ELSE
	--BEGIN
	--	SET @보험사코드 = @보험사코드
	--END


	--SET @납방 =  CASE WHEN @납방 = '' THEN '' ELSE '월납' END 

	create table #tmp_rst( -- drop table #tmp_rst
		증권번호	    varchar(30) null,
		수금사원명      varchar(30) null,
		보험사구분      varchar(1) null,
		보험사명        varchar(30) null,
		상품명          varchar(500) null,
		상품종류        varchar(30) null,
		납입보험료      numeric(18,0) null,
		환산보험료      numeric(18,0) null,
		조정환산액      numeric(18,0) null,
		납입방법        varchar(30) null,
		계약일자        varchar(10) null,
		만기일자        varchar(10) null,
		계약상태        varchar(30) null,
		계약자          varchar(100) null,
		수금_사업단명	varchar(100) null,
		수금_본부명		varchar(100) null,
		수금_지점명		varchar(100) null,
		수금_센터명		varchar(100) null,
		수금_팀명		varchar(100) null
	)
	

	if @구분 = '전체' 
		insert into #tmp_rst
		select a.증권번호,a.수금_사원명 AS 수금사원명,a.보험사구분,a.보험사명,a.상품명,a.상품종류,a.원보험료 AS 납입보험료, a.보험사환산P_1차년도 AS 환산보험료
		    ,a.조정환산액		   
		   ,납입주기 AS 납입방법,계약일자,만기일자,계약상태,계약자명 AS 계약자 ,a.수금_사업단명,a.수금_본부명,a.수금_지점명,a.수금_센터명,a.수금_팀명
		from 계약마스터2V AS a (NOLOCK)
		 inner join F_ORG_TopDown(@점포코드) org on a.수금_직상점포 = org.점포코드  
		where 계약일자 between @시작일 and @종료일
		and 수금사원코드 like @사원코드+'%'
		and 계약상태 in ('C01', '정상')
		AND	ISNULL(A.보험사구분,'') LIKE @보험사구분+ '%'
		and	isnull(A.보험사코드,'') like case @보험사구분 when 'L' then 'ISR1%'
														  when 'N' then 'ISR2%'
														  when ''	 then  @보험사코드+'%'
										 end --isnull(제휴사,'') like @보험사코드+'%'
		and ISNULL(납입주기,'') like ''+'%'	 
		
	if @구분 = '장기' 
		insert into #tmp_rst
		select a.증권번호,a.수금_사원명 AS 수금사원명,a.보험사구분,a.보험사명,a.상품명,a.상품종류,a.원보험료 AS 납입보험료, a.보험사환산P_1차년도 AS 환산보험료,a.조정환산액,납입주기 AS 납입방법,계약일자,만기일자,계약상태,계약자명 AS 계약자 
			  ,a.수금_사업단명,a.수금_본부명,a.수금_지점명,a.수금_센터명,a.수금_팀명
		from 계약마스터2V AS a (NOLOCK)
		inner join F_ORG_TopDown(@점포코드) org on a.수금_직상점포 = org.점포코드  
		where 계약일자 between @시작일 and @종료일 
		and 수금사원코드 like @사원코드+'%'
		and 계약상태 in ('C01', '정상')    
		and 계약구분 not in ('자동차','일반')
		AND	ISNULL(A.보험사구분,'') LIKE @보험사구분+ '%'
		and	isnull(A.보험사코드,'') like case @보험사구분 when 'L' then 'ISR1%'
														  when 'N' then 'ISR2%'
														  when ''	 then  @보험사코드+'%'
										 end --isnull(제휴사,'') like @보험사코드+'%'
		and ISNULL(납입주기,'') like @납방+'%'	 

	if @구분 = '일반' 
		insert into #tmp_rst
		select a.증권번호,a.수금_사원명 AS 수금사원명,a.보험사구분,a.보험사명,a.상품명,a.상품종류,a.원보험료 AS 납입보험료, a.보험사환산P_1차년도 AS 환산보험료,a.조정환산액,납입주기 AS 납입방법,계약일자,만기일자,계약상태,계약자명 AS 계약자 
			  ,a.수금_사업단명,a.수금_본부명,a.수금_지점명,a.수금_센터명,a.수금_팀명
		from 계약마스터2V AS a (NOLOCK)
		inner join F_ORG_TopDown(@점포코드) org on a.수금_직상점포 = org.점포코드 
		 
		where 계약일자 between @시작일 and @종료일 
		and 수금사원코드 like @사원코드+'%'
		and 계약상태 in ('C01', '정상')    
		and 계약구분 in ('일반')
		AND	ISNULL(A.보험사구분,'') LIKE @보험사구분+ '%'
		and	isnull(A.보험사코드,'') like case @보험사구분 when 'L' then 'ISR1%'
														  when 'N' then 'ISR2%'
														  when ''	 then  @보험사코드+'%'
										 end --isnull(제휴사,'') like @보험사코드+'%'
		and ISNULL(납입주기,'') like @납방+'%'	 

	if @구분 = '자동차' 
		insert into #tmp_rst
		select a.증권번호,a.수금_사원명 AS 수금사원명,a.보험사구분,a.보험사명,a.상품명,a.상품종류,a.원보험료 AS 납입보험료, a.보험사환산P_1차년도 AS 환산보험료,a.조정환산액,납입주기 AS 납입방법,계약일자,만기일자,계약상태,계약자명 AS 계약자 
			  ,a.수금_사업단명,a.수금_본부명,a.수금_지점명,a.수금_센터명,a.수금_팀명
		from 계약마스터2V AS a (NOLOCK)
		inner join F_ORG_TopDown(@점포코드) org on a.수금_직상점포 = org.점포코드  
		where 계약일자 between @시작일 and @종료일 
		and 수금사원코드 like @사원코드+'%'
		and 계약상태 in ('C01', '정상')      
		and 계약구분 in ('자동차')
		AND	ISNULL(A.보험사구분,'') LIKE @보험사구분+ '%'
		and	isnull(A.보험사코드,'') like case @보험사구분 when 'L' then 'ISR1%'
														  when 'N' then 'ISR2%'
														  when ''	 then  @보험사코드+'%'
										 end --isnull(제휴사,'') like @보험사코드+'%'
		and ISNULL(납입주기,'') like @납방+'%'	 
	

		SELECT	* 
		FROM	#tmp_rst
		ORDER BY 계약일자


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
end