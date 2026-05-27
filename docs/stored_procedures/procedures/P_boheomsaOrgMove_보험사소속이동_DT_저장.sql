-- =============================================
-- Author:		김정기
-- Create date: 2019-12-03
-- Description:	보험사소속이동신청 디테일 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_boheomsaOrgMove_보험사소속이동_DT_저장]
	@구분				VARCHAR(1)	 = ''	
	, @일련번호			INT			 = 0
	, @신청일련번호		INT			 = 0
	, @신청일자			VARCHAR(8)	 = ''
	, @사원코드			VARCHAR(10)	 = ''
	, @현소속지점코드	VARCHAR(10)	 = ''
	, @변경후지점코드	VARCHAR(10)	 = ''
	, @동일사업단여부	VARCHAR(1)	 = ''
	, @동일사업단사유	VARCHAR(100) = ''
	, @진행상태			VARCHAR(10)	 = ''
	, @진행처리일자		VARCHAR(8)	 = ''
	, @처리내용			VARCHAR(100) = ''
	, @등록사원코드		VARCHAR(10)	 = ''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @구분 = 'U'
	BEGIN
		
		IF @진행상태 = '03'
		BEGIN

			UPDATE	A
			SET		현소속지점코드		= @현소속지점코드
					, 변경후지점코드	= @변경후지점코드
					, 동일사업단여부	= @동일사업단여부
					, 동일사업단사유	= @동일사업단사유
					, 수정사원코드		= @등록사원코드
					, 수정일자			= GETDATE()
			FROM	사원_보험사소속이동상세 AS A
			WHERE	일련번호	 = @일련번호
			AND		신청일련번호 = @신청일련번호
			AND		신청일자	 = @신청일자
			AND		사원코드	 = @사원코드

		END ELSE
		BEGIN

			UPDATE	A
			SET		진행상태		= @진행상태
					, 진행처리일자	= CONVERT(VARCHAR(8),GETDATE(),112)
					, 처리내용		= @처리내용
					, 수정사원코드	= @등록사원코드
					, 수정일자		= GETDATE()
			FROM	사원_보험사소속이동상세 AS A
			WHERE	일련번호		= @일련번호
			AND		신청일련번호	= @신청일련번호
			AND		신청일자		= @신청일자
			AND		사원코드		= @사원코드	

		END
		

	END

	IF @구분 = 'I'
	BEGIN
		IF EXISTS ( SELECT	'X' 
					FROM	사원_보험사소속이동상세
					WHERE	신청일련번호 = @신청일련번호
					AND		사원코드	 = @사원코드
		)BEGIN
			RAISERROR('[보험사 소속이동신청 리스트]에 중복된 사원이 있습니다. [등록불가]',16, 1, '', '', '')
			RETURN;
		END
		
		INSERT INTO 사원_보험사소속이동상세(
			신청일련번호, 신청일자, 사원코드, 현소속지점코드, 변경후지점코드, 동일사업단여부, 동일사업단사유, 진행상태, 진행처리일자, 처리내용, 등록사원코드, 등록일자
		)
		VALUES(
			@신청일련번호, @신청일자, @사원코드, @현소속지점코드, @변경후지점코드, @동일사업단여부, @동일사업단사유, @진행상태, @진행처리일자, @처리내용, @등록사원코드, GETDATE()
		)

	END

	IF @구분 = 'D'
	BEGIN	
		
		IF EXISTS ( SELECT	'X' 
					FROM	사원_보험사소속이동상세
					WHERE	일련번호	 = @일련번호
					AND		신청일련번호 = @신청일련번호
					AND		신청일자	 = @신청일자
					AND		사원코드	 = @사원코드
		)BEGIN
			RAISERROR('마감된 데이터 입니다. [삭제불가]',16, 1, '', '', '')
			RETURN;
		END
		
		DELETE	A
		FROM	사원_보험사소속이동상세 AS A
		WHERE	일련번호	 = @일련번호
		AND		신청일련번호 = @신청일련번호
		AND		신청일자	 = @신청일자
		AND		사원코드	 = @사원코드

	END


    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
