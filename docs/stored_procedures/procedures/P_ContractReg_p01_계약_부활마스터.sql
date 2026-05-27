-- =============================================
-- Author:		오종민
-- Create date: 2016.02.25
-- Description:	계약_부활마스터 조회, 저장 및 삭제 처리

-- sp_help 계약_부활마스터
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractReg_p01_계약_부활마스터](
	@구분				varchar(2) = 'i'
	, @보험사코드		varchar(10) = ''
	, @증권번호			varchar(20) = ''
	, @일련번호			varchar(50) = ''
	, @부활일자			varchar(10) = ''
	, @부활보험료		varchar(50) = ''
	, @부활수수료		varchar(50) = ''
	, @부활사원코드		varchar(10) = ''
	, @부활기관코드		varchar(50) = ''
	, @등록사원코드		varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n일련번호		numeric(18, 0)
		, @n부활보험료	numeric(18, 0)
		, @n부활수수료	numeric(18, 0)
		, @nMsg			varchar(100)

	begin try
		if @일련번호	= '' set @n일련번호		= 0 else set @n일련번호		= convert(numeric(18, 0), @일련번호)
		if @부활보험료	= '' set @n부활보험료	= 0 else set @n부활보험료	= convert(numeric(13, 0), @부활보험료)
		if @부활수수료	= '' set @n부활수수료	= 0 else set @n부활수수료	= convert(numeric(13, 0), @부활수수료)
	end try
	begin catch
	    select @nMsg  = '숫자 변환에 실패하였습니다.'
		raiserror(@nMsg, 16, 1, '', '', '')
		return
	end catch -- end of try~catch

    if @구분 = 'i'
	begin
		if (@n일련번호 > 0) and not exists(select 'x' from 계약_부활마스터 where 일련번호 > @n일련번호)
		begin
			update	a
			set		부활일자		= @부활일자
					, 부활보험료	= @n부활보험료
					, 부활수수료	= @n부활수수료
					, 부활사원코드	= @부활사원코드
					, 부활기관코드	= @부활기관코드
					, 수정사원코드	= @등록사원코드
					, 수정일자		= getdate()
			from	계약_부활마스터 a
			where	보험사코드		= @보험사코드
			and		증권번호		= @증권번호
			and		일련번호		= @n일련번호

			update	a
			set		부활일자		= case when isnull(@부활일자, '')	= ''	then 부활일자	else @부활일자		end
					, 부활보험료	= case when isnull(@n부활보험료, 0)	= 0		then 부활보험료	else @n부활보험료	end
			from	계약마스터 a
			where	보험사코드		= @보험사코드
			and		증권번호		= @증권번호
		end

		if (@n일련번호 = 0 and @@ROWCOUNT = 0)
		begin
			insert into 계약_부활마스터(보험사코드, 증권번호, 부활일자, 부활보험료, 부활수수료, 부활사원코드, 부활기관코드, 등록사원코드, 수정사원코드)
			select	@보험사코드, @증권번호, @부활일자, @n부활보험료, @n부활수수료, @부활사원코드, @부활기관코드, @등록사원코드, @등록사원코드

			update	a
			set		부활일자		= case when isnull(@부활일자, '')	= ''	then 부활일자	else @부활일자		end
					, 부활보험료	= case when isnull(@n부활보험료, 0)	= 0		then 부활보험료	else @n부활보험료	end
			from	계약마스터 a
			where	보험사코드		= @보험사코드
			and		증권번호		= @증권번호
		end
	end -- end of if @구분 = 'i'

	if @구분 = 'd'
	begin
		if not exists(select 'X' from 계약_부활마스터 where 일련번호 > @n일련번호 and 보험사코드 = @보험사코드 and 증권번호 = @증권번호)
		begin
			-- 이전상태로 변경
			update	a
			set		부활일자		= (select 부활일자		from 계약_부활마스터 where 일련번호 = @n일련번호)
					, 부활보험료	= (select 부활보험료	from 계약_부활마스터 where 일련번호 = @n일련번호)
			from	계약마스터 a
			where	보험사코드		= @보험사코드
			and		증권번호		= @증권번호

			delete	a
			from	계약_부활마스터 a
			where	일련번호 = @n일련번호
		end
	end -- end of if @구분 = 'd'

	if @구분 = 's'
	begin
		select	a.보험사코드, a.증권번호, a.일련번호, a.부활일자, a.부활보험료, a.부활수수료
				, a.부활사원코드, a.부활기관코드
				, (select 사원명 from 사원마스터(nolock) where 사원코드 = a.부활사원코드) as 부활사원명
				, a.등록사원코드, a.수정사원코드
				, (select 사원명 from 사원마스터(nolock) where 사원코드 = a.등록사원코드) as 등록사원명
				, (select 사원명 from 사원마스터(nolock) where 사원코드 = a.수정사원코드) as 수정사원명
				, a.등록일자, a.수정일자
		from	계약_부활마스터 (nolock) a
		where	a.보험사코드	= @보험사코드
		and		a.증권번호		= @증권번호
		order by 일련번호 desc	
	end -- end of if @구분 = 's'
END

