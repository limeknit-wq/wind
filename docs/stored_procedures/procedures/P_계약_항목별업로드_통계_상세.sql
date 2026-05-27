-- =============================================
-- Author:		오원준
-- Create date: 2020.07.29
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [dbo].[P_계약_항목별업로드_통계_상세]
	  @업로드번호 INT
	 ,@작업일자	 VARCHAR(8)
	
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
   
	SELECT	A.작업일자,A.업로드번호,A.계약반영여부,B.NM_CODE AS 보험사,A.증권번호,계약일자,계약자,피보험자,상품명,납입보험료,납입방법,납입기간
			,수금방법,최종회차,최종월도,최종납입일,이체일자,소멸일자,생년월일,비고
	FROM	계약_항목별업로드 A
	INNER JOIN
			SY_HRCODE B
	ON		A.보험사코드 = B.CD_CODE
	AND		B.CL_CODE = 'IS01'
	WHERE	A.작업일자 = @작업일자
	AND		A.업로드번호 = @업로드번호

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
