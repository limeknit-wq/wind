-- =============================================
-- Author:		손혜진
-- Create date: 2021.01.04
-- Description: 	
-- =============================================
CREATE PROCEDURE P_보험사민원VOC_증권번호찾기
 @보험사코드	VARCHAR(10) = ''
,@증권번호		VARCHAR(20) = ''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	SELECT    보험사코드, 보험사명, 증권번호
			, 모집사원코드, 모집_사원명
			, 수금사원코드, 수금_사원명
			, 상품명, 계약자명, 주피보험자명, 계약일자
	FROM	계약마스터2V
	WHERE	보험사코드 like @보험사코드 +'%'
	AND		증권번호 = @증권번호
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
