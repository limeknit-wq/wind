
-- =============================================
-- Author:		오종민
-- Create date: 2016.04.18
-- Description:	분급대상 증권 등록 - 저장(환수대상)

-- =============================================
CREATE PROCEDURE [dbo].[P_DistributeTargetSecurity_환수대상_처리](
	@구분				varchar(2)	= 'i'
	, @보험사코드		varchar(10)	= ''
	, @증권번호			varchar(20)	= ''
	, @환수처리분급년월	varchar(6)	= ''
	, @점포코드			varchar(10)	= ''
	, @사원코드			varchar(10)	= ''
	, @사원명			varchar(30)	= ''
	, @계약일자			varchar(8)	= ''
	, @보종코드			varchar(10)	= ''
	, @납입방법			varchar(10)	= ''

	, @월보험료			varchar(50)	= ''
	, @환산보험료		varchar(50)	= ''
	, @환산총수수료		varchar(50)	= ''

	, @등록사원코드		varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n월보험료			numeric(18, 0)
		, @n환산보험료		numeric(18, 0)
		, @n환산총수수료	numeric(18, 0)
		, @nMsg				varchar(100)

	begin TRY
		IF @월보험료		= '' SET @n월보험료		= 0	ELSE SET @n월보험료		= CONVERT(numeric(18, 0), @월보험료)
		IF @환산보험료		= '' SET @n환산보험료	= 0 ELSE SET @n환산보험료	= CONVERT(numeric(18, 0), @환산보험료)
		IF @환산총수수료	= '' SET @n환산총수수료	= 0 ELSE SET @n환산총수수료	= CONVERT(numeric(18, 0), @환산총수수료)
	end TRY
	begin CATCH
	    SELECT @nMsg  = '숫자변환에 실패하였습니다.'
		Raiserror(@nMsg, 16, 1, '', '', '')
		RETURN
	end CATCH -- end of try~catch

	if @구분 = 'i' -- 환수대상 저장 및 수정
	begin
		update	a
		set		RTN_YYMM		= @환수처리분급년월
				, CD_BRANCH		= @점포코드
				, NO_EMP		= @사원코드
				, NM_KORNAME	= @사원명
				, CONTACTDT		= @계약일자
				, BOJONG_CODE	= @보종코드
				, PAIDMETHOD	= @납입방법
				, INSURANCEFEE	= @n월보험료
				, CONVERTFEE	= @n환산보험료
				, RETURN_TOTAL	= @n환산총수수료
				, NO_MODIFY		= @등록사원코드
				, DT_MODIFY		= GETDATE()
		from	BR_DIVIEDRETURN_TARGET_ROWDATA a
		where	ISRCORPCD = @보험사코드
		and		CONTACTNO = @증권번호

		if @@ROWCOUNT = 0
		begin
			insert into BR_DIVIEDRETURN_TARGET_ROWDATA(
						ISRCORPCD, CONTACTNO, RTN_YYMM, CD_BRANCH, NO_EMP, NM_KORNAME
						, CONTACTDT, BOJONG_CODE, PAIDMETHOD, INSURANCEFEE, CONVERTFEE, RETURN_TOTAL
						, NO_REGIST, DT_REGIST, NO_MODIFY, DT_MODIFY)
			values(@보험사코드, @증권번호, @환수처리분급년월, @점포코드, @사원코드, @사원명
						, @계약일자, @보종코드, @납입방법, @n월보험료, @n환산보험료, @n환산총수수료
						, @등록사원코드, GETDATE(), @등록사원코드, GETDATE())
		end
	end -- end of if @구분 = 'i'

	if @구분 = 'd' -- 환수대상 개별 삭제
	begin
		delete	a
		from	BR_DIVIEDRETURN_TARGET_ROWDATA a
		where	ISRCORPCD = @보험사코드
		and		CONTACTNO = @증권번호
	end -- end of if @구분 = 'd'
END
