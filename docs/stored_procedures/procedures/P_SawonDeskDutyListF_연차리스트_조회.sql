-- =============================================
-- Author:		오종민
-- Create date: 2018.02.22
-- Description:	사원 내근자 리스트 - 연차 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonDeskDutyListF_연차리스트_조회](
	@사원코드		varchar(10)	= ''
	, @연차기준년	varchar(4)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT	휴가일련번호
			, LEFT(휴가시작일자,4) AS 휴가년도
			, 휴가구분
			, 휴가시작일자
			, 휴가종료일자
			, 휴가기간
			, 승인상태
	FROM	사원_휴가신청(NOLOCK)
	WHERE	사원코드	= @사원코드
	AND		LEFT(휴가시작일자,4) = @연차기준년
	ORDER BY 휴가종료일자 DESC

	/* 기존쿼리
	SELECT	사원코드, 연차년도, 연차사용일자, 연차구분
	FROM	사원_연차관리 (NOLOCK)
	WHERE	사원코드	= @사원코드
	AND		연차년도	= @연차기준년
	*/
END

