-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.20
-- Description:	보험사 중복건 조회

-- select * from ETC_보험사중복합산

-- =============================================
CREATE PROCEDURE [dbo].[P_InsureOverlapCaseSumPgm_보험사별중복건_조회]
@TABINDEX		NVARCHAR(1)
,@보험사코드	NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @TABINDEX = '0'
	BEGIN
		SELECT	보험사코드
				, 증권번호
				, 월납회차
				, 보험료
				, 수정보험료
				, 보험료합계
				, 수정보험료합계
				, 총수수료합계
				
				, 일련번호

		FROM	ETC_보험사중복합산

		WHERE	보험사코드 = @보험사코드
	END

	ELSE 
	BEGIN
		SELECT	보험사코드
				, 증권번호
				, 월납회차

				, MAX(보험료)			AS 보험료
				, MAX(수정보험료)	    AS 수정보험료
				, SUM(보험료합계)	    AS 보험료합계
				, SUM(수정보험료합계)	AS 수정보험료합계
				, SUM(총수수료합계)		AS 총수수료합계

		FROM	ETC_보험사중복합산

		WHERE	보험사코드 = @보험사코드

		GROUP BY 보험사코드, 증권번호, 월납회차
	END

    
END

