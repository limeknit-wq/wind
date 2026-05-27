-- Type: SQL_SCALAR_FUNCTION
-- =============================================
-- Author:		오종민
-- Create date: 2016.08.04
-- Description:	비율 조회
-- =============================================
CREATE FUNCTION [dbo].[F_비율_조회]
(
	@기준분자값		bigint
	, @기준분모값	bigint
)
RETURNS REAL
AS
BEGIN
	declare
		@n실번호1	real
		, @n실번호2	real
		, @n결과값	real

	select @n실번호1 = isnull(@기준분자값, 0) - isnull(@기준분모값, 0)
	select @n실번호2 = isnull(@기준분모값, 0)

	if @n실번호2 = 0
		if @n실번호1 = 0
			select @n결과값 = 0
		else
			select @n결과값 = @n실번호1 / case when @n실번호2 = 0 then abs(@n실번호1) else @n실번호2 end
	else
		select @n결과값 = @n실번호1 / @n실번호2

	return @n결과값
END

