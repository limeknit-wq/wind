-- =============================================
-- Author:		오종민
-- Create date: 2016.09.05
-- Description:	보유계약 항목 반영 여부 - 조회 및 저장

-- exec P_ContractUpload_계약_보유계약업로드반영여부 's', '보유계약(선택)', '장기'
-- select * from 계약_보유계약업로드반영여부
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_계약_보유계약업로드반영여부_bak](
	@구분			varchar(1)	= 's'
	, @업로드구분	varchar(50)	= ''
	, @계약구분		varchar(50)	= ''
	, @보험사코드	varchar(10)	= ''
	, @컬럼명		varchar(50)	= ''
	, @반영여부		varchar(1)	= ''
	, @등록사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 's'
	begin
		select	업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부
		from	계약_보유계약업로드반영여부
		where	업로드구분	= @업로드구분
		and		계약구분	= @계약구분
		and		보험사코드	= @보험사코드
		order by 순서
	end -- end of if @구분 : 's'

	if @구분 = 'i'
	begin
		update	a
		set		반영여부		= @반영여부
		,		수정사원코드	= @등록사원코드
		,		수정일자		= getdate()
		from	계약_보유계약업로드반영여부 as a
		where	업로드구분		= @업로드구분
		and		계약구분		= @계약구분
		and		보험사코드		= @보험사코드
		and		컬럼명			= @컬럼명

		if @@ROWCOUNT = 0
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, @컬럼명, @반영여부, @등록사원코드, @등록사원코드)
		end
	end -- end of if @구분 : 's'

	if @구분 = 'u'
	begin
		-- 모집인코드
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '모집인코드'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '모집인코드', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '모집인코드'
		end

		-- 수금인코드
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '수금인코드'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '수금인코드', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '수금인코드'
		end

		-- 관리인코드
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '관리인코드'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '관리인코드', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '관리인코드'
		end

		-- 보험료
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '보험료'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '보험료', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '보험료'
		end

		-- 환산보험료
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '환산보험료'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '환산보험료', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '환산보험료'
		end

		-- 계약일
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '계약일'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '계약일', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '계약일'
		end

		-- 최종납입월도
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '최종납입월도'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '최종납입월도', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '최종납입월도'
		end

		-- 최종납입회차
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '최종납입회차'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '최종납입회차', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '최종납입회차'
		end

		-- 계약상태
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '계약상태'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '계약상태', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '계약상태'
		end

		-- 소멸일자
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '소멸일자'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '소멸일자', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '소멸일자'
		end

		-- 계약자
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '계약자'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '계약자', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '계약자'
		end

		-- 주피보험자
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '주피보험자'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '주피보험자', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '주피보험자'
		end

		-- 상품명
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '상품명'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '상품명', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '상품명'
		end

		-- 납입방법
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '납입방법'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '납입방법', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '납입방법'
		end

		-- 보험가입금액
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '보험가입금액'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '보험가입금액', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '보험가입금액'
		end

		-- 1차년도환산
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '1차년도환산'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '1차년도환산', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '1차년도환산'
		end

		-- 2차년도환산
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '2차년도환산'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '2차년도환산', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '2차년도환산'
		end

		-- 3차년도환산
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '3차년도환산'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '3차년도환산', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '3차년도환산'
		end

		-- 납입기간
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '납입기간'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '납입기간', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '납입기간'
		end

		-- 만기기간
		if not exists (
			select	'x'
			from	계약_보유계약업로드반영여부 (nolock)
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '만기기간'
		)
		begin
			insert into 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			values (@업로드구분, @계약구분, @보험사코드, '만기기간', @반영여부, @등록사원코드, @등록사원코드)
		end
		else
		begin
			update	a
			set		반영여부		= @반영여부
			,		수정사원코드	= @등록사원코드
			,		수정일자		= getdate()
			from	계약_보유계약업로드반영여부 as a
			where	업로드구분		= @업로드구분
			and		계약구분		= @계약구분
			and		보험사코드		= @보험사코드
			and		컬럼명			= '만기기간'
		end
	end

	if @구분 = 'd'
	begin
		delete	a
		from	계약_보유계약업로드반영여부 as a
		where	업로드구분	= @업로드구분
		and		계약구분	= @계약구분
		and		보험사코드	= @보험사코드
		and		컬럼명		= @컬럼명
	end
END

