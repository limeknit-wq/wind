-- =============================================
-- Author:      김정기
-- Create date: 2019.03.28
-- Description: 내근사원 관리 - 휴가저장


-- select * from 사원_상세1 where 내근여부 = 'T'

-- =============================================
CREATE PROCEDURE [dbo].[P_MyVacationMag_휴가신청_저장]		--	exec P_MyVacationMag_휴가신청_저장 
	@구분			VARCHAR(1)	= 'I'						--	'I'
	, @휴가일련번호 INT			= 0							--	,0
	, @신청일자		VARCHAR(8)	= ''						--	,N'20191010'
	, @사원코드		VARCHAR(10)	= ''						--	,N'000002'
	, @휴가구분		VARCHAR(1)	= ''						--	,N'C'
	, @휴가시작일자	VARCHAR(8)	= ''						--	,N'20191010'
	, @휴가종료일자	VARCHAR(8)	= ''						--	,N'20191010'
	, @휴가기간		NUMERIC(2, 1) = 0						--	,0.5
	, @승인상태		VARCHAR(3)	= ''						--	,N'01'
	, @승인일자		VARCHAR(10)	= ''						--	,NULL
	, @승인자		VARCHAR(10)	= ''						--	,NULL
	, @비고			VARCHAR(100) = ''						--	,N'오후반차'
	, @등록사원코드 VARCHAR(10)  = ''						--	,N'000002'
	, @수정사원코드 VARCHAR(10)	 = ''						--	,N'000002'
