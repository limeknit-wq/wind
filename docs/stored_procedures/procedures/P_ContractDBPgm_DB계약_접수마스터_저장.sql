 
-- =============================================
-- Author:		 
-- Create date: 2018.01.08
-- Description:	DB계약 접수마스터 처리
-- =============================================
create PROCEDURE [dbo].[P_ContractDBPgm_DB계약_접수마스터_저장](
	@구분			varchar(2)		= ''
	, @일련번호		int				= 0
	, @접수년월		varchar(6)		= ''
	, @접수회차		varchar(3)		= ''
    ,@업체코드      varchar(10) = ''
	, @DB계약명		varchar(80)		= ''
	, @신청시작일자	varchar(8)		= ''
	, @신청종료일자	varchar(8)		= ''
	, @비고			varchar(500)	= ''

	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 'i'
	begin
		update	a
		set		업체코드 = @업체코드
        ,       DB계약명		= @DB계약명
		,		신청시작일자	= @신청시작일자
		,		신청종료일자	= @신청종료일자
		,		비고			= @비고

		,		수정사원코드	= @등록사원코드
		,		수정일자		= getdate()
		from	DB계약_접수마스터 as a
		where	일련번호		= @일련번호
		and		접수년월		= @접수년월
		and		접수회차		= @접수회차

		if @@ROWCOUNT = 0
		begin
			insert into DB계약_접수마스터(접수년월, 접수회차, 업체코드, DB계약명, 신청시작일자, 신청종료일자, 비고, 등록사원코드, 수정사원코드)
			values (@접수년월, @접수회차, @업체코드, @DB계약명, @신청시작일자, @신청종료일자, @비고, @등록사원코드, @등록사원코드)
		end
	end -- end of if @구분 : i

	if @구분 = 'd'
	begin
		delete	a
		from	DB계약_접수마스터 as a
		where	일련번호		= @일련번호
		and		접수년월		= @접수년월
		and		접수회차		= @접수회차	
	end -- end of if @구분 : d
END
