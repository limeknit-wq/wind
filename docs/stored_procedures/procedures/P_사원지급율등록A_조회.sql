-- =============================================
-- Author:		손혜진
-- Create date: 2020.03.17
-- Description:	사원지급율정보
-- exec P_사원지급율등록A_조회 '0000000010','','','','재직'
-- =============================================
CREATE PROCEDURE [dbo].[P_사원지급율등록A_조회]
@사업단코드	VARCHAR(10) = ''
,@본부코드	VARCHAR(10) = ''
,@지점코드	VARCHAR(10) = ''
,@센터코드	VARCHAR(10) = ''
,@재직구분	VARCHAR(20) = ''
,@사원코드	VARCHAR(10) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	사원명, 사원코드, 직책코드, 직책 AS 직책명, 재직여부 as 재직구분
			, 수수료등급, 수수료등급명, 수수료지급율, 수수료지급기준
			, 유지등급, 유지등급명, 유지지급율, 유지지급기준
			, 손보등급, 손보등급명, 손보지급율, 손보지급기준
			, 손보유지등급, 손보유지등급명, 손보유지지급율, 손보유지지급기준
			, 자동차등급, 자동차등급명, 자동차지급율
			, 자동차지급기준,일반등급, 일반등급명, 일반지급율, 일반지급기준
			, 적립등급, 적립등급명, 적립율, 적립기준
	FROM	사원마스터V
	WHERE	사원코드 LIKE @사원코드+'%'
	AND		사업단 = @사업단코드
	AND		본부	LIKE ISNULL(@본부코드,'')+'%'
	AND		지점	LIKE ISNULL(@지점코드,'')+'%'
	AND		센터	LIKE ISNULL(@센터코드,'')+'%'
	AND		재직여부 LIKE @재직구분+'%'
	
	ORDER BY 사원명



	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


END
