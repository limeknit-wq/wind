




-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.04.24
-- Description:	Wchallenge 관리 평가상세 저장 (수기계약건수 수정)


-- =============================================
CREATE PROCEDURE [dbo].[P_Promotion_Wchallenge_Management_평가상세_저장]
@MOD					AS VARCHAR(1)
, @업적년월				AS VARCHAR(6)
, @사원코드				AS VARCHAR(10)
, @도전주차				AS INT
, @자동_인정계약건수	AS INT
, @수기_인정계약건수	AS INT

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;	

	IF @MOD = 'U'
	BEGIN
			UPDATE 
				Promotion_w_계약집계
			SET 
				수기_인정계약건수 = @수기_인정계약건수
			WHERE 모집사원코드 = @사원코드
			  AND 업적년월 = @업적년월
			  AND 도전주차 = @도전주차

	END--END IF @MOD = 'U'

   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

