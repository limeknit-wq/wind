-- =============================================
-- Author:		 
-- Create date: 2018.01.10
-- Description:	DB계약 접수상세 일괄처리
-- =============================================
create PROCEDURE [dbo].[P_ContractDBPgm_DB계약_접수상세_일괄저장](
	@DB접수일련번호		int			= 0
	, @배분상태			varchar(2)	= ''
	, @등록사원코드		varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	update	a
	set		배분상태		= @배분상태
	,		수정사원코드	= @등록사원코드
	,		수정일자		= getdate()
	from	DB계약_접수상세 as a
	where	DB접수일련번호	= @DB접수일련번호
END