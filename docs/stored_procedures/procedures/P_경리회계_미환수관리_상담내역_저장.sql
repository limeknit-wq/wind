







-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.05.02
-- Description:	경리회계 미환수관리 상담내역 저장


-- =============================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_상담내역_저장]
@MOD					AS VARCHAR(1)
, @사원코드				AS VARCHAR(10)
, @일련번호				AS BIGINT
, @상담일자				AS VARCHAR(8)
, @상담내역				AS VARCHAR(500)
, @등록사원코드			AS VARCHAR(10)
, @등록일자				AS DATETIME
, @수정사원코드			AS VARCHAR(10)
, @수정일자				AS DATETIME

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @MOD = 'I'
	BEGIN
		INSERT INTO 
			Pay_미환수_상담내역 
		( 
			사원코드, 상담일자, 상담내역, 등록사원코드, 등록일자
		) VALUES (
			@사원코드, @상담일자, @상담내역, @등록사원코드, GETDATE()
		)

	END--END IF @MOD = 'I'

	IF @MOD = 'U'
	BEGIN
		UPDATE 
			Pay_미환수_상담내역
		SET 
			상담일자		= @상담일자
			, 상담내역		= @상담내역
			, 수정사원코드	= @수정사원코드
			, 수정일자		= @수정일자
		WHERE 일련번호 = @일련번호

	END--END IF @MOD = 'U'

	IF @MOD = 'D'
	BEGIN

		DELETE 
			Pay_미환수_상담내역 
		WHERE 일련번호 = @일련번호

		
	END--END IF @MOD = 'D'
   
   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

