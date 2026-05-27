-- =============================================
-- Author:		김정기
-- Create date: 2020.04.08
-- Description:	자기계약 마스터 저장

-- =============================================
CREATE PROCEDURE [dbo].[P_ManyArchitect_자기계약_저장] 
	@구분					VARCHAR(1)  = ''
	, @기준년월				VARCHAR(6)  = ''
	, @모집사원코드			VARCHAR(10) = ''
	, @모집직상점포			VARCHAR(10) = ''
	--, @전전월비율_건수	NUMERIC(6, 1)
	--, @전전월비율_보험료 AS NUMERIC(6, 1)
	--, @전월비율_건수 AS NUMERIC(6, 1)
	--, @전월비율_보험료 AS NUMERIC(6, 1)
	--, @당월비율_건수 AS NUMERIC(6, 1)
	--, @당월비율_보험료 AS NUMERIC(6, 1)
	--, @당월신계약_건수 AS INT
	--, @당월신계약_보험료 AS NUMERIC(18, 0)
	--, @생보건수 AS INT
	--, @생보보험료 AS NUMERIC(18, 0)
	--, @손보건수 AS INT
	--, @손보보험료 AS NUMERIC(18, 0)
	--, @총건수 AS INT
	--, @총보험료 AS NUMERIC(18, 0)
	, @인사유의자등록여부	VARCHAR(1) = ''
	, @연속여부_3개월		VARCHAR(1) = ''
	, @사유서여부			VARCHAR(1) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	
	IF @구분 = 'U'
	BEGIN 
	   
	    UPDATE	A 
		SET		인사유의자등록여부	= @인사유의자등록여부
				, 연속여부_3개월	= @연속여부_3개월
				, 사유서여부		= @사유서여부
		FROM	리스크_자기계약_마스터 AS A
		WHERE	기준년월		= @기준년월
		AND		모집사원코드	= @모집사원코드

	END	
	
END

