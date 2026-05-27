-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.25
-- Description:	엑셀 업로드시 모집,수금,관리 정보 끌어오기

-- exec [P_ContractManagerModify_계약관리자_엑셀] '교보생명','214127005237'
-- exec [P_ContractManagerModify_계약관리자_엑셀] '교보생명','215077014581'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractManagerModify_계약관리자_엑셀]
@보험사명		AS NVARCHAR(40)
, @증권번호		AS NVARCHAR(20)
AS
BEGIN
 
	SET NOCOUNT ON;

	SELECT	증권번호, 보험사코드, 
			모집_지점명, 모집사용인코드, 모집사원코드, 모집_사원명,
			수금_지점명, 수금사용인코드, 수금사원코드, 수금_사원명,
			관리_지점명, 관리인사용인코드, 관리사원코드, 관리_사원명,
			원보험료, 실보험료, 총환산P, 
			계약일자, 계약자명, 상품명

	FROM	계약마스터V  WITH(NOLOCK)

	where	보험사코드 = @보험사명
	AND		증권번호 = @증권번호

					 

END

