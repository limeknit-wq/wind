-- =============================================
-- Author:		
-- Create date: 2018.01.19
-- Description:	사원 삭제

-- exec P_사원_삭제 's', '1801108'
-- =============================================
CREATE PROCEDURE P_사원_삭제(
	@구분		varchar(2)	= ''
	, @사원코드	varchar(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	if @구분 = 's'
	begin
		select	*
		from	사원마스터
		where	사원코드 = @사원코드

		select	*
		from	사원점포변경이력
		where	사원코드 = @사원코드

		select	*
		from	사원_직급변경이력
		where	사원코드 = @사원코드

		select	*
		from	SY_SYSUSER
		where	NO_EMP = @사원코드

		select	*
		from	SY_사원정보변경이력
		where	변경전_사원코드 = @사원코드
		or		변경후_사원코드 = @사원코드

		select	*
		from	지급_유지규정_표준_사원
		where	사원코드 = @사원코드
	end

	if @구분 = 'd'
	begin
		-- 사원 삭제
		delete	a
		from	사원마스터 as a
		where	사원코드 = @사원코드

		-- 사원 점포변경이력 삭제
		delete	a
		from	사원점포변경이력 as a
		where	사원코드 = @사원코드

		-- 사원 직급변경이력 삭제
		delete	a
		from	사원_직급변경이력 as a
		where	사원코드 = @사원코드

		-- 시스템 로그인 관련 정보 삭제
		delete	a
		from	SY_SYSUSER as a
		where	NO_EMP = @사원코드

		delete	a
		from	SY_사원정보변경이력 as a
		where	변경전_사원코드 = @사원코드

		-- 사원지급율(표준) 삭제
		delete	a
		from	지급_유지규정_표준_사원 as a
		where	사원코드 = @사원코드
	end
END
