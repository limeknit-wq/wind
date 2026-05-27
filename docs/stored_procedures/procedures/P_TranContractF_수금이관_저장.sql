



-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.04.19
-- Description:	수금이관 저장

-- =============================================
CREATE PROCEDURE [dbo].[P_TranContractF_수금이관_저장]
@MOD						AS VARCHAR(2)
, @보험사코드				AS VARCHAR(20)
, @증권번호					AS VARCHAR(50)
, @이관구분					AS VARCHAR(20)	--A:본사DATE, B:사업단DATE
, @이관수금사원코드			AS VARCHAR(10)	--이전수금사원코드
, @이관할수금사원코드		AS VARCHAR(10)	--최종수금사원코드
, @이관일자					AS VARCHAR(8)
, @이관사유					AS VARCHAR(200) --IS195(수금이관사유) : 01:퇴사, 02:해촉, 03:조직변경, 04:외부기관이관
, @등록사원코드				AS VARCHAR(20)
		


AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	declare 
		@error varchar(200) = ''

	IF @MOD = 'IU'
	BEGIN
	
		IF @이관할수금사원코드 = ''
		BEGIN
				SET @error = '이관 할 수금사원이 없어서, 저장 하실 수 없습니다.'
				RAISERROR(@error,16,1)
				RETURN -1
		END
		
		IF NOT EXISTS(	SELECT	'X'
						FROM	사원_사용인코드
						WHERE	보험사코드	= @보험사코드
						AND		사원코드	= @이관할수금사원코드
						AND		CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN 위촉일자 AND 해촉일자
		)
		BEGIN
			SET @error = '(변경) 수금사원의 해당 설계사코드가 없습니다.'
			RAISERROR(@error,16,1)
		END

		IF @이관구분 = 'A' -- 본사DATE
		BEGIN
			--수수료 공유자 사번 update
			UPDATE	A
			SET		수금사원코드	= @이관할수금사원코드
					,수정자			= @등록사원코드
					,수정일자		= GETDATE()
			FROM	수수료공유자 AS A
			WHERE	보험사코드   = @보험사코드
			AND		증권번호     = @증권번호 
			AND		수금사원코드 = @이관수금사원코드

			--계약정보  
			UPDATE	A
			SET		수금사원코드	= @이관할수금사원코드
					, 수정사원코드	= @등록사원코드
					, 수정일자		= GETDATE()
			FROM	계약마스터 AS A
			WHERE	보험사코드 = @보험사코드
			AND		증권번호	 = @증권번호
		 
			--이관 이력 등록	
			INSERT INTO	계약마스터_수금이관이력	( 
				보험사코드	, 증권번호	, 이관구분		, 이전수금사원코드, 최종수금사원코드
				, 이관일자	, 이관사유	, 등록사원코드	, 등록일자
			) VALUES (
				@보험사코드	, @증권번호	, 'A'			, @이관수금사원코드	, @이관할수금사원코드
				, @이관일자	, @이관사유	, @등록사원코드	, GETDATE()
			)

		END ELSE -- 사업단DATE
		BEGIN
			----수수료 공유자 사번 update
			--UPDATE	A
			--SET		수금사원코드	= @이관할수금사원코드
			--		,수정자			= @등록사원코드
			--		,수정일자		= GETDATE()
			--FROM	수수료공유자 AS A
			--WHERE	보험사코드   = @보험사코드
			--  and	증권번호     = @증권번호 
			--  and	수금사원코드 = @이관수금사원코드

			--계약정보  
			UPDATE	A
			SET		수금사원코드	= @이관할수금사원코드
					, 수정자		= @등록사원코드
					, 수정일자		= GETDATE()
			FROM	계약마스터_GA AS A
			WHERE	제휴사		= @보험사코드
			  AND	증권번호	= @증권번호
		 
			--이관 이력 등록	
			INSERT INTO	계약마스터_수금이관이력( 
				보험사코드	, 증권번호	, 이관구분		, 이전수금사원코드, 최종수금사원코드
				, 이관일자	, 이관사유	, 등록사원코드	, 등록일자
			) VALUES (
				@보험사코드	, @증권번호	, 'B'			, @이관수금사원코드	, @이관할수금사원코드
				, @이관일자	, @이관사유	, @등록사원코드	, GETDATE()
			)		
		
		END
	END--IF @MOD = 'IU'
			
   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


