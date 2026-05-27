-- =============================================
-- Author:		오종민
-- Create date: 2016.03.29
-- Description:	지사공제_기타공제1_화재보험 저장, 삭제

-- select * from 지사공제_기타공제1_화재보험
-- exec P_JisaEtcDeduct_FireInsurance_지사기타공제_화재보험 'i', '20160328', '0000000212', '0000000259', '120006', '1', '12345678', '100000', '비고', '120006'
 
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaEtcDeduct_지사기타공제_화재보험](
	  @구분			varchar(2) = 'i'
	, @업적년월     varchar(6) = ''
	, @신청일자		varchar(8) = ''
	, @지사			varchar(10) = ''
	, @지점			varchar(10) = ''
	, @지점장코드	varchar(10) = ''
	, @일련번호		bigint = 0
	, @증권번호		varchar(50) = ''
	, @보험료공제액	varchar(50) = ''
	, @비고			varchar(300) = ''
	, @등록사원코드	varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n보험료공제액	numeric(18, 0)
		, @nMsg			varchar(100)

	begin try
		if @보험료공제액 = '' set @n보험료공제액 = 0 else set @n보험료공제액 = convert(numeric(18, 0), @보험료공제액)
	end try
	begin catch
	    select @nMsg  = '숫자 변환에 실패하였습니다.'
		raiserror(@nMsg, 16, 1, '', '', '')
		return
	end catch -- end of try~catch

	if @구분 = 'i'
	begin
		update	a
		set		  지사 = @지사
		        , 지점 = @지점
				, 지점장코드 = @지점장코드
		        , 증권번호 = @증권번호
				, 보험료공제액	= @n보험료공제액
				, 비고			= @비고
				, 수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	지사공제_기타공제1_화재보험 a
		where	--신청일자		= @신청일자
		--and		지사			= @지사
		--and		지점			= @지점
		--and		지점장코드		= @지점장코드
		 		일련번호		= @일련번호

		if @@ROWCOUNT = 0
		begin
			insert into 지사공제_기타공제1_화재보험(
				업적년월, 신청일자, 지사, 지점, 지점장코드, 증권번호, 보험료공제액, 비고, 등록사원코드, 수정사원코드
			) values (
				@업적년월, @신청일자, @지사, @지점, @지점장코드, @증권번호, @n보험료공제액, @비고, @등록사원코드, @등록사원코드
			)
		end
	end -- end of if @구분 = 'i'

 if @구분 = 'd'
	begin
		delete	a
		from	지사공제_기타공제1_화재보험 a
		where	업적년월        = @업적년월
		and     신청일자		= @신청일자
		and		지사			= @지사
		and		지점			= @지점
		and		지점장코드		= @지점장코드
		and		일련번호		= @일련번호
	end -- end of if @구분 = 'd'

 if @구분 = 'dd'  -- 전체 일괄삭제.
	begin
	 
		delete	a
		from	지사공제_기타공제1_화재보험 a
		where	업적년월        = @업적년월
		--and     신청일자		= @신청일자
		--and		지사			= @지사
		--and		지점			= @지점
		--and		지점장코드		= @지점장코드
		--and		일련번호		= @일련번호
	end -- end of if @구분 = 'd'
END

