-- =============================================
-- Author:		손혜진
-- Create date: 2020.05.12
-- Description:	교육과정이수현황 - 교육일정 리스트
-- =============================================
CREATE PROCEDURE [dbo].[P_점포_교육일정_저장]
  @구분			AS VARCHAR(1)	= ''
, @교육번호		AS BIGINT		= 0
, @교육과정명	AS VARCHAR(200)	= ''
, @교육유형		AS VARCHAR(10)	= ''
, @교육대상		AS VARCHAR(10)	= ''
, @교육시작일	AS VARCHAR(10)	= ''
, @교육종료일	AS VARCHAR(10)	= ''
, @교육등록일	AS VARCHAR(10)	= ''
, @교육시간		AS VARCHAR(20)	= ''
, @교육강사		AS VARCHAR(200)	= ''
, @비고			AS VARCHAR(200)	= ''
, @파일명		AS VARCHAR(100) = ''
, @파일경로		AS VARCHAR(200) = ''
, @등록사원코드 AS VARCHAR(10)  = ''

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @구분 = 'I'
	BEGIN
		UPDATE	A
		SET		교육과정명		= @교육과정명
				, 교육유형		= @교육유형
				, 교육대상		= @교육대상
				, 교육시작일	= @교육시작일
				, 교육종료일	= @교육종료일
				, 교육등록일	= @교육등록일
				, 교육시간		= @교육시간
				, 교육강사		= @교육강사
				, 비고			= @비고
				, 파일명		= @파일명
				, 파일경로		= @파일경로
				, 수정사원코드	= @등록사원코드
				, 수정일자		= GETDATE()
		FROM	점포_교육일정 A
		WHERE	교육번호 = @교육번호

		IF @@ROWCOUNT <> 0 RETURN;
		
		INSERT INTO 점포_교육일정(
			교육과정명, 교육유형, 교육대상, 교육시작일, 교육종료일, 교육등록일
			, 교육시간, 교육강사, 비고, 파일명, 파일경로, 등록사원코드
		)VALUES(
			@교육과정명, @교육유형, @교육대상, @교육시작일, @교육종료일, @교육등록일
			, @교육시간, @교육강사, @비고, @파일명, @파일경로, @등록사원코드
		)

		/**** 세팅 ****/
		
		DECLARE @n재적인원 INT = 0
		,		@n교육번호 INT = 0
		,		@n점포코드 VARCHAR(10) = '';

		SET @n교육번호 = SCOPE_IDENTITY();

		/* 교육대상이 전지점이면 해당시점 협회등록점포 세팅*/
		IF (@교육대상 = '01') BEGIN

			SELECT  COUNT(*) AS 재적인원
			,		지점
			INTO	#재적인원
			FROM	사원마스터V (nolock) A
			WHERE	A.재직여부 IN ('재직','위촉')
			GROUP BY 지점

			SELECT	점포코드
			,		점포명
			,		0 AS 재적인원
			INTO #점포정보
			FROM 점포마스터V (nolock)
			WHERE 협회등록유무 = 'T'
			AND 점포레벨 = '4'

			UPDATE A
			SET 재적인원 = B.재적인원
			FROM #점포정보 AS A
			INNER JOIN #재적인원 AS B ON A.점포코드 = B.지점

			INSERT INTO 점포_교육결과(
				교육번호, 점포코드, 사원코드
				, 재적인원, 교육수료인원
				, 진행상태
				, 등록사원코드, 등록일자, 수정사원코드, 수정일자
			) 
			SELECT @n교육번호, A.점포코드, '점포별'
			, A.재적인원, 0
			, '01'
			, @등록사원코드, GETDATE(), @등록사원코드, GETDATE()
			FROM #점포정보 AS A
			
		END
		/* 교육대상이 관리자면 교육등록일 기준 권한조직이 '본부장, 본부장_계약, 본부장_수수료X, 지점장, 지점장_계약, 지점장_수수료X인 명단 자동 세팅 - 삭제, 추가 가능 */
		IF(@교육대상 = '02') BEGIN

			SELECT	사원코드, 점포코드
			INTO	#사원정보1
			FROM	사원마스터V
			WHERE	권한코드 IN ('00020','00022','00023','00040','00042','00043') --본부장, 본부장_계약, 본부장_수수료X, 지점장, 지점장_계약, 지점장_수수료X
			AND		재직구분 IN ('100','001')
			AND		점포코드 IS NOT NULL 

			INSERT INTO 점포_교육결과(
				교육번호, 사원코드
				, 점포코드
				, 진행상태
				, 등록사원코드, 등록일자, 수정사원코드, 수정일자
			) 
			SELECT @n교육번호, A.사원코드
			, A.점포코드
			, '01'
			, @등록사원코드, GETDATE(), @등록사원코드, GETDATE()
			FROM #사원정보1 AS A
			
		END
		/* 교육등록일 기준 재직구분이 임직원인 명단 자동 세팅 - 삭제, 추가 가능 */
		IF(@교육대상 = '03') BEGIN
			
			SELECT	사원코드, 점포코드
			INTO	#사원정보2
			FROM	사원마스터V
			WHERE	재직구분 = '100'
			AND		점포코드 IS NOT NULL 

			INSERT INTO 점포_교육결과(
				교육번호, 사원코드
				, 점포코드
				, 진행상태
				, 등록사원코드, 등록일자, 수정사원코드, 수정일자
			) 
			SELECT @n교육번호, A.사원코드
			, A.점포코드
			, '01'
			, @등록사원코드, GETDATE(), @등록사원코드, GETDATE()
			FROM #사원정보2 AS A
		END
		

	END

	IF @구분 = 'D'
	BEGIN
		IF EXISTS ( SELECT 'X'
					FROM	점포_교육결과
					WHERE	교육번호 = @교육번호
		)BEGIN
			RAISERROR('사업단/지점 정보가 등록되어있습니다. 정보 삭제 후 진행하세요.',16, 1, '', '', '')
			RETURN
		END
		
		DELETE	A
		FROM	점포_교육일정 A
		WHERE	교육번호 = @교육번호
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
