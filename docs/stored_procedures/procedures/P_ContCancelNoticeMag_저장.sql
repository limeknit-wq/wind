-- =============================================
-- Author:		김정기
-- Create date: 2019.01.25
-- Description:	계약해지통보관리

-- 김인철이사님 = 직책변경이력,점포변경이력 추가 필요합니다.

 -- select * From 사원_계약해지통보 where 사원코드 = '001506'
  
-- =============================================
CREATE PROCEDURE [dbo].[P_ContCancelNoticeMag_저장]		
	 @구분				VARCHAR(2)	= 'I'				
	, @기준년월			VARCHAR(6)	= ''				
	, @사원코드			VARCHAR(10)	= ''				
	, @해촉예정일		VARCHAR(8)	= ''				
	, @소명일			VARCHAR(8)	= ''				
	, @해지통보사유		VARCHAR(2)	= ''				
	, @상태				VARCHAR(2)	= ''				
	, @등록구분			VARCHAR(20)	= ''				
	, @승인사원코드		VARCHAR(10) = ''				
	, @해지승인일자		VARCHAR(10)	= ''				
	, @발행여부			VARCHAR(1)	= ''				
	, @발행일자			VARCHAR(10)	= ''				
	, @발행자_사원코드	VARCHAR(10)	= ''				
	, @인사반영여부		VARCHAR(1)	= ''				
	, @등록사원코드		VARCHAR(10)	= ''				
	, @수정사원코드		VARCHAR(10)	= ''				

AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SET @기준년월		 = ISNULL(@기준년월			,'')
	SET @사원코드		 = ISNULL(@사원코드			,'')
	SET @해촉예정일		 = ISNULL(@해촉예정일		,'')
	SET @소명일			 = ISNULL(@소명일			,'')
	SET @해지통보사유	 = ISNULL(@해지통보사유		,'')
	SET @상태			 = ISNULL(@상태				,'')
	SET @등록구분		 = ISNULL(@등록구분			,'')
	SET @승인사원코드	 = ISNULL(@승인사원코드		,'')
	SET @해지승인일자	 = ISNULL(@해지승인일자		,'')
	SET @발행여부		 = ISNULL(@발행여부			,'')
	SET @발행일자		 = ISNULL(@발행일자			,'')
	SET @발행자_사원코드 = ISNULL(@발행자_사원코드	,'')
	SET @인사반영여부	 = ISNULL(@인사반영여부		,'')
	
	IF @구분 = 'U'
	BEGIN
		
		IF EXISTS ( SELECT	'X' 
					FROM	사원_계약해지통보
					WHERE	기준년월 = @기준년월
					AND		사원코드 = @사원코드
					AND		상태 = '02'
					AND		발행자_사원코드 <> ''
		)BEGIN
			RAISERROR('승인 된 사원은 수정불가능합니다.',16, 1, '', '', '')
			RETURN;
		END
		
		UPDATE	A
		SET		해촉예정일			= @해촉예정일
				, 소명일			= @소명일
				, 해지통보사유		= @해지통보사유
				, 상태				= @상태
				, 등록구분			= @등록구분
				--, 승인사원코드		= @승인사원코드
				--, 해지승인일자		= @해지승인일자
				--, 발행여부			= @발행여부
				--, 발행일자			= @발행일자
				--, 발행자_사원코드	= @발행자_사원코드
				, 인사반영여부		= @인사반영여부
				, 수정사원코드		= @수정사원코드
				, 수정일자			= GETDATE()
		FROM	사원_계약해지통보 AS A
		WHERE	기준년월 = @기준년월
		AND		사원코드 = @사원코드

		IF @상태 = '02'
		BEGIN
			UPDATE	A
			SET		상태			= '02'
					, 승인사원코드	= @수정사원코드
					, 해지승인일자	= CONVERT(VARCHAR(8),GETDATE(),112)
					, 수정사원코드	= @수정사원코드
					, 수정일자		= GETDATE()
			FROM	사원_계약해지통보 AS A
			WHERE	기준년월 = @기준년월
			AND		사원코드 = @사원코드

			IF @발행여부 = 'Y'
			BEGIN		
				IF EXISTS ( SELECT	'X' 
							FROM	사원_계약해지통보
							WHERE	기준년월 = @기준년월
							AND		사원코드 = @사원코드
							AND		상태 <> '02'
				)BEGIN
					RAISERROR('승인 되지않은 사원입니다..',16, 1, '', '', '')
					RETURN;
				END

				BEGIN
					UPDATE	A
					SET		발행여부			= @발행여부
							, 발행일자			= CONVERT(VARCHAR(8),GETDATE(),112)
							, 발행자_사원코드	= @수정사원코드
							, 수정사원코드		= @수정사원코드
							, 수정일자			= GETDATE()
					FROM	사원_계약해지통보 AS A
					WHERE	기준년월 = @기준년월
					AND		사원코드 = @사원코드
				END
			END
		END
		
	END -- END OF IF @구분 : 'U'

	--IF @구분 = 'U2'
	--BEGIN
	--
	--
	--END -- END OF IF @구분 : 'U2'

	IF @구분 = 'I'
	BEGIN
		
		IF EXISTS ( SELECT	'X' 
					FROM	사원_계약해지통보
					WHERE	기준년월 = @기준년월
					AND		사원코드 = @사원코드
		)BEGIN
			RAISERROR('기준년월이 동일한 사원이 있습니다.',16, 1, '', '', '')
			RETURN;
		END

		INSERT INTO 사원_계약해지통보(
			기준년월, 사원코드, 해촉예정일, 소명일, 해지통보사유, 상태, 등록구분, 승인사원코드, 해지승인일자
			, 발행여부, 발행일자, 발행자_사원코드, 인사반영여부, 등록사원코드, 수정사원코드
		)
		VALUES(
			@기준년월, @사원코드, @해촉예정일, @소명일, @해지통보사유, @상태, @등록구분, '', ''
			, @발행여부, '', '', @인사반영여부, @등록사원코드, @수정사원코드
		)
		
	END -- END OF IF @구분 : 'I'

	IF @구분 = 'D'
	BEGIN
		IF EXISTS ( SELECT	'X' 
					FROM	사원_계약해지통보 AS A
					WHERE	기준년월 = @기준년월
					AND		사원코드 = @사원코드
					AND		상태 = '02'
		)BEGIN
			RAISERROR('승인 된 사원은 삭제불가능합니다.',16, 1, '', '', '')
			RETURN;
		END

		DELETE	A
		FROM	사원_계약해지통보 AS A
		WHERE	기준년월 = @기준년월
		AND		사원코드 = @사원코드
    END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
