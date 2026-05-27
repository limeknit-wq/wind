-- =============================================
-- Author:		오종민
-- Create date: 2016.08.08
-- Description:	건별유지 등록 - 저장 및 삭제

-- exec P_ContactKeepDataUpload_건별유지등록 's', '201606', '', '', '0000000001'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContactKeepDataUpload_건별유지등록](
	@처리구분		varchar(2)		= ''
	, @기준년월		varchar(6)		= ''
	, @보험사코드	varchar(10)		= ''
	, @증권번호		varchar(20)		= ''
	, @점포코드		varchar(10)		= ''
	, @사용인코드	varchar(20)		= ''
	, @사용인명		varchar(30)		= ''
	, @회차			varchar(10)		= ''
	, @상품명		varchar(100)	= ''
	, @계약년월		varchar(6)		= ''
	, @계약자명		varchar(30)		= ''
	, @수금방법		varchar(10)		= ''
	, @보험료		numeric(18, 0)	= 0
	, @유지보험료	numeric(18, 0)	= 0
	, @모집환산료	numeric(18, 0)	= 0
	, @유지환산료	numeric(18, 0)	= 0
	, @최종월도		varchar(6)		= ''
	, @계약상태		varchar(20)		= ''
	, @이체일자		varchar(10)		= ''
	, @등록사원코드	varchar(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	select	@점포코드	= isnull(@점포코드, '')
	select	@보험사코드	= isnull(@보험사코드, '')

	if @처리구분 = 's'
	begin
		select	'0' as 체크, 기준년월, a.점포코드, isnull(b.점포명, '') as 점포명, 보험사코드, isnull(s1.NM_CODE, '') as 보험사명
				, 회차, 증권번호, 상품명, 계약년월, 계약자명, 수금방법
				, isnull(보험료, 0) as 보험료, isnull(유지보험료, 0) as 유지보험료
				, isnull(모집환산료, 0) as 모집환산료, isnull(유지환산료, 0) as 유지환산료
				, 최종월도, 계약상태, 이체일자, 사용인코드, 사용인명
		from	계약마스터_건별유지내역 as a (nolock)
				
				left outer join 점포마스터 as b (nolock)
				on a.점포코드 = b.점포코드

				left outer join SY_HRCODE as s1 (nolock)
				on s1.CD_CODE = a.보험사코드
				and s1.CL_CODE = 'IS01'
		where	기준년월 = @기준년월
		and		a.점포코드 like @점포코드 + '%'
		and		보험사코드 like @보험사코드 + '%'
	end -- end of if @처리구분 = 's'

	if @처리구분 = 'i'
	begin
		update	a
		set		점포코드		= @점포코드
				, 사용인코드	= @사용인코드
				, 사용인명		= @사용인명
				, 회차			= @회차
				, 상품명		= @상품명
				, 계약년월		= @계약년월
				, 계약자명		= @계약자명
				, 수금방법		= @수금방법
				, 보험료		= @보험료
				, 유지보험료	= @유지보험료
				, 모집환산료	= @모집환산료
				, 유지환산료	= @유지환산료
				, 최종월도		= @최종월도
				, 계약상태		= @계약상태
				, 이체일자		= @이체일자
				, 수정사원코드	= @등록사원코드
				, 수정일자		= getdate()
		from	계약마스터_건별유지내역 as a
		where	기준년월		= @기준년월
		and		보험사코드		= @보험사코드
		and		증권번호		= @증권번호

		if @@ROWCOUNT = 0
		begin
			insert into 계약마스터_건별유지내역(기준년월, 보험사코드, 증권번호
						, 점포코드, 사용인코드, 사용인명, 회차, 상품명, 계약년월, 계약자명, 수금방법
						, 보험료, 유지보험료, 모집환산료, 유지환산료
						, 최종월도, 계약상태, 이체일자, 등록사원코드, 수정사원코드)
			values		(@기준년월, @보험사코드, @증권번호
						, @점포코드, @사용인코드, @사용인명, @회차, @상품명, @계약년월, @계약자명, @수금방법
						, @보험료, @유지보험료, @모집환산료, @유지환산료
						, @최종월도, @계약상태, @이체일자, @등록사원코드, @등록사원코드)
		end
	end -- end of if @처리구분 = 'i'

	if @처리구분 = 'd'
	begin
		delete	a
		from	계약마스터_건별유지내역 as a
		where	기준년월	= @기준년월
		and		보험사코드	= @보험사코드
		and		증권번호	= @증권번호
	end -- end of if @처리구분 = 'd'

	if @처리구분 = 'ad'
	begin
		delete	a
		from	계약마스터_건별유지내역 as a
		where	기준년월	= @기준년월
		and		보험사코드	like @보험사코드 + '%'
	end -- end of if @처리구분 = 'ad'
END

