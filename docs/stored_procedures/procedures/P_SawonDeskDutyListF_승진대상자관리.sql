-- =============================================
-- Author:		김정기
-- Create date: 2019.01.28
-- Description:	내근자관리_승진대상자관리TAB
-- delete from 사원_내근_승진대상자관리 where 사원코드 = 'test12' and 승진일자 = '20190701'
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonDeskDutyListF_승진대상자관리]		
	@구분				VARCHAR(1)	= ''						
	,@사원코드			VARCHAR(10) = ''						
	, @승진구분			varchar(10)	= '' 						
	, @직책코드			VARCHAR(10)	= '' 						
	, @승진일자			VARCHAR(8)	= '' 						
	, @차기승진예상년월 VARCHAR(6)  = '' 						
	, @등록사원코드		VARCHAR(10) = ''						
	, @수정사원코드		VARCHAR(10) = ''						
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @구분 = 'S'
	BEGIN
		SELECT	A.사원코드
				, B.사원명
				, B.본부명
				, B.지점명
				, B.입사일자
				, B.연차
				, B.직군코드
				, A.직책코드 AS 직책코드
				, B.직책 AS 직책명
				--, (SELECT 재직상태 FROM 사원_내근상세정보V WHERE 사원코드 = A.사원코드) AS 내근재직상태
				, C.형태
				, A.승진구분
				, A.승진일자
				, A.차기승진예상년월
		FROM	사원_내근_승진대상자관리 AS A (NOLOCK)
		INNER JOIN
				사원마스터V AS B (NOLOCK)
		ON		A.사원코드 = B.사원코드
		LEFT OUTER JOIN
				사원_내근상세정보V AS C (NOLOCK)
		ON		A.사원코드 = C.사원코드
		WHERE	A.사원코드 = @사원코드
	END

	IF @구분 = 'I'
	BEGIN

		UPDATE	A
		SET		승진일자			= @승진일자
				, 차기승진예상년월	= @차기승진예상년월
				, 수정사원코드		= @수정사원코드
				, 수정일자			= GETDATE()
		FROM	사원_내근_승진대상자관리 AS A (NOLOCK)
		WHERE	사원코드 = @사원코드
		AND		승진구분 = @승진구분
		--AND		승진일자 = @승진일자

		IF @@ROWCOUNT <= 0
		BEGIN
			IF EXISTS ( SELECT	'X' 
						FROM	사원_내근_승진대상자관리 (NOLOCK)
						WHERE	사원코드 = @사원코드
						AND		승진구분 = @승진구분
						--AND		승진일자 = @승진일자
			)BEGIN
						RAISERROR('이미 등록 된 승진일자입니다...',16, 1, '', '', '')
						RETURN;
			END

			INSERT INTO 사원_내근_승진대상자관리(
				사원코드, 승진구분, 직책코드, 승진일자, 차기승진예상년월, 등록사원코드, 수정사원코드
			)
			VALUES(
				@사원코드, @승진구분, @직책코드, @승진일자, @차기승진예상년월, @등록사원코드, @수정사원코드
			)

			--승진시 사원마스터 UPDATE
			UPDATE	A
			SET		직책코드 = @승진구분
					,수정사원코드 = @등록사원코드
					,수정일자 = GETDATE()
			FROM	사원마스터$$ AS A
			WHERE	사원코드 = @사원코드
		END
	END

	IF @구분 = 'D'
	BEGIN
		DELETE	A
		FROM	사원_내근_승진대상자관리 AS A (NOLOCK)
		WHERE	사원코드 = @사원코드
		AND		승진구분 = @승진구분
		--AND		승진일자 = @승진일자
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
