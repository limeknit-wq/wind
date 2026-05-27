-- =============================================
-- Author:		손혜진
-- Create date: 2019.11.14
-- Description:	
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_문서수발관리_저장]
  @작업구분		AS VARCHAR(1)	= ''
, @일련번호		AS BIGINT		= 0
, @행랑발송일	AS VARCHAR(10)	= ''
, @수령예정일	AS VARCHAR(10)	= ''
, @발송사원코드 AS VARCHAR(10)  = ''
, @발송형태		AS VARCHAR(10)	= ''
, @발송건수		AS INT			= 0
, @발송상세사항 AS VARCHAR(200) = ''
, @수령구분		AS VARCHAR(10)	= ''
, @수령점포코드 AS VARCHAR(160) = ''
, @수령상세		AS VARCHAR(200)	= ''
, @수령인		AS VARCHAR(100)	= ''
, @수령비고		AS VARCHAR(200)	= ''
, @수령여부		AS VARCHAR(10)	= ''
, @수령일자		AS VARCHAR(10)	= ''
, @확인비고		AS VARCHAR(200)	= ''
, @확인사원코드 AS VARCHAR(10)  = ''
, @등록사원코드 AS VARCHAR(10)  = ''
, @업무구분		AS VARCHAR(10)	= ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @작업구분 = 'I'
	BEGIN
		INSERT INTO 사원_문서수발관리(
			행랑발송일, 수령예정일, 발송사원코드, 발송형태, 발송건수, 발송상세사항
			, 수령구분, 수령점포코드, 수령상세, 수령인, 수령비고, 수령여부, 등록사원코드
		)VALUES(
			@행랑발송일, @수령예정일, @발송사원코드, @발송형태, @발송건수, @발송상세사항
			, @수령구분, @수령점포코드, @수령상세, @수령인, @수령비고, '신청', @등록사원코드
		)
	END

	IF @작업구분 = 'U'
	BEGIN
		IF @업무구분 = '승인'
			UPDATE	A
			SET		  수령여부		= @수령여부
					, 수령일자		= @수령일자
					, 확인비고		= @확인비고
					, 확인사원코드	= @확인사원코드
					, 수정사원코드	= @등록사원코드
					, 수정일자		= GETDATE()
			FROM	사원_문서수발관리 A
			WHERE	일련번호 = @일련번호
		ELSE
			UPDATE	A
			SET		  행랑발송일	= @행랑발송일
					, 수령예정일	= @수령예정일
					, 발송사원코드	= @발송사원코드
					, 발송형태		= @발송형태
					, 발송건수		= @발송건수
					, 발송상세사항	= @발송상세사항
					, 수령구분		= @수령구분
					, 수령점포코드    = @수령점포코드
					, 수령상세		= @수령상세
					, 수령인		= @수령인
					, 수령비고		= @수령비고
					, 수정사원코드	= @등록사원코드
					, 수정일자		= GETDATE()
			FROM	사원_문서수발관리 A
			WHERE	일련번호 = @일련번호
	END

	IF @작업구분 = 'D'
	BEGIN
		DELETE	A
		FROM	사원_문서수발관리 A
		WHERE	일련번호 = @일련번호 
	END
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

	
END
