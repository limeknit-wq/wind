-- =============================================
-- Author:		오종민
-- Create date: 2017.10.27
-- Description:	보류자관리 - 저장, 수정 및 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_PayDeferManage_보류자관리_저장](
	@구분			varchar(2)		= ''
	, @일련번호     int             = 0
	, @사원코드		varchar(10)		= ''
	, @보류구분		varchar(2)		= ''
	, @보류시작일	varchar(8)		= ''
	, @보류종료일	varchar(8)		= ''
	, @보류여부		varchar(1)		= ''
	, @보류사유		varchar(500)	= ''
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 'i'
	begin
		update	a
		set		보류시작일	= @보류시작일
		,		보류종료일	= @보류종료일
		--,		보류여부	= @보류여부
		,		보류사유	= @보류사유
		from	Pay_보류자관리 a 
		where   일련번호 = @일련번호 	
		and     사원코드 = @사원코드
		and		보류구분 = @보류구분

		if @@ROWCOUNT = 0
		begin
			insert into Pay_보류자관리(사원코드, 보류구분, 보류시작일, 보류종료일, 보류여부, 보류사유, 등록사원코드, 수정사원코드)
			values (@사원코드, @보류구분, @보류시작일, @보류종료일, 'T', @보류사유, @등록사원코드, @등록사원코드)
		end -- end of if @@ROWCOUNT : 0
	end -- end of if @구분 : 'i'

	if @구분 = 'd'
	begin
		delete	a
		from	Pay_보류자관리 as a
		where	일련번호    = @일련번호 
		and     사원코드	= @사원코드
		and		보류구분	= @보류구분
	end -- end of if @구분 : 'd'
END
