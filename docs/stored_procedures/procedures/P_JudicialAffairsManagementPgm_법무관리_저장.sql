-- =============================================
-- Author:		박지영
-- Create date: 2019.12.11
-- Description:	법무관리 조회

--exec P_JudicialAffairsManagementPgm_법무관리_저장 'IU','', '20191210',NULL,'이름','111','이름일','이름이','내용','2019-12-10','2019-12-11','02','발신',900,NULL,'비고','admin'
--exec P_JudicialAffairsManagementPgm_법무관리_저장 'D', '14'
--select * from 사원_법무관리
-- =============================================
CREATE PROCEDURE [dbo].[P_JudicialAffairsManagementPgm_법무관리_저장]
@MOD				VARCHAR(2)		= ''
, @일련번호			INT				= 0
, @접수일			VARCHAR(8)		= ''
, @사업단코드		VARCHAR(15)		= ''
, @수신자			VARCHAR(50)		= ''
, @사건번호			VARCHAR(100)	= ''
, @채권자			VARCHAR(50)		= ''
, @채무자			VARCHAR(50)		= ''
, @내용				VARCHAR(100)	= ''
, @압류일			VARCHAR(8)		= ''
, @압류해제일		VARCHAR(8)		= ''
, @구분				VARCHAR(100)	= ''
, @발신처			VARCHAR(100)	= ''
, @금액				NUMERIC(18, 0)	= ''
, @첨부파일			VARCHAR(200)	= ''
, @파일경로			VARCHAR(200)	= ''
, @비고				VARCHAR(1000)	= ''

, @등록수정사원코드	VARCHAR(15)		= ''

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD = 'IU'
	BEGIN
		--수정
		UPDATE	A
		SET		  접수일			= @접수일
				, 사업단코드		= @사업단코드
				, 수신자			= @수신자
				, 사건번호			= @사건번호
				, 채권자			= @채권자
				, 채무자			= @채무자
				, 내용				= @내용
				, 압류일			= @압류일
				, 압류해제일		= @압류해제일
				, 구분				= @구분
				, 발신처			= @발신처
				, 금액				= @금액
				, 첨부파일			= @첨부파일
				, 파일경로			= @파일경로
				, 비고				= @비고
				, 수정사원코드		= @등록수정사원코드
				, 수정일자			= GETDATE()
		FROM	사원_법무관리 AS A
		WHERE	일련번호			= @일련번호	

		-- 등록
		IF @@ROWCOUNT = 0 --수정된 row가 0이라면 insert 한다
		BEGIN
			INSERT INTO 사원_법무관리
						(
						  접수일
						, 사업단코드
						, 수신자
						, 사건번호
						, 채권자
						, 채무자
						, 내용
						, 압류일
						, 압류해제일
						, 구분
						, 발신처
						, 금액
						, 첨부파일
						, 파일경로
						, 비고
						, 등록사원코드
						, 등록일자
						)
			VALUES		(
						  @접수일
						, @사업단코드
						, @수신자
						, @사건번호
						, @채권자
						, @채무자
						, @내용
						, @압류일
						, @압류해제일
						, @구분
						, @발신처
						, @금액
						, @첨부파일
						, @파일경로
						, @비고
						, @등록수정사원코드
						, GETDATE()
						)
		END
	END

	ELSE IF @MOD = 'D'
	BEGIN
		--삭제
		DELETE FROM 사원_법무관리
		WHERE		일련번호		= @일련번호
	END
   
END

