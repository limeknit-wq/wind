
-- 신전산 MegaNet 반영 완료 
-- =============================================
-- Author:김종진
-- Create date: 2016.12.08
-- Description:	정산성적 조회

-- exec P_지급수수료_정산성적조회 '20161031','','null','null','','130001','조직'

-- select * from 수수료집계_사원정산성적
-- select 비밀번호,* from 사원마스터 where 사원코드 = '001000'
-- =============================================
CREATE PROCEDURE [dbo].[P_지급수수료_정산성적조회]
(
	@업적년월	varchar(10) = ''
    ,@사업단코드  varchar(10) = ''
    ,@본부코드  varchar(10) = ''
    ,@지점코드  varchar(10) = ''
	,@수금사원	varchar(15) = ''
	,@등록사원	varchar(15) = ''
	,@성적구분	varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare @n수금사원 varchar(15);

	set @n수금사원 = '';
	
	if @등록사원 in('130001','M410001','M410002')
	begin
		select @사업단코드='';
		select @본부코드='';
		select @지점코드='';
	end -- end of if:등록사원

	if (@수금사원 = '' or @수금사원 = '전체') 
	   set @n수금사원 = '전체'
	else
	   set @n수금사원 = @수금사원

-- 결과 조회 -----------------------------------------------------------------------------------------

	if @성적구분 = 'FC'
	begin

		select	a.사원코드,b.사원명,b.재직구분
				,b.사업단명,b.본부명,b.지점명,b.센터명,B.팀명
				,isnull(신계약성적,0) as 신계약성적
				,isnull(환수성적,0) as 환수성적 
				,isnull(부활성적,0) as 부활성적
				,isnull(정산성적,0) as 정산성적
				,isnull(월납생보인보장성,0) as 월납생보인보장성
				,isnull(월납손보인보장성,0) as 월납손보인보장성
				,isnull(월납생보연금성,0) as 월납생보연금성
				,isnull(월납생보저축성,0) as 월납생보저축성
		from	수수료집계_사원정산성적 as a
				inner join 사원마스터V as b on a.사원코드 = b.사원코드
		where	left(a.업적년월,6) = left(@업적년월,6)
		and		a.성적구분 = 'FC'
		and     b.사업단 like '%'+@사업단코드+'%'
		and     b.본부	like '%'+@본부코드+'%'
		and     b.지점	like '%'+@지점코드+'%'
		and		a.사원코드 between (case when @n수금사원 = '전체' then 'M00000000' else @n수금사원 end) and
								   (case when @n수금사원 = '전체' then 'M99999999' else @n수금사원 end)
		order by b.사업단명,b.본부명,b.지점명,b.센터명,B.팀명

	end -- end of if


	if @성적구분 = '조직'
	begin
		
		select	a.본부코드 AS 사업단코드
				,ISNULL(B.점포명,'') as 사업단명
				,a.지사코드 AS 본부코드
				,ISNULL(C.점포명,'') as 본부명
				,a.지점코드
				,ISNULL(D.점포명,'') as 지점명
				,a.센터코드
				,ISNULL(E.점포명,'') as 센터명
				,A.팀코드
				,ISNULL(F.점포명,'') as 팀명
				,isnull(신계약성적,0) as 신계약성적
				,isnull(환수성적,0) as 환수성적 
				,isnull(부활성적,0) as 부활성적
				,isnull(정산성적,0) as 정산성적
		from	수수료집계_사원정산성적 as a (NOLOCK)
		LEFT OUTER JOIN
				점포마스터 AS B (NOLOCK)
		ON		A.본부코드 = B.점포코드
		LEFT OUTER JOIN
				점포마스터 AS C (NOLOCK)
		ON		A.본부코드 = C.점포코드
		LEFT OUTER JOIN
				점포마스터 AS D (NOLOCK)
		ON		A.본부코드 = D.점포코드
		LEFT OUTER JOIN
				점포마스터 AS E (NOLOCK)
		ON		A.본부코드 = E.점포코드
		LEFT OUTER JOIN
				점포마스터 AS F (NOLOCK)
		ON		A.본부코드 = F.점포코드
		where	left(a.업적년월,6) = left(@업적년월,6)
		and		a.성적구분 = '조직'
		order by a.본부코드,a.지사코드,a.지점코드,a.팀코드

	end -- end of if


END
