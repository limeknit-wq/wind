-- =============================================
-- Author:		손혜진
-- Create date: 2019.11.15
-- Description:	사원_사용인감대장 저장
-- =============================================
CREATE PROCEDURE P_사원_사용인감대장_저장
  @작업구분		AS VARCHAR(1)	= ''
, @일련번호		AS BIGINT		= 0
, @등록구분		AS VARCHAR(10)	= ''
, @사용일자		AS VARCHAR(10)	= ''
, @사원코드		AS VARCHAR(10)	= ''
, @제출처구분	AS VARCHAR(10)	= ''
, @문서번호		AS VARCHAR(15)	= ''
, @항목			AS VARCHAR(10)	= ''
, @제출처		AS VARCHAR(50)	= ''
, @제출처상세	AS VARCHAR(200)	= ''
, @처리상태		AS VARCHAR(10)	= ''
, @처리상세		AS VARCHAR(200)	= ''
, @처리사원코드	AS VARCHAR(10)	= ''
, @처리일자		AS VARCHAR(10)	= ''
, @비고			AS VARCHAR(200)	= ''
, @등록사원코드 AS VARCHAR(10)  = ''
, @업무구분		AS VARCHAR(10)	= '' -- 신청,승인
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	IF @작업구분 = 'I'
	BEGIN
		INSERT INTO 사원_사용인감대장(
			등록구분, 사용일자, 사원코드, 제출처구분, 문서번호, 항목, 제출처, 제출처상세, 처리상태 ,등록사원코드
		)VALUES(
			@등록구분, @사용일자, @사원코드, @제출처구분, @문서번호, @항목, @제출처, @제출처상세, @처리상태, @등록사원코드
		)
	END

	IF @작업구분 = 'U' -- 승인시
	BEGIN
		IF @업무구분 = '승인'
			UPDATE	A
			SET		  처리상태		= @처리상태
					, 처리상세		= @처리상세
					, 처리사원코드	= @처리사원코드
					, 처리일자		= @처리일자
					, 수정사원코드	= @등록사원코드
					, 수정일자		= GETDATE()
			FROM	사원_사용인감대장 A
			WHERE	일련번호 = @일련번호
		ELSE
			
			IF EXISTS (	SELECT	'X'
						FROM	사원_사용인감대장
						WHERE	일련번호 = @일련번호
						AND		처리상태 = '승인'
			)BEGIN
				RAISERROR('승인 처리되어 수정 불가합니다.!',16, 1, '', '', '')
				RETURN
			END

			UPDATE	A
			SET		  사용일자		= @사용일자
					, 사원코드		= @사원코드
					, 제출처구분	= @제출처구분
					, 문서번호		= @문서번호
					, 항목			= @항목
					, 제출처		= @제출처
					, 제출처상세	= @제출처상세
					, 수정사원코드	= @등록사원코드
					, 수정일자		= GETDATE()
			FROM	사원_사용인감대장 A
			WHERE	일련번호 = @일련번호
	END
	
	IF @작업구분 = 'D'
	BEGIN
		IF EXISTS (	SELECT	'X'
					FROM	사원_사용인감대장
					WHERE	일련번호 = @일련번호
					AND		처리상태 = '승인'
		)BEGIN
			RAISERROR('승인 처리되어 삭제 불가합니다.!',16, 1, '', '', '')
			RETURN
		END

		DELETE	A
		FROM	사원_사용인감대장 A
		WHERE	일련번호 = @일련번호
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

    
END
