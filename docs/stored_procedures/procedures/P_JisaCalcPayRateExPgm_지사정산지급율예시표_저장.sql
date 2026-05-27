-- =============================================
-- Author:		S.H.J
-- Create date: 2016.07.15
-- Description:	지사정산 지급율 예시표 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_JisaCalcPayRateExPgm_지사정산지급율예시표_저장]
@MOD			AS NVARCHAR(1)
, @일련번호		AS BIGINT
, @보험사코드	AS VARCHAR(10)
, @업적년월		AS VARCHAR(8) 
, @제목			AS VARCHAR(100)
, @내용			AS NTEXT

, @등록자		AS VARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;
		-- 따옴표 처리
	set @제목 = REPLACE(@제목, CHAR(39), '`')	
	

	IF	@MOD = 'I'
	BEGIN
		INSERT INTO BO_BOARD_PayEx 
				(	  CATEGORY		
					, NOTICEFROM	
					, TITLE			
					, CONTENTS
							
					, NO_EMP		
					, REGDATE		
					, EDIT_NO_EMP	
					, EDITDATE		



				)
		VALUES	(	@보험사코드
				,	@업적년월
				,	@제목
				,	@내용
				
				,	@등록자
				,	GETDATE()
				,	@등록자
				,	GETDATE()
				)						
		;
	END

	ELSE IF @MOD = 'U'
	BEGIN
		UPDATE	BO_BOARD_PayEx
		SET		CATEGORY		= @보험사코드
		,		NOTICEFROM		= @업적년월
		,		TITLE			= @제목
		,		CONTENTS		= @내용

		,		EDIT_NO_EMP	    = @등록자
		,		EDITDATE		= GETDATE()
		WHERE	IDX				= @일련번호
		;
	END

	ELSE IF @MOD = 'D'
	BEGIN
		DELETE	
		FROM	BO_BOARD_PayEx
		WHERE	IDX = @일련번호
		;
	END

END
