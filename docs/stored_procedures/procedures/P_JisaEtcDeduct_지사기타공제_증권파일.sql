-- =============================================
-- Author:		오종민
-- Create date: 2016.03.29
-- Description:	지사공제_기타공제1_증권파일 저장, 삭제

-- select * from 지사공제_기타공제1_증권파일
-- exec P_JisaEtcDeduct_InsuredFile_지사기타공제_증권파일 'i', '20160328', '0000000212', '0000000259', '120006', '1', 'A상품 * 10개', '100000', '비고', '120006'
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaEtcDeduct_지사기타공제_증권파일](
	@구분			varchar(2) = 'i'
	, @업적년월     varchar(6) = ''
	, @신청일자		varchar(8) = ''
	, @지사			varchar(10) = ''
	, @지점			varchar(10) = ''
	, @구매사원코드	varchar(10) = ''
	, @일련번호		bigint = 0
	, @적요			varchar(100) = ''
	, @적립금사용액	varchar(50) = ''
	, @비고			varchar(300) = ''
	, @등록사원코드	varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n적립금사용액	numeric(18, 0)
		, @nMsg			varchar(100)

	begin try
		if @적립금사용액 = '' set @n적립금사용액 = 0 else set @n적립금사용액 = convert(numeric(18, 0), @적립금사용액)
	end try
	begin catch
	    select @nMsg  = '숫자 변환에 실패하였습니다.'
		raiserror(@nMsg, 16, 1, '', '', '')
		return
	end catch -- end of try~catch

	if @구분 = 'i'
	begin
		update	a
		set		적요 = @적요
				, 적립금사용액	= @n적립금사용액
				, 비고			= @비고
				, 수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	지사공제_기타공제1_증권파일 a
		where	업적년월        = @업적년월 
		and     신청일자		= @신청일자
		and		지사			= @지사
		and		지점			= @지점
		and		구매사원코드	= @구매사원코드
		and		일련번호		= @일련번호

		if @@ROWCOUNT = 0
		begin
			insert into 지사공제_기타공제1_증권파일(
				업적년월, 신청일자, 지사, 지점, 구매사원코드, 적요, 적립금사용액, 비고, 등록사원코드, 수정사원코드
			) values (
				@업적년월, @신청일자, @지사, @지점, @구매사원코드, @적요, @n적립금사용액, @비고, @등록사원코드, @등록사원코드
			)
		end
	end -- end of if @구분 = 'i'

	if @구분 = 'd'
	begin
		delete	a
		from	지사공제_기타공제1_증권파일 a
		where   업적년월 = @업적년월 
		and 	신청일자		= @신청일자
		and		지사			= @지사
		and		지점			= @지점
		and		구매사원코드	= @구매사원코드
		and		일련번호		= @일련번호
	end -- end of if @구분 = 'd'
END

