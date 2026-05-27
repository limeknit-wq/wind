-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.06
-- Description:	선지급 삭제

-- SELECT * FROM 지사공제_선지급등록

-- DROP PROCEDURE P_LoanMasterPgm_선지급_삭제
-- =============================================
CREATE PROCEDURE [dbo].[P_LoanMasterPgm_선지급_삭제]
@MOD		AS NVARCHAR(2)
,@관리번호	AS NVARCHAR(10)
,@일련번호	AS BIGINT
,@상환		AS NUMERIC(18, 0)

AS

DECLARE @최종상환일 NVARCHAR(10)


BEGIN

	SET NOCOUNT ON;

	IF @MOD = 'M'
		BEGIN
			DELETE FROM 지사공제_선지급등록
			WHERE		관리번호 = @관리번호

			DELETE FROM	지사공제_선지급상환등록_이자
			WHERE		관리번호 = @관리번호
		END

	IF @MOD = 'DT'
		BEGIN
			
			UPDATE	지사공제_선지급등록
			SET		상환잔액 = 상환잔액 + @상환
			WHERE	관리번호 = @관리번호


			DELETE FROM	지사공제_선지급상환등록_이자
			WHERE		관리번호 = @관리번호
			AND			일련번호 = @일련번호

			SET @최종상환일 = (SELECT MAX(차입상환일) FROM 지사공제_선지급상환등록_이자 WHERE 관리번호 = @관리번호)
			
			UPDATE	지사공제_선지급등록
			SET		최종상환일 = ISNULL(@최종상환일,'')
			WHERE	관리번호 = @관리번호

		END
   
END

