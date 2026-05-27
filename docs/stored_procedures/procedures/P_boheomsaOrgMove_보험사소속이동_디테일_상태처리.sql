-- =============================================
-- Author:		김정기
-- Create date: 2020.03.19
-- Description:	보험사소속이동신청 - 본사처리상태 및 사업단처리상태 일괄 처리

-- =============================================
CREATE PROCEDURE [dbo].[P_boheomsaOrgMove_보험사소속이동_디테일_상태처리](
	  @구분					VARCHAR(2)	 = ''	
	, @일련번호				INT			 = 0
	, @신청일련번호			INT			 = 0
	, @신청일자				VARCHAR(8)	 = ''
	, @사원코드				VARCHAR(10)	 = ''
	, @사업단_처리내용		VARCHAR(100) = ''
	, @처리상태				VARCHAR(10)	 = ''
	, @본사_처리내용		VARCHAR(100) = ''
	, @등록사원코드			VARCHAR(10)	 = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE
	--	@조직권한코드 VARCHAR(10) = ''
	--
	--SELECT @조직권한코드 = 조직권한코드 FROM 사원마스터V WHERE 사원코드 = @등록사원코드

    IF @구분 = 'SA'
	BEGIN
		UPDATE	A
		SET		  사업단_처리상태		= @처리상태
				, 사업단_처리상태일자	= CONVERT(VARCHAR(8),GETDATE(),112)
				, 사업단_처리내용		= @사업단_처리내용
				, 수정사원코드			= @등록사원코드
				, 수정일자				= GETDATE()
		FROM	사원_보험사소속이동상세 AS A
		WHERE	일련번호		= @일련번호
		AND		신청일련번호	= @신청일련번호
		AND		신청일자		= @신청일자
		AND		사원코드		= @사원코드
	END -- END OF IF @구분 : SA (사업단 일괄 처리)

	IF @구분 = 'BS'
	BEGIN
		UPDATE	A
		SET		  본사_처리상태		= @처리상태
				, 본사_처리상태일자 = CONVERT(VARCHAR(8),GETDATE(),112)
				, 본사_처리내용		= @본사_처리내용
				, 수정사원코드		= @등록사원코드
				, 수정일자			= GETDATE()
		FROM	사원_보험사소속이동상세 AS A
		WHERE	일련번호		= @일련번호
		AND		신청일련번호	= @신청일련번호
		AND		신청일자		= @신청일자
		AND		사원코드		= @사원코드
	END -- END OF IF @구분 : BS (본사 일괄 처리)
END
