-- =============================================
-- Author:		오종민
-- Create date: 2018.04.03
-- Description:	사원 위촉관리 신청 - 본사처리상태 및 사업단처리상태 일괄 처리
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonAppointedRequestPgm_사원_위촉관리_신청_상태처리](
	@구분				VARCHAR(2)	= 'SA'
	, @접수일련번호		INT			= 0
	, @신청일련번호		INT			= 0
	, @처리상태			VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

    IF @구분 = 'SA'
	BEGIN
		UPDATE	A
		SET		사업단_처리상태코드	= @처리상태
		FROM	사원_위촉관리_신청 AS A
		WHERE	접수일련번호		= @접수일련번호
		AND		신청일련번호		= @신청일련번호
	END -- END OF IF @구분 : SA (사업단 일괄 처리)

	IF @구분 = 'BS'
	BEGIN
		UPDATE	A
		SET		본사_처리상태코드	= @처리상태
		FROM	사원_위촉관리_신청 AS A
		WHERE	접수일련번호		= @접수일련번호
		AND		신청일련번호		= @신청일련번호
	END -- END OF IF @구분 : BS (본사 일괄 처리)
END
