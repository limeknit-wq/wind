-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.04
-- Description:	원천징수영수증 신청 및 발급
-- =============================================
CREATE PROCEDURE [dbo].[P_WithholdingTaxPrintPgm_원천징수영수증신청및발급_저장]
@MOD				AS NVARCHAR(2)
, @신청번호			AS BIGINT
, @신청일자			AS VARCHAR(8)
, @발급상태			AS VARCHAR(10)
, @사원코드			AS VARCHAR(20)
, @귀속년도			AS VARCHAR(4)
, @제출처			AS VARCHAR(100)
, @용도				AS VARCHAR(100)
, @비고				AS VARCHAR(200)
, @승인여부			AS CHAR(1)
, @승인일자			AS DATETIME
, @승인사원			AS VARCHAR(20)
, @출력여부			AS CHAR(1)
, @출력일자			AS DATETIME
, @불가사유			AS VARCHAR(200)
, @주민번호비공개	AS CHAR(1)
, @등록사원코드		AS VARCHAR(10)

AS
BEGIN
 
	SET NOCOUNT ON;

	IF @MOD = 'IU'
	BEGIN
		IF NOT EXISTS	(
					SELECT	1
					FROM	사원_원천징수영수증발급
					WHERE	신청번호 = @신청번호
				)
		BEGIN
			INSERT INTO 사원_원천징수영수증발급
						( 신청일자
						, 발급상태
						, 사원코드
						, 귀속년도
						, 제출처
						, 용도
						, 비고
						, 승인여부
						, 승인일자
						, 승인사원
						, 출력여부
						, 출력일자
						, 불가사유
						, 주민번호비공개
						, 등록사원코드
						, 등록일자
						, 수정사원코드
						, 수정일자
						)
			VALUES		( @신청일자
						, @발급상태
						, @사원코드
						, @귀속년도
						, @제출처
						, @용도
						, @비고
						, @승인여부
						, @승인일자
						, @승인사원
						, @출력여부
						, @출력일자
						, @불가사유
						, CASE WHEN @주민번호비공개 IN ('1','T') THEN 'T' ELSE 'F' END
						, @등록사원코드
						, GETDATE()
						, @등록사원코드
						, GETDATE()
						)
		END
		ELSE
		BEGIN
			UPDATE	사원_원천징수영수증발급
			SET		발급상태		= @발급상태
			,		귀속년도		= @귀속년도
			,		제출처			= @제출처
			,		용도			= @용도
			,		비고			= @비고
			,		승인여부		= @승인여부
			,		승인일자		= CASE WHEN 승인여부 = 'T' THEN GETDATE() ELSE @승인일자 END 
			,		승인사원		= @승인사원
			,		출력여부		= @출력여부
			,		출력일자		= CASE WHEN 출력여부 = 'T' THEN GETDATE() ELSE @출력일자 END 
			,		불가사유		= @불가사유
			,		주민번호비공개	= CASE WHEN @주민번호비공개 IN ('1','T') THEN 'T' ELSE 'F' END
			,		수정사원코드	= @등록사원코드
			,		수정일자		= GETDATE()
			
			WHERE	신청번호 = @신청번호

		END
	END

	ELSE IF @MOD = 'D'
	BEGIN
		DELETE FROM 사원_원천징수영수증발급
		WHERE		신청번호 = @신청번호
	END

END