AS
BEGIN
    SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE
		@연차			FLOAT = 0
		,@복리			FLOAT = 0
		,@사용연차		FLOAT = 0
		,@사용연차2		FLOAT = 0
		,@사용복리		FLOAT = 0
		,@사용복리2		FLOAT = 0
		,@남은연차		FLOAT = 0
		,@남은복리		FLOAT = 0
		,@연차사원코드	VARCHAR(10) = ''
		,@복리사원코드	VARCHAR(10) = ''
		,@현재년도		VARCHAR(4) = ''
		,@MSG			VARCHAR(100) = ''

	SET @현재년도 = CONVERT(VARCHAR(4),GETDATE(),112)

	SELECT	@연차 = 연차
			,@복리 = 복리
	FROM	사원_휴가이력 (NOLOCK)
	WHERE	대상년도 = LEFT(@휴가시작일자,4)
	AND		사원코드 = @사원코드

	SELECT	@사용연차2 = 사용연차
			,@사용복리2 = 사용복리
	FROM	사원_휴가이력 (NOLOCK)
	WHERE	대상년도 = LEFT(@휴가시작일자,4)
	AND		사원코드 = @사원코드	

	SELECT	@연차사원코드 = 사원코드
			,@사용연차 = SUM(휴가기간)
	FROM	사원_휴가신청 (NOLOCK)
	WHERE	LEFT(휴가시작일자,4) = LEFT(@휴가시작일자,4)
	AND		사원코드 = @사원코드
	AND		휴가구분 IN ('A','C')
	AND		승인상태 = '02' --승인
	GROUP BY 사원코드

	SELECT	@복리사원코드 = 사원코드
			,@사용복리 = SUM(휴가기간)
	FROM	사원_휴가신청 (NOLOCK)
	WHERE	LEFT(휴가시작일자,4) = LEFT(@휴가시작일자,4)
	AND		사원코드 = @사원코드
	AND		휴가구분 = 'B'
	AND		승인상태 = '02' --승인
	GROUP BY 사원코드

	SET	@남은연차 = (ISNULL(@연차,0) - ISNULL(@사용연차+@사용연차2, 0))
	SET	@남은복리 = (ISNULL(@복리,0) - ISNULL(@사용복리+@사용복리2, 0))

	IF @구분 = 'U'
	BEGIN
		IF LEFT(@휴가시작일자,4) <> LEFT(@휴가종료일자,4)
		BEGIN
			RAISERROR('"휴가시작일자" 와 "휴가종료일자" 년도가 동일하게 등록해야합니다.',16, 1, '', '', '')
			RETURN;
		END

		IF @현재년도 <> LEFT(@휴가시작일자,4) OR @현재년도 <> LEFT(@휴가종료일자,4)
		BEGIN
			RAISERROR('명년 휴가 또는 정기일수가 생성되지않았습니다. 담당부서로 연락바랍니다.',16, 1, '', '', '')
			RETURN;
		END
				

		IF @휴가구분 = 'A' -- A : 연차
		BEGIN 

			IF @휴가기간 > @남은연차
			BEGIN
				RAISERROR('남은연차를 초과하였습니다.',16, 1, '', '', '')
				RETURN;
			END

		END 
		ELSE IF @휴가구분 = 'C' -- C : 반차
		BEGIN

			IF @휴가시작일자 <> @휴가종료일자
			BEGIN
				RAISERROR('반차는 "휴가시작일자" 와 "휴가종료일자" 가 동일하게 등록해야합니다.',16, 1, '', '', '')
				RETURN;
			END

			IF @휴가기간 > @남은연차 AND 0 > @남은복리
			BEGIN
				RAISERROR('남은연차를 초과하였습니다.',16, 1, '', '', '')
				RETURN;
			END


			IF @휴가기간 > @남은복리 AND 0 > @남은연차
			BEGIN
				RAISERROR('남은정기를 초과하였습니다.',16, 1, '', '', '')
				RETURN;
			END

			--IF @남은복리 <= 0
			--BEGIN
			--	RAISERROR('사용복리일수를 모두사용하였습니다. "복리"를 사용할수없습니다.',16, 1, '', '', '')
			--	RETURN;
			--END

		END ELSE -- B : 복리
		BEGIN

			IF @휴가기간 > @남은복리
			BEGIN
				RAISERROR('남은정기를 초과하였습니다.',16, 1, '', '', '')
				RETURN;
			END

		END

		IF EXISTS ( SELECT	'X' 
					FROM	사원_휴가신청
					WHERE	휴가일련번호 = @휴가일련번호
					AND		신청일자 = @신청일자
					AND		사원코드 = @사원코드
					AND		휴가구분 = @휴가구분
					AND		승인상태 = '02'
		)BEGIN
			RAISERROR('승인 된 사원은 수정불가능합니다.',16, 1, '', '', '')
			RETURN;
		END

		UPDATE	A
		SET		휴가시작일자	= @휴가시작일자
				, 휴가종료일자	= @휴가종료일자
				, 휴가기간		= @휴가기간
				, 비고			= @비고
				, 수정사원코드	= @수정사원코드
				, 수정일자		= GETDATE()
		FROM	사원_휴가신청 AS A
		WHERE	휴가일련번호 = @휴가일련번호
		AND		신청일자 = @신청일자
		AND		사원코드 = @사원코드
		AND		휴가구분 = @휴가구분

		IF @승인상태 = '03' --반려
		BEGIN
			UPDATE	A
			SET		승인상태		= '03'
					, 승인일자		= CONVERT(VARCHAR(8),GETDATE(),112)
					, 승인자		= @수정사원코드
			FROM	사원_휴가신청 AS A
			WHERE	휴가일련번호 = @휴가일련번호
			AND		신청일자 = @신청일자
			AND		사원코드 = @사원코드
			AND		휴가구분 = @휴가구분
		END

		IF @승인상태 = '02' --승인
		BEGIN
			UPDATE	A
			SET		승인상태		= '02'
					, 승인일자		= CONVERT(VARCHAR(8),GETDATE(),112)
					, 승인자		= @수정사원코드
			FROM	사원_휴가신청 AS A
			WHERE	휴가일련번호 = @휴가일련번호
			AND		신청일자 = @신청일자
			AND		사원코드 = @사원코드
			AND		휴가구분 = @휴가구분
		END

	END -- END OF IF @구분 : 'U'

	IF @구분 = 'I'
	BEGIN
		IF LEFT(@휴가시작일자,4) <> LEFT(@휴가종료일자,4)
		BEGIN
			RAISERROR('"휴가시작일자" 와 "휴가종료일자" 년도가 동일하게 등록해야합니다.',16, 1, '', '', '')
			RETURN;
		END

		IF @현재년도 <> LEFT(@휴가시작일자,4) OR @현재년도 <> LEFT(@휴가종료일자,4)
		BEGIN
			RAISERROR('명년 휴가 또는 정기일수가 생성되지않았습니다. 담당부서로 연락바랍니다.',16, 1, '', '', '')
			RETURN;
		END
		

		IF @휴가구분 = 'A' -- A : 연차
		BEGIN 

			IF @휴가기간 > @남은연차
			BEGIN
				RAISERROR('남은연차를 초과하였습니다.',16, 1, '', '', '')
				RETURN;
			END

		END 
		ELSE IF @휴가구분 = 'C' -- C : 반차
		BEGIN

			IF @휴가시작일자 <> @휴가종료일자
			BEGIN
				RAISERROR('반차는 "휴가시작일자" 와 "휴가종료일자" 가 동일하게 등록해야합니다.',16, 1, '', '', '')
				RETURN;
			END

			IF @휴가기간 > @남은연차 AND 0 > @남은복리
			BEGIN
				RAISERROR('남은연차를 초과하였습니다.',16, 1, '', '', '')
				RETURN;
			END


			IF @휴가기간 > @남은복리 AND 0 > @남은연차
			BEGIN
				RAISERROR('남은정기를 초과하였습니다.',16, 1, '', '', '')
				RETURN;
			END

			--IF @남은복리 <= 0
			--BEGIN
			--	RAISERROR('사용복리일수를 모두사용하였습니다. "복리"를 사용할수없습니다.',16, 1, '', '', '')
			--	RETURN;
			--END

		END ELSE -- B : 복리
		BEGIN

			IF @휴가기간 > @남은복리
			BEGIN
				RAISERROR('남은정기를 초과하였습니다.',16, 1, '', '', '')
				RETURN;
			END

		END

		INSERT INTO 사원_휴가신청(
			신청일자, 사원코드, 휴가구분, 휴가시작일자, 휴가종료일자, 휴가기간
			, 승인상태, 승인일자, 승인자, 비고, 등록사원코드, 수정사원코드
		)
		VALUES(
			@신청일자, @사원코드, @휴가구분, @휴가시작일자, @휴가종료일자, @휴가기간
			, @승인상태, '', '', @비고, @등록사원코드, @수정사원코드
		)
		
	END -- END OF IF @구분 : 'I'

	IF @구분 = 'D'
	BEGIN
	
		SET @MSG = '현재 : '+@현재년도+'년도 이기때문에 과거 데이터를 지울수없습니다.'

		IF @현재년도 <> LEFT(@휴가시작일자,4)
		BEGIN
			RAISERROR(@MSG,16, 1, '', '', '')
			RETURN;
		END

		DELETE	A
		FROM	사원_휴가신청 AS A
		WHERE	휴가일련번호 = @휴가일련번호
		AND		신청일자 = @신청일자
		AND		사원코드 = @사원코드
		AND		휴가구분 = @휴가구분
	END
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
