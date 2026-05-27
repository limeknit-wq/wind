-- =============================================
-- Author:		오종민
-- Create date: 2016.04.14
-- Description:	사원_위촉계약서접수이력 저장, 수정 및 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonFPUpload_위촉계약서_처리](
	@구분			varchar(2)	= 'i'
	, @사원코드		varchar(10)	= ''
	, @접수일자		varchar(10)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n접수일자	varchar(8)

	select @n접수일자 = replace(replace(@접수일자, '-', ''), '.', '')

	if @구분 = 'i'
	begin
		update	a
		set		수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	사원_위촉계약서접수이력 a
		where	사원코드		= @사원코드
		and		접수일자		= @n접수일자

		if @@ROWCOUNT = 0
		begin
			insert	into 사원_위촉계약서접수이력(사원코드, 접수일자, 등록사원코드, 수정사원코드)
			values	(@사원코드, @접수일자, @등록사원코드, @등록사원코드)
		end
	end -- end of if @구분 = 'i'

	if @구분 = 'd'
	begin
		delete	a
		from	사원_위촉계약서접수이력 a
		where	사원코드 = @사원코드
		and		접수일자 = @n접수일자
	end -- end of if @구분 = 'd'
END

