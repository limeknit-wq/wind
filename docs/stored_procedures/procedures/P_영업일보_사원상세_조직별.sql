


-- exec P_영업일보_사원상세_GA N'20191220',N'20191231',N'M430904',N'전체',N'',N'',N'월납'

 -- exec P_영업일보_사원상세_조직별_GA	N'20191101',N'20191130',NULL,N'전체',N'',N'',N'',N'0000000003',N'0000000994',N'0000003317',N'',NULL

 
CREATE proc [dbo].[P_영업일보_사원상세_조직별] 
	@시작일			char(10)=''    -- 기준일 : 조회시작일.
	,@종료일		char(10)=''    -- 조회종료일  
	,@사원코드		varchar(20)=''
    ,@구분			varchar(20)='' -- 전체,장기,일반,자동차  
	,@보험사구분	varchar(20) =''-- 생보,손보
	,@보험사코드	varchar(20) =''-- 보험사코드     
	,@납방			varchar(20) = ''-- 월납여부...
	,@사업단코드	varchar(10) = ''
	,@본부코드		varchar(10) = ''
	,@지점코드		varchar(10) = ''
	,@센터코드		varchar(10) = ''
	,@팀코드		varchar(10) = ''


	AS
BEGIN  

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	declare
		@당월시작일 char(10) 

	if(@보험사코드 = '00000') set @보험사코드 =''  

	--SET @납방 =  CASE WHEN @납방 = '' THEN '' ELSE '월납' END 

	create table #tmp_rst(
		증권번호	    varchar(30) null,
		수금사원명      varchar(30) null,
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
		계약자          varchar(100) null 
	)

	if @구분 = '전체'
	BEGIN
		insert into #tmp_rst
		select	증권번호
				,B.사원명 AS 수금사원명
				,보험사명
				,상품명
				,보종상세 AS 상품종류
				,원보험료 AS 납입보험료
				--,환산보험료
				--,조정환산액
				,납입주기 AS 납입방법 
				,계약일자
				,만기일자
				,계약상태
				,계약자명 AS 계약자
		from	계약마스터2v AS A (NOLOCK)
		INNER JOIN
				사원마스터V AS B
		ON		A.수금사원코드 = B.사원코드
		where	계약일자 between @시작일 and @종료일
		and		계약상태 IN('정상','C01')
		and		수금_사업단	LIKE @사업단코드 + '%'
		and		수금_본부	LIKE @본부코드 + '%'
		and		수금_지점	LIKE @지점코드 + '%'
		and		수금_센터	LIKE @센터코드 + '%'
		--and		팀코드	LIKE @팀코드 + '%'
	END

	if @구분 = '장기' 
	BEGIN
		insert into #tmp_rst
		select	증권번호
				,B.사원명 AS 수금사원명
				,보험사명
				,상품명
				,보종상세 AS 상품종류
				,원보험료 AS 납입보험료
				--,환산보험료
				--,조정환산액
				,납입주기 AS 납입방법 
				,계약일자
				,만기일자
				,계약상태
				,계약자명 AS 계약자
		from	계약마스터2v AS A (NOLOCK)
		INNER JOIN
				사원마스터V AS B
		ON		A.수금사원코드 = B.사원코드
		where	계약일자 between @시작일 and @종료일
		and		계약상태 IN('정상','C01')
		and		계약구분 not in ('자동차','일반')
		and		수금_사업단	LIKE @사업단코드 + '%'
		and		수금_본부	LIKE @본부코드 + '%'
		and		수금_지점	LIKE @지점코드 + '%'
		and		수금_센터	LIKE @센터코드 + '%'
		--and		팀코드	LIKE @팀코드 + '%'
	END


	if @구분 = '일반' 
	BEGIN	
		insert into #tmp_rst
		select	증권번호
				,B.사원명 AS 수금사원명
				,보험사명
				,상품명
				,보종상세 AS 상품종류
				,원보험료 AS 납입보험료
				--,환산보험료
				--,조정환산액
				,납입주기 AS 납입방법 
				,계약일자
				,만기일자
				,계약상태
				,계약자명 AS 계약자
		from	계약마스터2v AS A (NOLOCK)
		INNER JOIN
				사원마스터V AS B
		ON		A.수금사원코드 = B.사원코드
		where	계약일자 between @시작일 and @종료일
		and		계약상태 IN('정상','C01')
		and		계약구분 in ('일반')
		and		수금_사업단	LIKE @사업단코드 + '%'
		and		수금_본부	LIKE @본부코드 + '%'
		and		수금_지점	LIKE @지점코드 + '%'
		and		수금_센터	LIKE @센터코드 + '%'
		--and		팀코드	LIKE @팀코드 + '%'
	END

	if @구분 = '자동차' 
		insert into #tmp_rst
		select	증권번호
				,B.사원명 AS 수금사원명
				,보험사명
				,상품명
				,보종상세 AS 상품종류
				,원보험료 AS 납입보험료
				--,환산보험료
				--,조정환산액
				,납입주기 AS 납입방법 
				,계약일자
				,만기일자
				,계약상태
				,계약자명 AS 계약자
		from	계약마스터2v AS A (NOLOCK)
		INNER JOIN
				사원마스터V AS B
		ON		A.수금사원코드 = B.사원코드  
		where 계약일자 between @시작일 and @종료일 
		and		수금사원코드 = @사원코드
		and		계약상태 IN('정상','C01')
		and		계약구분 in ('자동차')
		and		수금_사업단	LIKE @사업단코드 + '%'
		and		수금_본부	LIKE @본부코드 + '%'
		and		수금_지점	LIKE @지점코드 + '%'
		and		수금_센터	LIKE @센터코드 + '%'
		--and		팀코드	LIKE @팀코드 + '%'
		 
	select * from #tmp_rst order by 계약일자

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
end