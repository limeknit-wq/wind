-- =============================================
-- Author:		오종민
-- Create date: 2016.03.24
-- Description:	계약_추가납입 조회, 저장 및 삭제 처리

-- select * from 계약_추가납입
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractReg_p01_계약_추가납입](
	@구분			varchar(2) = 'i'
	, @보험사코드	varchar(10) = ''
	, @증권번호		varchar(20) = ''
	, @일련번호		varchar(50) = ''
	, @납입구분		varchar(100) = ''
	, @납입일자		varchar(10) = ''
	, @보험료		varchar(50) = ''
	, @환산보험료	varchar(50) = ''
	, @비고			varchar(100) = ''
	, @등록사원코드	varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n일련번호			numeric(18, 0)
		, @n보험료			numeric(13, 0)
		, @n환산보험료		numeric(13, 0)
		, @n추가납입합계	numeric(13, 0)
		, @nMsg				varchar(100)

	begin try
		if @일련번호	= '' set @n일련번호		= 0 else set @n일련번호		= convert(numeric(18, 0), @일련번호)
		if @보험료		= '' set @n보험료		= 0	else set @n보험료		= convert(numeric(13, 0), @보험료)
		if @환산보험료	= '' set @n환산보험료	= 0	else set @n환산보험료	= convert(numeric(13, 0), @환산보험료)
	end try
	begin catch
	    select @nMsg  = '숫자 변환에 실패하였습니다.'
		raiserror(@nMsg, 16, 1, '', '', '')
		return
	end catch -- end of try~catch

	if @구분 = 'i'
	begin
		update	a
		set		납입구분		= @납입구분
				, 납입일자		= @납입일자
				, 보험료		= @n보험료
				, 환산보험료	= @n환산보험료
				, 비고			= @비고
				, 수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	계약_추가납입 a
		where	보험사코드		= @보험사코드
		and		증권번호		= @증권번호
		and		일련번호		= @n일련번호

		if @@ROWCOUNT = 0
		begin
			insert into 계약_추가납입(보험사코드, 증권번호, 납입구분, 납입일자, 보험료, 환산보험료, 비고, 등록사원코드, 수정사원코드)
			select	@보험사코드, @증권번호, @납입구분, @납입일자, @n보험료, @n환산보험료, @비고, @등록사원코드, @등록사원코드
		end
	end -- end of if @구분 = 'i'

	if @구분 = 'd'
	begin
		delete	a
		from	계약_추가납입 a
		where	보험사코드	= @보험사코드
		and		증권번호	= @증권번호
		and		일련번호	= @n일련번호
	end -- end of if @구분 = 'd'

	if @구분 in ('i', 'd')
	begin
		-- 납입보험료 합산한 납입금액을 계약마스터의 추가납입합계 데이터 Update
		select	@n추가납입합계	= sum(보험료)
		from	계약_추가납입
		where	보험사코드		= @보험사코드
		and		증권번호		= @증권번호

		update	a
		set		추가납입합계	= @n추가납입합계
		from	계약마스터 a
		where	보험사코드		= @보험사코드
		and		증권번호		= @증권번호
	end -- end of if @구분 in ('i', 'd')

	if @구분 = 's'
	begin
		select	a.보험사코드, a.증권번호, a.일련번호, a.납입일자, a.납입구분, a.보험료, a.환산보험료, a.비고
				, a.등록사원코드, a.수정사원코드
				, (select 사원명 from 사원마스터(nolock) where 사원코드 = a.등록사원코드) as 등록사원명
				, (select 사원명 from 사원마스터(nolock) where 사원코드 = a.수정사원코드) as 수정사원명
				, a.등록일자, a.수정일자
		from	계약_추가납입 (nolock) a
		where	a.보험사코드 = @보험사코드
		and		a.증권번호 = @증권번호
		order by 일련번호 desc
	end -- end of @구분 = 's'
END

