-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.13
-- Description:	상품코드관리 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_ItemCodePgm_상품코드관리_조회]
@보험사코드			AS NVARCHAR(10)
,@보험상품코드		AS NVARCHAR(10)
,@보험상품명		AS NVARCHAR(100)
,@보종코드			AS NVARCHAR(10)
AS
BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED 
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

	SELECT	보험사코드
	,		보험상품코드
	,		보험상품명
	,		보종코드
	,		보종상세코드
	,		상품군코드
	,		사용유무

	FROM	상품보험사별

	WHERE	CASE WHEN @보험사코드 = '' OR @보험사코드 = '%' THEN '1' ELSE 보험사코드 END
		=	CASE WHEN @보험사코드 = '' OR @보험사코드 = '%' THEN '1' ELSE @보험사코드 END

	AND		CASE WHEN @보험상품코드 = '' THEN '1' ELSE 보험상품코드 END
		=	CASE WHEN @보험상품코드 = '' THEN '1' ELSE @보험상품코드 END

	AND		CASE WHEN @보험상품명 = '' THEN '1' ELSE 보험상품명 END
		=	CASE WHEN @보험상품명 = '' THEN '1' ELSE @보험상품명 END

	AND		CASE WHEN @보종코드 = '' OR @보종코드 = '%' THEN '1' ELSE 보종코드 END
		=	CASE WHEN @보종코드 = '' OR @보종코드 = '%' THEN '1' ELSE @보종코드 END

	ORDER BY 보험사코드, 보험상품코드
END

