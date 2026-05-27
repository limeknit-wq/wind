-- Type: SQL_SCALAR_FUNCTION

-- =============================================
-- Author: 김정기
-- Create date: 2019.06.24
-- Description:	

-- select dbo.F_본인이하사원수_함수('000373','0000000512')
-- select dbo.F_본인이하사원수_함수('000371','0000000467')
-- select dbo.F_본인이하사원수_함수('000016','0000000477')


-- =============================================
CREATE FUNCTION [dbo].[F_본인이하사원수_함수]
(
	@사원코드		VARCHAR(10)
	,@직상점포코드	VARCHAR(10)
)
RETURNS VARCHAR(20)
AS
BEGIN

	DECLARE 
		@ResultVar	VARCHAR(20) = '';

	select	@ResultVar = 	COUNT(*)
							FROM	사원마스터V AS A
							WHERE	사원코드 <> @사원코드
							AND		직상점포코드 = @직상점포코드
							AND		재직구분 = '001' -- 위촉인사람
							AND		권한코드 NOT IN ('00009','00021','00023') -- EP, MP, 멘토
							
								 
	-- Return the result of the function
	RETURN @ResultVar

END

