-- =============================================
-- Author:		김정기
-- Create date: 2019-10-23
-- Description:	제휴사해촉신청서 저장

-- =============================================
CREATE PROCEDURE [dbo].[P_AffiliateCompanyFire_제휴사해촉_저장]
	@구분						VARCHAR(1)	= ''		
	,@그리드구분				VARCHAR(3)	= ''		
														
														
	, @해촉보험사처리_일련번호	INT			= 0			
	, @해촉년월					VARCHAR(6)	= ''		
	, @보험사코드				VARCHAR(10)	= ''		
	, @해촉차수					INT			= 0			
	, @해촉접수명				VARCHAR(100)= ''		
	, @신청시작일자				VARCHAR(8)	= ''		
	, @신청종료일자				VARCHAR(8)	= ''		
	, @비고						VARCHAR(500)= ''		
														
	, @해촉일련번호				INT			= 0			
	, @해촉사원코드				VARCHAR(10)	= ''		
	, @등록구분					VARCHAR(2)	= ''		
	, @제휴사최종해촉일			VARCHAR(8)	= ''		
	, @보험사처리여부			VARCHAR(1)	= ''
	, @처리일자					VARCHAR(8)	= ''

	, @등록사원코드				VARCHAR(10)	= ''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	IF @그리드구분 = 'MST'
	BEGIN
		IF @구분 = 'U'
		BEGIN
			
			UPDATE	A
			SET		해촉접수명		= @해촉접수명
					, 신청시작일자	= @신청시작일자
					, 신청종료일자	= @신청종료일자
					, 비고			= @비고
					, 수정사원코드	= @등록사원코드
					, 수정일자		= GETDATE()
			FROM	사원_해촉자관리_보험사처리 AS A
			WHERE	A.해촉보험사처리_일련번호 = @해촉보험사처리_일련번호
			AND		A.해촉년월 = @해촉년월
			AND		A.보험사코드 = @보험사코드
			AND		A.해촉차수 = @해촉차수

		END -- END OF IF @구분 : 'U'

		IF @구분 = 'I'
		BEGIN

			INSERT INTO 사원_해촉자관리_보험사처리(
				해촉년월, 보험사코드, 해촉차수, 해촉접수명, 신청시작일자, 신청종료일자, 비고, 등록사원코드, 등록일자
			)
			VALUES(
				@해촉년월, @보험사코드, @해촉차수, @해촉접수명, @신청시작일자, @신청종료일자, @비고, @등록사원코드, GETDATE()
			)
			
		END -- END OF IF @구분 : 'I'

		IF @구분 = 'D'
		BEGIN

			DELETE	A
			FROM	사원_해촉자관리_보험사처리 AS A
			WHERE	A.해촉보험사처리_일련번호 = @해촉보험사처리_일련번호
			AND		A.해촉년월 = @해촉년월
			AND		A.보험사코드 = @보험사코드
			AND		A.해촉차수 = @해촉차수
		END

	END


	IF @그리드구분 = 'DT'
	BEGIN
		IF @구분 = 'U'
		BEGIN
			
			IF EXISTS ( SELECT	'X' 
						FROM	사원_해촉자관리_보험사처리_상세
						WHERE	해촉보험사처리_일련번호 = @해촉보험사처리_일련번호
						AND		해촉년월 = @해촉년월
						AND		보험사코드 = @보험사코드
						AND		해촉차수 = @해촉차수
						AND		해촉사원코드 = @해촉사원코드
						AND		보험사처리여부 = 'Y'
			)BEGIN
				RAISERROR('보험사 처리 여부가 완료된 것은 수정할 수 없습니다.',16, 1, '', '', '')
				RETURN;
			END

			UPDATE	A
			SET		제휴사최종해촉일	= @제휴사최종해촉일
					, 보험사처리여부	= @보험사처리여부
					, 처리일자			= @처리일자
					, 수정사원코드		= @등록사원코드
					, 수정일자			= GETDATE()
			FROM	사원_해촉자관리_보험사처리_상세 AS A
			WHERE	해촉보험사처리_일련번호 = @해촉보험사처리_일련번호
			AND		해촉년월 = @해촉년월
			AND		보험사코드 = @보험사코드
			AND		해촉차수 = @해촉차수
			AND		해촉사원코드 = @해촉사원코드

			IF @보험사처리여부 = 'Y'
			BEGIN
				UPDATE	A
				SET		보험사처리여부	= 'Y'
						, 처리일자		= CONVERT(VARCHAR(8),GETDATE(),112)
						, 수정사원코드	= @등록사원코드
						, 수정일자		= GETDATE()
				FROM	사원_해촉자관리_보험사처리_상세 AS A
				WHERE	해촉보험사처리_일련번호 = @해촉보험사처리_일련번호
				AND		해촉년월 = @해촉년월
				AND		보험사코드 = @보험사코드
				AND		해촉차수 = @해촉차수
				AND		해촉사원코드 = @해촉사원코드
			END

		END -- END OF IF @구분 : 'U'

		IF @구분 = 'I'
		BEGIN

			INSERT INTO 사원_해촉자관리_보험사처리_상세(
				해촉보험사처리_일련번호, 해촉년월, 보험사코드, 해촉차수, 해촉사원코드, 등록구분, 제휴사최종해촉일, 보험사처리여부, 처리일자, 등록사원코드, 등록일자
			)
			VALUES(
				@해촉보험사처리_일련번호, @해촉년월, @보험사코드, @해촉차수, @해촉사원코드, @등록구분, @제휴사최종해촉일, @보험사처리여부, @처리일자, @등록사원코드, GETDATE()
			)
			
		END -- END OF IF @구분 : 'I'

		IF @구분 = 'D'
		BEGIN

			IF EXISTS ( SELECT	'X' 
						FROM	사원_해촉자관리_보험사처리_상세
						WHERE	해촉보험사처리_일련번호 = @해촉보험사처리_일련번호
						AND		해촉년월 = @해촉년월
						AND		보험사코드 = @보험사코드
						AND		해촉차수 = @해촉차수
						AND		해촉사원코드 = @해촉사원코드
						AND		보험사처리여부 = 'Y'
			)BEGIN
				RAISERROR('보험사 처리 여부가 완료된 것은 삭제할 수 없습니다.',16, 1, '', '', '')
				RETURN;
			END

			DELETE	A
			FROM	사원_해촉자관리_보험사처리_상세 AS A
			WHERE	해촉보험사처리_일련번호 = @해촉보험사처리_일련번호
			AND		해촉년월 = @해촉년월
			AND		보험사코드 = @보험사코드
			AND		해촉차수 = @해촉차수
			AND		해촉사원코드 = @해촉사원코드
		END -- END OF IF @구분 : 'D'
	END

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
