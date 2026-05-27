-- =============================================
-- Author:		오종민
-- Create date: 2017.12.05
-- Description:	시험 접수자 접수상태 처리
-- =============================================
CREATE PROCEDURE P_ExamBoardRequest_시험접수_접수상태_저장(
	@접수일련번호		int			= 0
	, @시험일련번호		int			= 0
	, @등록사원코드		varchar(10)	= ''
	, @접수상태			varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	update	a
	set		접수상태		= @접수상태
	,		수정사원코드	= @등록사원코드
	,		수정일자		= getdate()
	from	사원_시험접수 as a
	where	접수일련번호	= @접수일련번호
	and		시험일련번호	= @시험일련번호
END
