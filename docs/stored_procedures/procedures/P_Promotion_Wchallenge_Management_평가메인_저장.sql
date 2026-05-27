





-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.05.25
-- Description:	Wchallenge 관리 평가메인 저장 (최종평가 수정)


-- =============================================
CREATE PROCEDURE [dbo].[P_Promotion_Wchallenge_Management_평가메인_저장]
@모집사원코드			AS VARCHAR(10)
, @도전부문				AS VARCHAR(3)
, @도전일자				AS VARCHAR(8)
, @누적성공주차			AS INT
, @청약철회반송			AS NUMERIC(5, 2)
, @유지율2_6응당		AS NUMERIC(8, 2)
, @유지율2_7확정		AS NUMERIC(8, 2)
, @유지율2_13확정		AS NUMERIC(8, 2)
, @최종평가				AS VARCHAR(1)
, @수정사원코드			AS VARCHAR(10)


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	BEGIN
			UPDATE 
				Promotion_w_평가현황
			SET 
				최종평가		= @최종평가
				, 수정사원코드	= @수정사원코드
				, 수정일자		= GETDATE()
			WHERE 모집사원코드 = @모집사원코드

	END--END IF @MOD = 'U'

   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

