-- Type: SQL_SCALAR_FUNCTION
-- =============================================
-- Author:		오종민
-- Create date: 2016.08.04
-- Description:	기준일자 마지막 날짜구하기
-- =============================================
CREATE FUNCTION [dbo].[F_기준일자_마지막일]
(
	@기준일자	varchar(8)
)
RETURNS varchar(8)
AS
BEGIN
	declare
		@n기준일자_1일후		varchar(8)
		, @n기준일자_마지막일	varchar(8)

	select @n기준일자_1일후		= substring(convert(varchar(8), dateadd(m, 1, convert(smalldatetime, @기준일자, 120)), 112), 1, 6) + '01'
	select @n기준일자_마지막일	= substring(convert(varchar(8), dateadd(d, -1, convert(smalldatetime, @n기준일자_1일후, 120)), 112), 1, 8)

	return @n기준일자_마지막일
END

