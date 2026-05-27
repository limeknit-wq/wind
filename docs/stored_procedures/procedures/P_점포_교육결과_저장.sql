-- =============================================
-- Author:		손혜진
-- Create date: 2020.05.12
-- Description:	교육과정이수현황 - 교육일정 리스트
-- =============================================
CREATE PROCEDURE [dbo].[P_점포_교육결과_저장]
  @구분			AS VARCHAR(1)	= ''
, @교육번호		AS BIGINT		= 0
, @점포코드		AS VARCHAR(10)	= ''
, @재적인원		AS INT			= 0
, @교육수료인원 AS INT			= 0
, @파일명		AS VARCHAR(200)	= ''
, @비고			AS VARCHAR(200)	= ''
, @사원코드		AS VARCHAR(10)	= ''
, @교육완료일	AS VARCHAR(8)	= ''
, @진행상태		AS VARCHAR(2)	= ''
, @등록사원코드 AS VARCHAR(10)  = ''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE @교육대상 VARCHAR(2)
	SELECT @교육대상 = 교육대상 FROM 점포_교육일정 WHERE 교육번호 = @교육번호

	IF @구분 = 'I'
	BEGIN
		IF @교육대상 <> '01' BEGIN
			SELECT @점포코드 = 점포코드 FROM 사원마스터 WHERE 사원코드 = @사원코드
		END
		IF @교육대상 = '01' BEGIN
			SELECT @사원코드 = '점포별'
		END

		IF @교육대상 = '01' AND ISNULL(@점포코드,'') IN ('0000000000','')
		BEGIN
			RAISERROR('조직정보는 필수항목 입니다.',16, 1, '', '', '')
			RETURN
		END
		IF @교육대상 <> '01' AND ISNULL(@사원코드,'') IN ('')
		BEGIN
			RAISERROR('사원정보는 필수항목 입니다.',16, 1, '', '', '')
			RETURN
		END
		IF @교육대상 = '01' AND EXISTS ( SELECT 'X'
					FROM	점포_교육결과
					WHERE	교육번호 = @교육번호
					AND		점포코드 = @점포코드
		) BEGIN
			RAISERROR('해당 조직은 이미 교육 정보가 등록되었습니다.',16, 1, '', '', '')
			RETURN
		END
		
		DECLARE @n재적인원 INT = 0;
		
		IF @교육대상 <> '01' BEGIN

			SELECT  @n재적인원 = COUNT(*)
			FROM	사원마스터V A
			INNER JOIN
					F_ORG_TopDown(@점포코드) B
			ON		A.직상점포코드 = B.점포코드
			WHERE	A.재직여부 IN ('재직','위촉')
		END

		INSERT INTO 점포_교육결과(
			교육번호, 점포코드, 재적인원, 교육수료인원, 파일명
			, 사원코드 , 교육완료일
			, 진행상태
			, 비고, 등록사원코드
		)VALUES(
			@교육번호, @점포코드, @n재적인원, @교육수료인원, @파일명
			, @사원코드 ,@교육완료일
			, @진행상태
			, @비고, @등록사원코드
		)
	END
	
	IF @구분 = 'U'
	BEGIN
		DECLARE @수정사원_권한	VARCHAR(8)
		,		@본사승인일자	VARCHAR(8) 
		,		@구_진행상태	VARCHAR(2)
		SELECT @수정사원_권한 = 조직권한코드 FROM 사원마스터V WHERE 사원코드 = @등록사원코드
		SELECT @구_진행상태 = 진행상태 FROM 점포_교육결과
		WHERE	교육번호 = @교육번호
		AND		점포코드 = @점포코드
		AND		사원코드 = @사원코드

		/* 승인시 승인완료일 세팅 */
		IF (@구_진행상태 <> '03' AND @진행상태 = '03') BEGIN 
			SET @본사승인일자 = CONVERT(VARCHAR(8),GETDATE(),112)
		END
		ELSE BEGIN
			SELECT @본사승인일자 = 본사승인일자
			FROM 점포_교육결과
			WHERE	교육번호 = @교육번호
			AND		점포코드 = @점포코드
			AND		사원코드 = @사원코드
		END

		UPDATE	A
		SET		  재적인원		= @재적인원
				, 교육수료인원	= @교육수료인원
				, 파일명		= @파일명
				, 비고			= @비고
				, 사원코드		= @사원코드
				, 교육완료일	= @교육완료일
				, 진행상태		= @진행상태
				, 본사승인일자	= @본사승인일자
				, 수정사원코드	= @등록사원코드
				, 수정일자		= GETDATE()
		FROM	점포_교육결과 A
		WHERE	교육번호 = @교육번호
		AND		점포코드 = @점포코드
		AND		사원코드 = @사원코드

		/* 교육대상 전지점(01) : 교육중일때 파일과 수료인원이 등록되면 진행상태 본사검토... */
		IF (@교육대상 = '01' AND @진행상태 = '01' AND @구_진행상태 = '01' AND ISNULL(@파일명,'')<>'' AND ISNULL(@교육수료인원,0) <> 0) BEGIN
			UPDATE	A
			SET		진행상태		= '02'
			FROM	점포_교육결과 A
			WHERE	교육번호 = @교육번호
			AND		점포코드 = @점포코드
			AND		사원코드 = @사원코드
		END

		/* 교육대상 관리자/대상자/임직원 : 교육완료일 등록 시 진행상태 본사검토로 변경... */
		IF (@교육대상 <> '01' AND @진행상태 = '01' AND @구_진행상태 = '01' AND ISNULL(@교육완료일,'') <> '') BEGIN
			UPDATE	A
			SET		진행상태		= '02'
			FROM	점포_교육결과 A
			WHERE	교육번호 = @교육번호
			AND		점포코드 = @점포코드
			AND		사원코드 = @사원코드
		END


	END

	IF @구분 = 'D'
	BEGIN
		DELETE	A
		FROM	점포_교육결과 A
		WHERE	교육번호 = @교육번호
		AND		점포코드 = @점포코드
		AND		사원코드 = @사원코드
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


END
