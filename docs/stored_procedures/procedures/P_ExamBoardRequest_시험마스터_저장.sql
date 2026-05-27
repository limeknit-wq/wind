-- =============================================
-- Author:		오종민
-- Create date: 2017.12.04
-- Description:	시험마스터 저장 및 삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_ExamBoardRequest_시험마스터_저장](
	@구분			varchar(2)		= 'i'
	, @일련번호		int				= 0
	, @시험년월		varchar(6)		= ''
	, @시험명		varchar(80)		= ''
	, @점포코드     varchar(10)      = ''
	, @접수보험사	varchar(10)		= ''
	, @시험일자		varchar(8)		= ''
	, @신청시작일자	varchar(8)		= ''
	, @신청종료일자	varchar(8)		= ''
	, @정원			varchar(5)		= ''
	, @비고			varchar(500)	= ''
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 'i'
	begin
		update	a
		set		시험명			= @시험명
		,		접수보험사		= @접수보험사
		,		시험일자		= @시험일자
		,		신청시작일자	= @신청시작일자
		,		신청종료일자	= @신청종료일자
		,       점포코드        = @점포코드 
		,		정원			= @정원
		,		비고			= @비고
		,		수정사원코드	= @등록사원코드
		,		수정일자		= getdate()
		from	사원_시험마스터 as a
		where	일련번호		= @일련번호
		and		시험년월		= @시험년월
	--	and     점포코드        = @점포코드

		if @@ROWCOUNT = 0
		begin
			insert into 사원_시험마스터(시험년월, 시험명, 점포코드, 접수보험사,  시험일자, 신청시작일자, 신청종료일자, 정원, 비고, 등록사원코드, 수정사원코드)
			values (@시험년월, @시험명, @점포코드, @접수보험사, @시험일자, @신청시작일자, @신청종료일자, @정원, @비고, @등록사원코드, @등록사원코드)
		end
	end -- end of if @구분 : i

	if @구분 = 'd'
	begin
		delete	a
		from	사원_시험마스터 as a
		where	일련번호	= @일련번호
		and		시험년월	= @시험년월
	end -- end of if @구분 : d
END


 