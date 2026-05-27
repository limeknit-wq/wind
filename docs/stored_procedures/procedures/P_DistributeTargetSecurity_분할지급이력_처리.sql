
-- =============================================
-- Author:		오종민
-- Create date: 2016.04.18
-- Description:	분급대상 증권 등록 - 저장(분할지급이력)

-- =============================================
CREATE PROCEDURE [dbo].[P_DistributeTargetSecurity_분할지급이력_처리](
	@구분				varchar(2)	= 'i'
	, @보험사코드		varchar(10)	= ''
	, @증권번호			varchar(20)	= ''
	, @분급지급년월		varchar(6)	= ''
	, @점포코드			varchar(10)	= ''
	, @사원코드			varchar(10)	= ''
	, @업적년월			varchar(6)	= ''

	, @분급수수료총액	varchar(50)	= ''
	, @분급액			varchar(50)	= ''
	, @지급보류액		varchar(50)	= ''
	, @분할지급차감액	varchar(50)	= ''
	, @분할지급액		varchar(50)	= ''

	, @분할지급회차		int			= 0
	, @분할대상여부		varchar(1)	= ''
	, @차감지급완료여부	varchar(1)	= ''

	, @제외처리년월		varchar(6)	= ''
	, @제외처리사원코드	varchar(10)	= ''
	, @제외대상처리일자	varchar(8)	= ''
	, @제외처리사유		varchar(10)	= ''

	, @등록사원코드		varchar(10)	= ''
)
AS

BEGIN
	SET NOCOUNT ON;

	declare
		@n분급수수료총액	numeric(18, 0)
		, @n분급액			numeric(18, 0)
		, @n지급보류액		numeric(18, 0)
		, @n분할지급차감액	numeric(18, 0)
		, @n분할지급액		numeric(18, 0)
		, @nMsg				varchar(100)

	begin TRY
		IF @분급수수료총액	= '' SET @n분급수수료총액	= 0	ELSE SET @n분급수수료총액	= CONVERT(numeric(18, 0), @분급수수료총액)
		IF @분급액			= '' SET @n분급액			= 0 ELSE SET @n분급액			= CONVERT(numeric(18, 0), @분급액)
		IF @지급보류액		= '' SET @n지급보류액		= 0 ELSE SET @n지급보류액		= CONVERT(numeric(18, 0), @지급보류액)
		IF @분할지급차감액	= '' SET @n분할지급차감액	= 0 ELSE SET @n분할지급차감액	= CONVERT(numeric(18, 0), @분할지급차감액)
		IF @분할지급액		= '' SET @n분할지급액		= 0 ELSE SET @n분할지급액		= CONVERT(numeric(18, 0), @분할지급액)
	end TRY
	begin CATCH
	    SELECT @nMsg  = '숫자변환에 실패하였습니다.'
		Raiserror(@nMsg, 16, 1, '', '', '')
		RETURN
	end CATCH -- end of try~catch

	if @구분 = 'I' -- 분급지급 이력 저장 및 수정
	begin
		update	a
		set		CD_BRANCH			= @점포코드
				, NO_EMP			= @사원코드
				, ACCYYMM			= @업적년월
				, PREMIUM_TOTAL		= @n분급수수료총액
				, DIVIED_AMOUNT		= @n분급액
				, HOLD_AMOUNT		= @n지급보류액
				, BALANCE_AMOUNT	= @n분할지급차감액
				, PAY_AMOUNT		= @n분할지급액

				, PAY_TIMES			= @분할지급회차
				, YN_TARGET			= @분할대상여부
				, YN_FINISH			= @차감지급완료여부

				, EXP_YYMM			= @제외처리년월
				, EXP_NO_EMP		= @제외처리사원코드
				, EXP_REGDT			= @제외대상처리일자
				, EXP_REASON		= @제외처리사유

				, NO_MODIFY			= @등록사원코드
				, DT_MODIFY			= GETDATE()
		from	BR_DIVIEDPAY_HISTORY a
		where	ISRCORPCD			= @보험사코드
		and		CONTACTNO			= @증권번호
		and		PAY_YYMM			= @분급지급년월

		if @@ROWCOUNT = 0
		begin
			insert into BR_DIVIEDPAY_HISTORY(ISRCORPCD, CONTACTNO, PAY_YYMM, CD_BRANCH, NO_EMP
						, ACCYYMM, PREMIUM_TOTAL, DIVIED_AMOUNT, HOLD_AMOUNT, BALANCE_AMOUNT, PAY_AMOUNT
						, PAY_TIMES, YN_TARGET, YN_FINISH
						, EXP_YYMM, EXP_NO_EMP, EXP_REGDT, EXP_REASON
						, NO_REGIST, DT_REGIST, NO_MODIFY, DT_MODIFY)
			values(@보험사코드, @증권번호, @분급지급년월, @점포코드, @사원코드
						, @업적년월, @n분급수수료총액, @n분급액, @n지급보류액, @n분할지급차감액, @n분할지급액
						, @분할지급회차, @분할대상여부, @차감지급완료여부
						, @제외처리년월, @제외처리사원코드, @제외대상처리일자, @제외처리사유
						, @등록사원코드, GETDATE(), @등록사원코드, GETDATE())
		end
	end -- end of if @구분 = 'i'

	if @구분 = 'd' -- 분급지급 이력 개별삭제
	begin
		delete	a
		from	BR_DIVIEDPAY_HISTORY a
		where	ISRCORPCD	= @보험사코드
		and		CONTACTNO	= @증권번호
		and		PAY_YYMM	= @분급지급년월
	end -- end of if @구분 = 'd'

	if @구분 = 'ad' -- 분급지급 이력 전체삭제
	begin
		delete	a
		from	BR_DIVIEDPAY_HISTORY a
		where	ISRCORPCD	= @보험사코드
		and		CONTACTNO	= @증권번호
	end -- end of if @구분 = 'ad'
END

