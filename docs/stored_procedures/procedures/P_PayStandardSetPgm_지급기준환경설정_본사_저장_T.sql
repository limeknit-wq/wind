-- =============================================
-- Author:		S.H.J
-- Create date: 2016.04.08
-- Description:	지급기준 환경 설정(본사) - 팀장OR저장
-- exec P_PayStandardSetPgm_지급기준환경설정_본사_저장_T '70902','201803','999912',NULL,'70902',NULL,'ADMIN'
-- exec P_PayStandardSetPgm_지급기준환경설정_본사_저장_T '100313','200101','999912',1,'70902','일괄등록','ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayStandardSetPgm_지급기준환경설정_본사_저장_T]
  @사원코드		AS VARCHAR(10)
, @시작년월		AS VARCHAR(10)
, @종료년월		AS VARCHAR(10)
, @SEQ			AS BIGINT  = 0
, @팀장코드		AS VARCHAR(10)
, @비고			AS VARCHAR(15)	= ''
, @등록사원코드 AS VARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;
	
	    IF NOT EXISTS	(
						SELECT	1
						FROM	FAV5_팀장OR
						WHERE	SEQ = @SEQ
						)
			BEGIN
				INSERT INTO FAV5_팀장OR
						( 사원코드
						, 시작년월
						, 종료년월
						, 팀장코드
						, 비고
						, 등록사원코드
						)
				VALUES	( @사원코드
						, @시작년월
						, @종료년월
						, @팀장코드
						, @비고						
						, @등록사원코드
						)
				END
		ELSE
			BEGIN
				UPDATE	FAV5_팀장OR
				SET		시작년월		= @시작년월
				,		종료년월		= @종료년월
				,		팀장코드		= @팀장코드
				,		비고			= @비고
				,		수정사원코드	= @등록사원코드
				,		수정일자		= GETDATE()

				WHERE	SEQ = @SEQ
			END
 
END

