-- =============================================
-- Author:		오종민
-- Create date: 2016.10.25
-- Description:	업로드(자동차) - 신계약 or 수수료 사원매칭처리
-- =============================================
CREATE PROCEDURE [dbo].[P_CarContractUpload_자동차사원매칭_처리](
	@업로드구분		varchar(10)	= ''
	, @업적년월		varchar(6)	= ''
	, @보험사코드	varchar(10)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select @보험사코드 = isnull(@보험사코드, '')

	if @업로드구분 = '신계약'
	begin
		update	a
		set		모집사원코드	= isnull(jc.사원코드, '203739')
				, 수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	계약_자동차신계약업로드 as a
				inner join 사원_사용인코드 as jc (nolock)
				on a.보험사코드 = jc.보험사코드
				and a.모집사용인코드 = jc.사용인코드
		where a.업적년월 =	@업적년월
		 and	isnull(모집사원코드, '') in ('', '203739')
		 and	a.보험사코드 like @보험사코드 + '%'
	end

	if @업로드구분 = '수수료'
	begin
		update	a
		set		모집사원코드	= isnull(jc.사원코드, '203739')
				, 모집사원명	= b.사원명
				, 수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	계약_자동차수수료업로드 as a
				inner join 사원_사용인코드 as jc (nolock)
				on a.보험사코드 = jc.보험사코드
				and a.모집사용인코드 = jc.사용인코드

				left outer join 사원마스터 as b (nolock)
				on isnull(jc.사원코드, '203739') = b.사원코드
		where  a.업적년월 =	@업적년월
		  and isnull(모집사원코드, '') in ('', '203739')
		  and a.보험사코드 like @보험사코드 + '%'
	end
END

