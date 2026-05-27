-- =============================================
-- Author:		김정기
-- Create date: 2019-04-02
-- Description:	QFP_선발관리_저장

-- =============================================
CREATE PROCEDURE [dbo].[P_QfpSelectionMag_QFP선발관리_저장]
	@구분			VARCHAR(1)		= 'I'	
	, @기준년도		VARCHAR(4)	   	= ''
	, @기준반기		VARCHAR(1)		= ''
	, @사원코드		VARCHAR(10)		= ''
	, @위촉차월		INT				= 0
	, @월평균NMC	NUMERIC(18, 0) 	= 0
	, @유지율		NUMERIC(5, 2)	= 0
	, @영윤위결과	VARCHAR(1)		= ''
	, @QFP대상여부	VARCHAR(1)		= ''
	, @등록구분		VARCHAR(1)		= '' -- A:QFP대상자생성 B:수기등록
	, @등록사원코드	VARCHAR(10)		= ''
	, @수정사원코드 VARCHAR(10)		= ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @구분 = 'U'
	BEGIN
		
		-- IF EXISTS ( SELECT	'X' 
		-- 			FROM	사원_블루계약_QFP
		-- 			WHERE	기준년도 = @기준년도
		-- 			AND		기준반기 = @기준반기
		-- 			AND		사원코드 = @사원코드
		-- 			AND		QFP대상여부 = 'Y'
		-- )BEGIN
		-- 	RAISERROR('확정 된 QFP사원은 수정불가능합니다.',16, 1, '', '', '')
		-- 	RETURN;
		-- END

		UPDATE	A
		SET		위촉차월		= @위촉차월
				, 월평균NMC		= @월평균NMC
				, 유지율		= @유지율
				, 영윤위결과	= @영윤위결과
				, QFP대상여부	= @QFP대상여부
				, 수정사원코드	= @수정사원코드
				, 수정일자		= GETDATE()
		FROM	사원_블루계약_QFP AS A
		WHERE	기준년도 = @기준년도
		AND		기준반기 = @기준반기
		AND		사원코드 = @사원코드

	END

	IF @구분 = 'I'
	BEGIN

		IF EXISTS ( SELECT	'X' 
					FROM	사원_블루계약_QFP
					WHERE	기준년도 = @기준년도
					AND		기준반기 = @기준반기
					AND		사원코드 = @사원코드
		)BEGIN
			RAISERROR('등록된 QFP사원이 있습니다.',16, 1, '', '', '')
			RETURN;
		END

		INSERT INTO 사원_블루계약_QFP(
			기준년도, 기준반기, 사원코드, 위촉차월, 월평균NMC, 유지율, 영윤위결과, QFP대상여부, 등록구분, 등록사원코드, 수정사원코드
		)
		VALUES(
			@기준년도, @기준반기, @사원코드, @위촉차월, @월평균NMC, @유지율, @영윤위결과, @QFP대상여부, @등록구분, @등록사원코드, @수정사원코드
		)
		
	END -- END OF IF @구분 : @@ROWCOUNT

	IF @구분 = 'D'
	BEGIN
		DELETE	A
		FROM	사원_블루계약_QFP AS A
		WHERE	기준년도 = @기준년도
		AND		기준반기 = @기준반기
		AND		사원코드 = @사원코드
    END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
