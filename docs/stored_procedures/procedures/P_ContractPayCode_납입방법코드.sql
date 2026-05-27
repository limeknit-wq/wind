-- =============================================
-- Author:		오종민
-- Create date: 2016.04.29
-- Description:	계약_납입방법코드관리 조회, 저장 및 수정, 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractPayCode_납입방법코드](
	@구분			varchar(2)		= 's'
	, @보험사코드	varchar(10)		= ''
	, @납입방법코드	varchar(10)		= ''
	, @납입방법명칭	varchar(50)		= ''
	, @비고			varchar(200)	= ''
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 's'
	begin
		select	보험사코드, (select NM_CODE from SY_HRCODE (nolock) where CL_CODE = 'IS01' and cd_code = a.보험사코드) as 보험사명
				, 납입방법코드, 납입방법명칭, 비고
		from	계약_납입방법코드관리 a
		where	보험사코드 = @보험사코드
	end -- end of if @구분 = 's'

	if @구분 = 'i'
	begin
		update	a
		set		납입방법명칭	= @납입방법명칭
				, 수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	계약_납입방법코드관리 a
		where	보험사코드		= @보험사코드
		and		납입방법코드	= @납입방법코드

		if @@ROWCOUNT = 0
		begin
			insert into 계약_납입방법코드관리(보험사코드, 납입방법코드, 납입방법명칭, 비고, 등록사원코드)
			values(@보험사코드, @납입방법코드, @납입방법명칭, @비고, @등록사원코드)
		end
	end -- end of if @구분 = 'i'

	if @구분 = 'd'
	begin
		delete	a
		from	계약_납입방법코드관리 a
		where	보험사코드		= @보험사코드
		and		납입방법코드	= @납입방법코드
	end -- end of if @구분 = 'd'
END

