-- =============================================
-- Author:		오종민
-- Create date: 2016.03.21
-- Description:	계약_배서관리 조회, 저장 및 삭제 처리

-- select * from 계약_배서관리
-- exec P_ContractReg_p01_계약_배서관리 'i', 'ISR101', '215127000254', NULL, '02', '20160323', 10000, 122420, 112420, 0, 187632, 187632, NULL, '120006'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractReg_p01_계약_배서관리](
	@구분				varchar(2) = 'i'
	, @보험사코드		varchar(10) = ''
	, @증권번호			varchar(20) = ''
	, @일련번호			varchar(50) = ''
	, @배서구분			varchar(100) = ''
	, @배서일자			varchar(10) = ''
	, @수정보험료		varchar(50) = ''
	, @차이보험료		varchar(50) = ''
	, @이전보험료		varchar(50) = ''
	, @수정환산			varchar(50) = ''
	, @차이환산			varchar(50) = ''
	, @이전환산			varchar(50) = ''
	, @비고				varchar(100) = ''
	, @등록사원코드		varchar(10) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	declare
		@n일련번호		numeric(18, 0)
		, @n수정보험료	numeric(13, 0)
		, @n차이보험료	numeric(13, 0)
		, @n이전보험료	numeric(13, 0)
		, @n수정환산	numeric(13, 0)
		, @n차이환산	numeric(13, 0)
		, @n이전환산	numeric(13, 0)
		, @nMsg			varchar(100)

	begin try
		if @일련번호	= '' set @n일련번호		= 0 else set @n일련번호		= convert(numeric(18, 0), @일련번호)
		if @수정보험료	= '' set @n수정보험료	= 0	else set @n수정보험료	= convert(numeric(13, 0), @수정보험료)
		if @차이보험료	= '' set @n차이보험료	= 0	else set @n차이보험료	= convert(numeric(13, 0), @차이보험료)
		if @이전보험료	= '' set @n이전보험료	= 0	else set @n이전보험료	= convert(numeric(13, 0), @이전보험료)
		if @수정환산	= '' set @n수정환산		= 0 else set @n수정환산		= convert(numeric(13, 0), @수정환산)
		if @차이환산	= '' set @n차이환산		= 0 else set @n차이환산		= convert(numeric(13, 0), @차이환산)
		if @이전환산	= '' set @n이전환산		= 0 else set @n이전환산		= convert(numeric(13, 0), @이전환산)
	end try
	begin catch
	    select @nMsg  = '숫자 변환에 실패하였습니다.'
		raiserror(@nMsg, 16, 1, '', '', '')
		return
	end catch -- end of try~catch

	if @구분 = 'i'
	begin
		if (@n일련번호 > 0) and not exists(select 'x' from 계약_배서관리 where 일련번호 > @n일련번호)
		begin
			update	a
			set		수정보험료		= @n수정보험료
					, 차이보험료	= @n차이보험료
					, 이전보험료	= @n이전보험료
					, 수정환산		= @n수정환산
					, 차이환산		= @n차이환산
					, 이전환산		= @n이전환산
					, 비고			= @비고
					, 수정사원코드	= @등록사원코드
					, 수정일자		= getdate()
			from	계약_배서관리 a
			where	보험사코드		= @보험사코드
			and		증권번호		= @증권번호
			and		일련번호		= @n일련번호

			update	a
			set		배서구분		= case when isnull(@배서구분, '')	= 0 then 배서구분	else @배서구분		end
					, 실보험료		= case when isnull(@n차이보험료, 0) = 0 then 실보험료	else @n차이보험료	end
					, 총환산P		= case when isnull(@n차이환산, 0)	= 0 then 총환산P	else @n차이환산		end
			from	계약마스터 a
			where	보험사코드		= @보험사코드
			and		증권번호		= @증권번호
		end

		if (@n일련번호 = 0 and @@ROWCOUNT = 0)
		begin
			insert into 계약_배서관리(보험사코드, 증권번호, 배서구분, 배서일자, 수정보험료, 차이보험료, 이전보험료, 수정환산, 차이환산, 이전환산, 비고, 등록사원코드, 수정사원코드)
			select	@보험사코드, @증권번호, @배서구분, @배서일자, @n수정보험료, @n차이보험료, @n이전보험료, @n수정환산, @n차이환산, @n이전환산, @비고, @등록사원코드, @등록사원코드

			update	a
			set		배서구분	= case when isnull(@배서구분, '')	= 0 then 배서구분	else @배서구분		end
					, 실보험료	= case when isnull(@n차이보험료, 0)	= 0 then 실보험료	else @n차이보험료	end
					, 총환산P	= case when isnull(@n차이환산, 0)	= 0 then 총환산P	else @n차이환산		end
			from	계약마스터 a
			where	보험사코드	= @보험사코드
			and		증권번호	= @증권번호
		end
	end -- end of if @구분 = 'i'

	if @구분 = 'd'
	begin
		if not exists(select 'X' from 계약_배서관리 where 일련번호 > @n일련번호 and 보험사코드 = @보험사코드 and 증권번호 = @증권번호)
		begin
			-- 이전상태로 변경
			update	a
			set		배서구분	= (select 배서구분		from 계약_배서관리 where 일련번호 = @n일련번호)
					, 실보험료	= (select 이전보험료	from 계약_배서관리 where 일련번호 = @n일련번호)
					, 총환산P	= (select 이전환산		from 계약_배서관리 where 일련번호 = @n일련번호)
			from	계약마스터 a
			where	보험사코드	= @보험사코드
			and		증권번호	= @증권번호

			delete	a
			from	계약_배서관리 a
			where	일련번호 = @n일련번호
		end
	end -- end of if @구분 = 'd'

	if @구분 = 's'
	begin
		select	a.보험사코드, a.증권번호, a.일련번호, a.배서구분, a.배서일자
				, a.수정보험료, a.차이보험료, a.이전보험료, a.수정환산, a.차이환산, a.이전환산, a.비고
				, a.등록사원코드, a.수정사원코드
				, (select 사원명 from 사원마스터(nolock) where 사원코드 = a.등록사원코드) as 등록사원명
				, (select 사원명 from 사원마스터(nolock) where 사원코드 = a.수정사원코드) as 수정사원명
				, a.등록일자, a.수정일자
		from	계약_배서관리 (nolock) as a
		where	a.보험사코드	= @보험사코드
		and		a.증권번호		= @증권번호
		order by 일련번호 desc			
	end -- end of if @구분 = 's'
END

