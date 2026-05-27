-- =============================================
-- Author:		오종민
-- Create date: 2016.04.14
-- Description:	사원_특별위촉대상자 처리
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonFPUpload_특별위촉대상_처리](
	@구분			varchar(2)		= 'i'
	, @사원코드		varchar(10)		= ''
	, @입사일자		varchar(10)		= ''
	, @채무액		numeric(18, 0)	= 0
	, @기타			varchar(200)	= ''
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n특별위촉여부	varchar(2)

	select @입사일자 = replace(replace(@입사일자, '-', ''), '.', '')

	-- 업로드 한 사람 중에 입사일자가 있는 사람만 특별위촉대상을 'T' 로 지정
	select @n특별위촉여부 = case when @입사일자 <> '' then 'T' else 'F' end

	if @구분 = 'i'
	begin
		update	a
		set		입사일자		= @입사일자
				, 채무액		= @채무액
				, 기타			= @기타
				, 수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	사원_특별위촉대상자 as a
		where	사원코드		= @사원코드

		if @@ROWCOUNT = 0
		begin
			insert	into 사원_특별위촉대상자(사원코드, 입사일자, 채무액, 기타, 등록사원코드, 수정사원코드)
			values	(@사원코드, @입사일자, @채무액, @기타, @등록사원코드, @등록사원코드)
		end

		update	a
		set		특별위촉여부	= @n특별위촉여부
		from	사원_상세1 as a
		where	사원코드		= @사원코드

		if @@ROWCOUNT = 0
		begin
			insert	into 사원_상세1(사원코드, 특별위촉여부)
			values	(@사원코드, @n특별위촉여부)
		end
	end

	if @구분 = 'd'
	begin
		delete	a
		from	사원_특별위촉대상자 as a
		where	사원코드 = @사원코드

		update	a
		set		특별위촉여부	= 'F'
		from	사원_상세1 as a
		where	사원코드		= @사원코드
	end
END
