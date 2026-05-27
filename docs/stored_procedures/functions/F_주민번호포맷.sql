-- Type: SQL_SCALAR_FUNCTION

-- =============================================
-- Author: 김정기
-- Create date: 2019.04.26
-- Description:	전화번호포맷*표시

-- select dbo.f_주민번호포맷('9102061043113','N')
-- select dbo.f_주민번호포맷('9102061043113','Y')

-- =============================================
CREATE FUNCTION [DBO].[F_주민번호포맷]
(
	@주민번호	VARCHAR(13)
	,@숨김여부	VARCHAR(1)
)
RETURNS VARCHAR(20)
AS
BEGIN

	DECLARE 
		 @LENNO		int = 0
		,@ResultVar	VARCHAR(20) = '';

	set @LENNO = LEN(@주민번호);

	if @숨김여부 = 'Y'
	begin
		select	@ResultVar = 
							case when @LENNO = 6 then LEFT(@주민번호,6)+'-*******'
								 when @LENNO = 10 then left(@주민번호,3)+'-'+SUBSTRING(@주민번호,4,2)+'-'+right(@주민번호,5)
								 else LEFT(@주민번호,6)+'-'+SUBSTRING(@주민번호,7,1)+'*******'
								 end;
	end else
	begin
		select	@ResultVar = LEFT(@주민번호,6)+'-'+RIGHT(@주민번호,7)
								 
	end
		-- Return the result of the function
	RETURN @ResultVar

END

