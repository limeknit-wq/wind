-- =============================================
-- Author:		오종민
-- Create date: 2016.10.11
-- Description:	계약상태이력

-- select top 100 * from 계약상태이력
-- =============================================
CREATE PROCEDURE [dbo].[P_계약상태이력](
	@보험사코드		nvarchar(10)	= ''
	, @증권번호		nvarchar(20)	= ''
	, @시작일자		nvarchar(10)	= ''
	, @종료일자		nvarchar(10)	= ''
	, @계약상태		nvarchar(20)	= ''
	, @계약상세상태	nvarchar(50)	= ''
	, @변경구분		nvarchar(20)	= ''
	, @비고			nvarchar(200)	= ''
	, @등록사원코드	nvarchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if not exists (select 'X' from 계약상태이력 (nolock) where 보험사코드 = @보험사코드 and 증권번호 = @증권번호)
	begin
		insert into 계약상태이력(보험사코드, 증권번호, 시작일자, 종료일자, 계약상태, 계약상세상태, 변경구분, 비고, 등록사원코드, 수정사원코드)
		select	보험사코드, 증권번호, 계약일자, '99991231', 계약상태, 계약상세상태, '계약등록', '', @등록사원코드, @등록사원코드
		from	계약마스터 (nolock)
		where	보험사코드 = @보험사코드
		and		증권번호 = @증권번호
	end

	if isnull(@시작일자, '') = '' select @시작일자 = convert(nvarchar(8), getdate(), 112)

	update	a
	set		종료일자		= convert(nvarchar(8), dateadd(day, -1, @시작일자), 112)
			, 수정사원코드	= @등록사원코드
			, 수정일자		= getdate()
	from	계약상태이력 as a
	where	보험사코드		= @보험사코드
	and		증권번호		= @증권번호
	and		일련번호		= (select	max(b.일련번호)
							   from		계약상태이력 as b (nolock)
							   where	b.보험사코드	= 보험사코드
							   and		b.증권번호		= 증권번호)

	insert into 계약상태이력(보험사코드, 증권번호, 시작일자, 종료일자, 계약상태, 계약상세상태, 변경구분, 비고, 등록사원코드, 수정사원코드)
	values (@보험사코드, @증권번호, @시작일자, '99991231', @계약상태, @계약상세상태, @변경구분, @비고, @등록사원코드, @등록사원코드)
END

