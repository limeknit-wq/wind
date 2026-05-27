-- =============================================
-- Author:		오종민
-- Create date: 2016.10.12
-- Description:	해당 문자가 있는 프로시저 검색

-- exec SP_프로시저_조회 'SY_HRCODE', 'M'
-- =============================================
CREATE PROCEDURE [dbo].[SP_프로시저_조회](
	@조회문자	varchar(max)	= ''
	, @조회구분	varchar(1)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @조회구분 = 'M'
	begin
		declare
			@nSQL			varchar(max)	= ''
			, @nStrWhere	varchar(max)	= ''

		select	@nSQL = @nSQL + 'select	distinct O.name as 프로시저명 '
		select	@nSQL = @nSQL + 'from	sys.sysobjects O '
		select	@nSQL = @nSQL + '		join sys.syscomments C '
		select	@nSQL = @nSQL + '		on O.id = C.id '
		select	@nSQL = @nSQL + 'where	O.xtype = ''P'' '

		while charindex('^', @조회문자) > 0
		begin
			select @nStrWhere = @nStrWhere + 'and C.text like ''%' + SUBSTRING(@조회문자, 1, CHARINDEX('^', @조회문자) - 1) + '%'' '
			select @조회문자 = Ltrim(RTRIM(SUBSTRING(@조회문자, charindex('^', @조회문자) + 1, len(@조회문자))))
		end

		select @nStrWhere = @nStrWhere + 'and C.text like ''%' + @조회문자 + '%'' '

		--print(@nSQL + @nStrWhere)
		exec(@nSQL + @nStrWhere)
	end

	else
	begin
		select	distinct O.name as 프로시저명
		from	sys.sysobjects O
				join sys.syscomments C
				on O.id = C.id
		where	O.xtype = 'P'
		and		C.text like '%' + @조회문자 + '%'
		order by name
	end
END

