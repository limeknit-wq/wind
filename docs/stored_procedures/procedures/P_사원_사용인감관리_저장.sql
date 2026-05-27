-- =============================================
-- Author:		손혜진
-- Create date: 2019.11.15
-- Description:	사원_사용인감관리_저장
-- =============================================
CREATE PROCEDURE [dbo].[P_사원_사용인감관리_저장]
  @작업구분			AS VARCHAR(1)	= ''	
, @관리번호			AS VARCHAR(10)	= ''
, @사업단고유코드	AS VARCHAR(10)	= ''
, @사원코드			AS VARCHAR(10)	= ''
, @동의서제출		AS VARCHAR(1)	= ''
, @인감등록일자		AS VARCHAR(10)  = ''
, @폐기일자			AS VARCHAR(10)	= ''
, @폐기사유			AS VARCHAR(200)	= ''
, @인감파일명		AS VARCHAR(100)	= ''
, @용도_은행		AS VARCHAR(1)	= ''
, @용도_인사		AS VARCHAR(1)	= ''
, @용도_계약		AS VARCHAR(1)	= ''
, @용도_대내		AS VARCHAR(1)	= ''
, @용도_지배인		AS VARCHAR(1)	= ''
, @인감종류			AS VARCHAR(10)	= ''
, @신고처			AS VARCHAR(10)	= ''
, @비고				AS VARCHAR(200)	= ''
, @등록사원코드		AS VARCHAR(10)  = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @작업구분 = 'I'
	BEGIN

		SET @용도_은행	 = CASE WHEN ISNULL(@용도_은행,'0')		= '1' THEN 'T' ELSE 'F' END;
		SET @용도_인사	 = CASE WHEN ISNULL(@용도_인사,'0')		= '1' THEN 'T' ELSE 'F' END;
		SET @용도_계약	 = CASE WHEN ISNULL(@용도_계약,'0')		= '1' THEN 'T' ELSE 'F' END;
		SET @용도_대내	 = CASE WHEN ISNULL(@용도_대내,'0')		= '1' THEN 'T' ELSE 'F' END;
		SET @용도_지배인 = CASE WHEN ISNULL(@용도_지배인,'0')	= '1' THEN 'T' ELSE 'F' END;

		UPDATE	A
		SET		  동의서제출		= @동의서제출
				, 인감등록일자		= @인감등록일자
				, 폐기일자			= @폐기일자
				, 폐기사유			= @폐기사유
				, 인감파일명			= @인감파일명
				, 용도_은행			= @용도_은행
				, 용도_인사			= @용도_인사
				, 용도_계약			= @용도_계약
				, 용도_대내			= @용도_대내
				, 용도_지배인		= @용도_지배인
				, 인감종류			= @인감종류
				, 신고처			= @신고처
				, 비고				= @비고
				, 수정사원코드		= @등록사원코드
				, 수정일자			= GETDATE()
		FROM	사원_사용인감관리 A
		WHERE	관리번호 = @관리번호

		IF @@ROWCOUNT = 0
		BEGIN
			
			SELECT	@사업단고유코드 = 사업단고유코드
			FROM	사원마스터V A
			INNER JOIN
					점포마스터 B
			ON		A.사업단 = B.점포코드
			AND		CONVERT(VARCHAR(10),GETDATE(),112) BETWEEN 개설일자 AND 폐쇄일자
			WHERE	A.사원코드 = @사원코드

			IF ISNULL(@사업단고유코드,'') = ''
			BEGIN
				RAISERROR('해당 사원 조직의 사업단고유코드가 없습니다. 해당 조직의 사업단고유코드를 등록 후 재등록하세요.',16, 1, '', '', '') 
				RETURN;
			END

			DECLARE @maxNum int = 0;

			SET @maxNum = ISNULL((SELECT MAX(CONVERT(INT,RIGHT(관리번호,3))) 
								  FROM	사원_사용인감관리
								  WHERE	사업단고유코드 = @사업단고유코드),0)+1

			IF @maxNum > 999
			BEGIN
				RAISERROR('관리번호가 최대 999를 초과하였습니다.! 등록불가',16, 1, '', '', '') 
				RETURN;
			END

			SET @관리번호 = @사업단고유코드+'-'+RIGHT('000'+CONVERT(VARCHAR(3),@maxNum),4)
			
			INSERT INTO 사원_사용인감관리(
				관리번호, 사업단고유코드, 사원코드, 동의서제출, 인감등록일자, 폐기일자, 폐기사유, 인감파일명
				, 용도_은행, 용도_인사, 용도_계약, 용도_대내, 용도_지배인, 인감종류, 신고처
				, 비고, 등록사원코드
			)VALUES(
				  @관리번호, @사업단고유코드, @사원코드, @동의서제출, @인감등록일자, @폐기일자, @폐기사유, @인감파일명
				, @용도_은행, @용도_인사, @용도_계약, @용도_대내, @용도_지배인, @인감종류, @신고처
				, @비고, @등록사원코드
			)
		END
	END

	IF @작업구분 = 'D'
	BEGIN
		DELETE	A
		FROM	사원_사용인감관리 A
		WHERE	관리번호 = @관리번호
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


END
