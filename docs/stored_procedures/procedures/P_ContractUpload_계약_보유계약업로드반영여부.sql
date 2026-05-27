-- =============================================
-- Author:		오종민
-- Create date: 2016.09.05
-- Description:	보유계약 항목 반영 여부 - 조회 및 저장

-- exec P_ContractUpload_계약_보유계약업로드반영여부 's', '보유계약(선택)', '장기'
-- select * from 계약_보유계약업로드반영여부
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_계약_보유계약업로드반영여부](
	@구분			VARCHAR(2)	= 's'
	,@업로드구분	VARCHAR(50)	= ''
	,@계약구분		VARCHAR(50)	= ''
	,@보험사코드	VARCHAR(10)	= ''
	,@컬럼명		VARCHAR(50)	= ''
	,@반영여부		VARCHAR(1)	= ''
	,@등록사원코드	VARCHAR(10)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @구분 = 's'
	BEGIN
		SELECT	업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부
		FROM	계약_보유계약업로드반영여부
		WHERE	업로드구분 = @업로드구분
		AND		계약구분 = @계약구분
		AND		보험사코드 = @보험사코드
		ORDER BY 순서
	END -- end of if @구분 : 's'

	IF @구분 = 'i'
	BEGIN
		UPDATE	A
		SET		반영여부		= @반영여부
				,수정사원코드	= @등록사원코드
				,수정일자		= GETDATE()
		FROM	계약_보유계약업로드반영여부 AS A
		WHERE	업로드구분		= @업로드구분
		AND		계약구분		= @계약구분
		AND		보험사코드		= @보험사코드
		AND		컬럼명			= @컬럼명

		IF @@ROWCOUNT = 0
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, @컬럼명, @반영여부, @등록사원코드, @등록사원코드)
		END
	END -- end of if @구분 : 'i'

	-- 계약상태에 관련된 항목은 일괄 UPDATE 처리하도록 함..
	IF @구분 = 'i2'
	BEGIN
		-- 계약상태
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '계약상태'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '계약상태', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '계약상태'
		END

		-- 소멸일자
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '소멸일자'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '소멸일자', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '소멸일자'
		END

		-- 유지회차
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '유지회차'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '유지회차', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '유지회차'
		END

		-- 익월환수금액
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '익월환수금액'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '익월환수금액', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '익월환수금액'
		END

		-- 당월환수금액
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '당월환수금액'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '당월환수금액', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '당월환수금액'
		END

		-- 부활금액
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '부활금액'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '부활금액', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '부활금액'
		END
	END -- end of if @구분 : 'i'

	IF @구분 = 'u'
	BEGIN
		-- 계약상태
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '계약상태'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '계약상태', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '계약상태'
		END

		-- 소멸일자
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '소멸일자'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '소멸일자', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '소멸일자'
		END

		-- 유지회차
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '유지회차'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '유지회차', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '유지회차'
		END

		-- 익월환수금액
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '익월환수금액'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '익월환수금액', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '익월환수금액'
		END

		-- 당월환수금액
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '당월환수금액'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '당월환수금액', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '당월환수금액'
		END

		-- 부활금액
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '부활금액'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '부활금액', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '부활금액'
		END

		-- 계약일자
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '계약일자'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '계약일자', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '계약일자'
		END

		-- 모집인코드
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '모집인코드'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '모집인코드', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '모집인코드'
		END

		-- 수금인코드
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '수금인코드'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '수금인코드', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '수금인코드'
		END

		-- 계약자
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '계약자'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '계약자', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '계약자'
		END

		-- 주피보험자
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '주피보험자'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '주피보험자', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '주피보험자'
		END

		-- 상품명
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '상품명'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '상품명', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '상품명'
		END

		-- 납입방법
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '납입방법'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '납입방법', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '납입방법'
		END

		-- 보험가입금액
		IF NOT EXISTS (
			SELECT	'X'
			FROM	계약_보유계약업로드반영여부
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '보험가입금액'
		)
		BEGIN
			INSERT INTO 계약_보유계약업로드반영여부(업로드구분, 계약구분, 보험사코드, 컬럼명, 반영여부, 등록사원코드, 수정사원코드)
			VALUES (@업로드구분, @계약구분, @보험사코드, '보험가입금액', @반영여부, @등록사원코드, @등록사원코드)
		END
		ELSE
		BEGIN
			UPDATE	A
			SET		반영여부		= @반영여부
					,수정사원코드	= @등록사원코드
					,수정일자		= GETDATE()
			FROM	계약_보유계약업로드반영여부 AS A
			WHERE	업로드구분		= @업로드구분
			AND		계약구분		= @계약구분
			AND		보험사코드		= @보험사코드
			AND		컬럼명			= '보험가입금액'
		END
	END

	IF @구분 = 'd'
	BEGIN
		DELETE	A
		FROM	계약_보유계약업로드반영여부 AS A
		WHERE	업로드구분	= @업로드구분
		AND		계약구분	= @계약구분
		AND		보험사코드	= @보험사코드
		AND		컬럼명		= @컬럼명
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END