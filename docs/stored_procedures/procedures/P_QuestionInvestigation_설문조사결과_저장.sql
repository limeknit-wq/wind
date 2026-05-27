-- =============================================
-- Author:		S.H.J
-- Create date: 2016.10.10
-- Description:	설문조사 결과 저장

-- EXEC [P_QuestionInvestigation_설문조사결과_저장] 1,3,8,'건의사항',NULL

-- DELETE FROM SY_설문결과

-- SELECT * FROM SY_설문결과
-- =============================================
CREATE PROCEDURE [dbo].[P_QuestionInvestigation_설문조사결과_저장]
 @대분류		AS INT
, @중분류		AS INT
, @소분류		AS INT
, @문항보기		AS NVARCHAR(500)
, @답변			AS NVARCHAR(500)	
, @직접입력여부	AS NVARCHAR(1)
, @보기타입		AS NVARCHAR(50)
, @등록사원코드 AS NVARCHAR(10)

AS
BEGIN
	 
	SET NOCOUNT ON;
	
	INSERT INTO	SY_설문결과
				( 대분류
				, 중분류
				, 소분류
				, 답변
				, 등록사원코드
				, 등록일자
				)
	VALUES		( @대분류
				, @중분류
				, @소분류
				, CASE WHEN @보기타입 = '단일선택' AND @직접입력여부 = 1 THEN @답변 ELSE replace(@문항보기,'　','') END 
				, @등록사원코드
				, GETDATE()
				)
END

