
-- =============================================
-- Author:		오종민
-- Create date: 2017.09.08
-- Description:	급여명세표(조직)
-- Modify date: 2019.04.30(Y.H.Y)
-- 수정사항	  : 업적년월을 지급년월로 수정
-- exec P_수수료리스트_본인 '201709','201709','0000000089',NULL,'조직','회사','재직'
-- exec P_수수료리스트_본인 '201804','201804','0000000008',NULL,'조직','회사','재직'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료리스트_본인](
	  @지급시작년월	varchar(8)	= ''
	, @지급종료년월	varchar(8)	= ''
	, @점포코드		varchar(10)	= ''
	, @사원코드		varchar(10)	= ''
	, @구분			varchar(20)	= ''
	, @권한			varchar(20)	= ''
	, @재직여부		varchar(10)	= '재직'
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n오늘일자					varchar(8)
        , @n조회가능_최종_마감년월	varchar(6)
		, @수수료마감체크  varchar(10) = ''
		, @n점포코드		varchar(10)

	select @n오늘일자	= convert(varchar(8), getdate(), 112)
	select @사원코드	= isnull(@사원코드, '')

	select @n점포코드 = MAX(isnull(지사,'999')) from F_ORG_TopDown_과거시점조직연동 ( @점포코드, @지급종료년월 )

	--#########################################
   --	마감체크
   IF ( @권한 <> '회사' )
   BEGIN
		--	마감체크
	   SELECT @수수료마감체크 = count(본사마감)
	   from 수수료마감
	   where 업적월 = LEFT(@지급종료년월,6)


	   IF ( @수수료마감체크 = 0 )
	   BEGIN
			Raiserror('지사 수수료 작업 완료후 조회가 가능합니다.',16, 1, '', '', '')
			return;
	   END

	   --	마감체크
	   SELECT @수수료마감체크 = ISNULL(본사마감,'N')
	   from 수수료마감
	   where 업적월 = LEFT(@지급종료년월,6)
	   and	점포코드 = @n점포코드

	   IF ( @수수료마감체크 = 'N' )
	   BEGIN
			Raiserror('지사 수수료 작업 완료후 조회가 가능합니다.',16, 1, '', '', '')
			return;
	   END

	   /*
	IF EXISTS (select  'X'
			   from		수수료마감 (nolock)
			   where	업적월		= LEFT(@업적시작년월,6)
			   and		본사마감	= 'N')
	   BEGIN
			Raiserror('지사 수수료 작업 완료후 조회가 가능합니다.',16, 1, '', '', '')
			return;
	   END
	   */


   END   
   --#########################################

	if @권한 <> '회사'
	begin
		if @구분 = '개인' -- 시작일자 체크
			select @n조회가능_최종_마감년월 = max(업적년월) from 마감마스터 where 급여개인오픈일 <= @n오늘일자

		if @구분 = '조직'  
			select @n조회가능_최종_마감년월 = max(업적년월) from 마감마스터 where 급여조직오픈일 <= @n오늘일자

		if @n조회가능_최종_마감년월 < @지급시작년월
			select	@지급시작년월 = '999999'
					, @지급종료년월 = '000000' -- 조회불가.

		if @n조회가능_최종_마감년월 < @지급종료년월
			select @지급종료년월 = @n조회가능_최종_마감년월 -- 개인오픈일 이전 max 일자.
	end

	if @재직여부 = '퇴직'
		set @재직여부 = ''

	if @사원코드 = ''
		set @사원코드 = '%'

	create table #수수료_집계(
		idx					int				identity
		, 업적년월			varchar(10)
		, 사원코드			varchar(20)
		, 사원명			varchar(30)
		, 지사              varchar(100)
		, 지점              varchar(100)
		, 직책				varchar(100)
		, 신계약건수		numeric(18, 0)	default 0
		, 신계약보험료		numeric(18, 0)	default 0
		, 유지계약건수		numeric(18, 0)	default 0
		, 유지계약보험료	numeric(18, 0)	default 0
		, 해약건수			numeric(18, 0)	default 0
		, 지급수수료		numeric(18, 0)	default 0
		, 세전지급액		numeric(18, 0)	default 0
		, 세금				numeric(18, 0)	default 0
		, 세후지급액		numeric(18, 0)  default 0 
		, 실지급액			numeric(18, 0)	default 0
		, 재직여부			varchar(10) 
		, 순서3             numeric(18,0)
	)

	insert into #수수료_집계(업적년월, 사원코드, 사원명,지사,지점, 직책, 신계약건수, 신계약보험료, 유지계약건수, 유지계약보험료
			, 해약건수, 지급수수료, 세전지급액, 세금, 세후지급액, 실지급액, 재직여부,순서3)
	select	지급년월, a.사원코드, b.사원명, isnull(b.지사명,'') 지사, isnull(b.지점명,'') 지점, 직책
			, ( case when 지급년월 > '201507' then
	        (select count(*) from 수수료상세_사원v where 업적년월 = a.지급년월 and 사원코드 = a.사원코드  and 수수료구분 ='FC' and 지급액 <> 0 and 수수료명	= '초회수수료' )		--and 수수료명 in ('모집유지수수료')
		   else 0 end ) 신계약건수, 
		   ( case when 지급년월 > '201507' then
	        (select isnull(sum(isnull(지급액,0)),0) from 수수료상세_사원v where 업적년월 = a.지급년월 and 사원코드 = a.사원코드 and 수수료구분 ='FC' and 수수료명	= '초회수수료')		--and 수수료명 in ('모집유지수수료')
		    else 0 end ) 신계약보험료 ,--,유지계약건수, 유지계약보험료

	      ( case when 지급년월 > '201507' then
	        (select count(*) from 수수료상세_사원v where 업적년월 = a.지급년월 and 사원코드 = a.사원코드  and 수수료구분 ='FC' and 지급액 <> 0 and 수수료명	= '유지수수료' )		--and 수수료명 in ('모집유지수수료')
		   else 0 end ) 유지계약건수,
	      ( case when 지급년월 > '201507' then
	        (select isnull(sum(isnull(지급액,0)),0) from 수수료상세_사원v where 업적년월 = a.지급년월 and 사원코드 = a.사원코드 and 수수료구분 ='FC' and 수수료명	= '유지수수료')		--and 수수료명 in ('모집유지수수료')
		    else 0 end ) 유지계약보험료 

			, 0, 0, 세전지급액, 소득세+주민세 as 세금, 기타지급세후+기타공제세후 세후지급액, 실지급액, b.재직여부 
			  --a.유지계약건수, 
	       , c.순서3 

	from	수수료집계_사원 as a (nolock)
			
			inner join 사원마스터v as b (nolock)
			on a.사원코드 = b.사원코드

			inner join F_ORG_TopDown_현시점(@점포코드) as c
			on b.직상점포코드 = c.점포코드

	where	지급년월 between @지급시작년월 and @지급종료년월
	and		a.사원코드 like @사원코드
	and		b.재직여부 like @재직여부 + '%'
    
	select	업적년월, 사원코드, 사원명, 지사, 지점, 신계약건수, 신계약보험료, 유지계약건수, 유지계약보험료
			, 해약건수, 지급수수료 수수료합계, 세전지급액, 세금, 세후지급액, 실지급액, 재직여부
			, 사원명 + ' (' + 직책 + ')' as 직책명
	from	#수수료_집계 as a
	order by 업적년월 desc, 순서3, 사원명
END

  
