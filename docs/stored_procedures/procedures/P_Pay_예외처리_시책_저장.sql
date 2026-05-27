-- =============================================
-- Author:		오종민
-- Create date: 2017.11.16
-- Description:	Pay_예외처리_시책 저장 및 삭제
-- =============================================
CREATE PROCEDURE P_Pay_예외처리_시책_저장(
	@구분				varchar(2)		= 'i'
	, @업적년월			varchar(6)		= ''
	, @일련번호			numeric(18, 0)	= 0
	, @등록사원코드		varchar(10)		= ''

	, @사원코드			varchar(10)		= ''
	, @현금시책			numeric(18, 0)	= 0
	, @유사수당			numeric(18, 0)	= 0
	, @합계				numeric(18, 0)	= 0
	, @소득세			numeric(18, 0)	= 0
	, @주민세			numeric(18, 0)	= 0
	, @세후지급공제		numeric(18, 0)	= 0
	, @실지급액			numeric(18, 0)	= 0
	, @비고				varchar(300)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 'i'
	begin
		update	a
		set		사원코드		= @사원코드
		,		현금시책		= @현금시책
		,		유사수당		= @유사수당
		,		합계			= @합계
		,		소득세			= @소득세
		,		주민세			= @주민세
		,		세후지급공제	= @세후지급공제
		,		실지급액		= @실지급액
		,		비고			= @비고
		,		수정사원코드	= @등록사원코드
		,		수정일자		= getdate()
		from	Pay_예외처리_시책 as a
		where	업적년월		= @업적년월
		and		일련번호		= @일련번호

		if @@ROWCOUNT = 0
		begin
			insert into Pay_예외처리_시책(업적년월, 사원코드, 현금시책, 유사수당, 합계, 소득세, 주민세, 세후지급공제, 실지급액, 비고, 등록사원코드, 수정사원코드)
			values (@업적년월, @사원코드, @현금시책, @유사수당, @합계, @소득세, @주민세, @세후지급공제, @실지급액, @비고, @등록사원코드, @등록사원코드)
		end
	end

	if @구분 = 'd'
	begin
		delete	a
		from	Pay_예외처리_시책 as a
		where	업적년월	= @업적년월
		and		일련번호	= @일련번호
	end

	if @구분 = 'ad'
	begin
		delete	a
		from	Pay_예외처리_시책 as a
		where	업적년월		= @업적년월
		and		수정사원코드	= @등록사원코드
	end
END
