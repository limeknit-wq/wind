-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.20
-- Description:	원수사별 중복건 합산

-- SELECT * FROM ETC_보험사중복합산
-- =============================================
CREATE PROCEDURE [dbo].[P_InsureOverlapCaseSumPgm_보험사별중복건_저장]
@MOD				AS NVARCHAR(2)
, @일련번호			AS BIGINT
, @보험사코드		AS NVARCHAR(10)
, @증권번호			AS NVARCHAR(20)
, @월납회차			AS SMALLINT
, @보험료			AS NUMERIC(18, 0)
, @수정보험료		AS NUMERIC(18, 0)
, @보험료합계		AS NUMERIC(18, 0)
, @수정보험료합계	AS NUMERIC(18, 0)
, @총수수료합계		AS NUMERIC(18, 0)

, @등록수정사번		AS NVARCHAR(10)


AS
BEGIN
	
	SET NOCOUNT ON;


	IF @MOD = 'UD'	-- 엑셀 업로드 저장시 먼저 삭제..
		BEGIN
			  DELETE FROM	ETC_보험사중복합산
			  WHERE			보험사코드 = @보험사코드
		END

	ELSE IF @MOD = 'IU'
	BEGIN

		IF NOT EXISTS	(
					SELECT	1
					FROM	ETC_보험사중복합산
					WHERE	일련번호 = @일련번호
				)

			INSERT INTO	ETC_보험사중복합산
						(
						  보험사코드
						, 증권번호
						, 월납회차
						, 보험료
						, 수정보험료
						, 보험료합계
						, 수정보험료합계
						, 총수수료합계
						, 등록사원코드
						, 등록일자
						, 수정사원코드
						, 수정일자
						)
			VALUES		(
						  @보험사코드
						, @증권번호
						, @월납회차
						, @보험료
						, @수정보험료
						, @보험료합계
						, @수정보험료합계
						, @총수수료합계
						, @등록수정사번
						, GETDATE()
						, @등록수정사번
						, GETDATE()
						)
		ELSE
			UPDATE	ETC_보험사중복합산

			SET		  보험사코드 = @보험사코드
					, 증권번호 = @증권번호
					, 월납회차 = @월납회차
					, 보험료 = @보험료
					, 수정보험료 = @수정보험료
					, 보험료합계 = @보험료합계
					, 수정보험료합계 = @수정보험료합계
					, 총수수료합계 = @총수수료합계

			WHERE	일련번호 = @일련번호
    END

	ELSE IF @MOD = 'D'
		BEGIN
			DELETE FROM	ETC_보험사중복합산
			WHERE		일련번호 = @일련번호
		END

	



END

