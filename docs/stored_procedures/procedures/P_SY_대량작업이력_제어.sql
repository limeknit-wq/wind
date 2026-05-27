-- =============================================
-- Author:		손혜진
-- Create date: 2020.11.24
-- Description:	작업상황판 체크

-- EXEC P_작업현황_제어 '', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_SY_대량작업이력_제어]
@업무구분	VARCHAR(50) = ''
,@작업자	VARCHAR(20) = ''

AS
BEGIN
	
	SET NOCOUNT ON;

	declare @errMsg				varchar(500) = ''
			,@n작업사업단코드	varchar(10) = ''
			,@n작업사업단명		varchar(100) = ''
			,@n작업명			varchar(100) = ''
			;


	select	top 1 
			 @n작업사업단코드 = case when 업무부문 = '지급수수료' or 프로시져명 = 'P_Pay_증권번호별수수료집계' then  right(작업명칭,10) else '0000000005' end
			,@n작업명 = case when 프로시져명 = 'P_Pay_증권번호별수수료집계' then  '지급수수료' else 업무부문 end
	from	[dbo].[SY_대량작업이력] (nolock)	
	where	convert(varchar(8),시작일시,112) = convert(varchar(8),getdate(),112)
	and		작업완료여부 ='N'
	order by 시작일시
	
	select	@n작업사업단명 = 점포명
	from	점포마스터 (nolock)
	where	점포코드 = @n작업사업단코드
	
	if isnull(@n작업사업단명,'') <> ''
	begin
		set @errMsg = '현재 '+@n작업사업단명+'에서 '+@n작업명+' 작업중입니다. 작업완료 후 진행 바랍니다.'
		RAISERROR(@errMsg,16, 1, '', '', '')
		RETURN
	end


	SELECT 'Y' AS 작업완료

END
