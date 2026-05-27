-- =============================================
-- Author:		오종민
-- Create date: 2016.04.14
-- Description:	사원_자격면허취득이력 업로드 처리
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonFPUpload_자격면허취득_처리](
	@구분			varchar(2)	= 'i'
	, @사원코드		varchar(10)	= ''
	, @자격구분명	varchar(50)	= ''
	, @자격증번호	varchar(20)	= ''
	, @취득일자		varchar(10)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n자격구분		varchar(10)
		, @n취득일자	varchar(8)

	select @n자격구분 = CD_CODE from SY_HRCODE where CL_CODE = 'HU52' and NM_CODE = @자격구분명
	select @n취득일자 = replace(replace(@취득일자, '-', ''), '.', '')

	if @구분 = 'i'
	begin
		update	a
		set		취득일자		= @n취득일자
				, 수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	사원_자격면허취득이력 a
		where	사원코드		= @사원코드
		and		자격구분		= @n자격구분
		and		자격증번호		= @자격증번호

		if @@ROWCOUNT = 0
		begin
			insert	into 사원_자격면허취득이력(사원코드, 자격구분, 자격증번호, 취득일자, 등록사원코드, 수정사원코드)
			values	(@사원코드, @n자격구분, @자격증번호, @n취득일자, @등록사원코드, @등록사원코드)
		end
	end -- end of if @구분 = 'i'

	if @구분 = 'd'
	begin
		delete	a
		from	사원_자격면허취득이력 a
		where	사원코드	= @사원코드
		and		자격구분	= @n자격구분
		and		자격증번호	= @자격증번호
	end -- end of if @구분 = 'd'
END

