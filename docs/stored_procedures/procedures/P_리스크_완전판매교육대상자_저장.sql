-- =============================================
-- Author:		김진영
-- Create date: 2020.05.12
-- Description:	교육과정이수현황 - 교육일정 리스트
-- EXEC P_리스크_완전판매교육대상자_저장 'IU',N'2020',NULL,N'123123123',2123123,2,0,12,NULL,NULL,NULL,N'admin'
-- TRUNCATE TABLE 리스크_완전판매교육대상자_비매칭
-- =============================================
CREATE PROCEDURE [dbo].[P_리스크_완전판매교육대상자_저장]
  @구분				AS VARCHAR(2)	= ''
, @대상년도			AS VARCHAR(4)	= 0
, @사원코드			AS VARCHAR(10)	= ''
, @협회고유번호		AS VARCHAR(30)	= ''
, @생보대상건수		AS INT			= 0
, @손보대상건수		AS INT			= 0
, @생보불판건수		AS INT			= 0
, @손보불판건수		AS INT			= 0
, @교육이수시작일	AS VARCHAR(8)	= ''
, @교육이수종료일	AS VARCHAR(8)	= ''
, @교육이수기간		AS VARCHAR(30)	= ''
, @교육이수일자		AS VARCHAR(8)	= ''
, @최초협회고유번호	AS VARCHAR(30)	= ''
, @등록사원코드		AS VARCHAR(10)  = ''
, @tabindex			AS INT			= 0

AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	IF @구분 = 'IU'
	BEGIN
		IF ISNULL(@협회고유번호,'') =''
		BEGIN
			RAISERROR('협회고유번호는 필수값입니다.',16,1);
			RETURN;
		END

		-- 사원코드가 없으면 협회고유번호랑 자동매칭
		--	IF ISNULL(@사원코드,'') = '' BEGIN 
		--		SELECT 사원코드, 협회고유번호
		--		INTO #사원매칭
		--		FROM 사원마스터V
		--		WHERE 협회고유번호 = @협회고유번호
		--		AND ISNULL(협회고유번호,'') <> ''
		--
		--		SELECT @사원코드 = 사원코드 FROM #사원매칭 WHERE 협회고유번호 = @협회고유번호
		--	END
		SELECT 사원코드, 협회고유번호
		INTO #사원매칭
		FROM 사원마스터V
		WHERE 협회고유번호 = @협회고유번호
		AND ISNULL(협회고유번호,'') <> ''
		
		SELECT @사원코드 = 사원코드 FROM #사원매칭 WHERE 협회고유번호 = @협회고유번호

		IF NOT EXISTS (SELECT * FROM 리스크_완전판매교육대상자 WHERE 대상년도 = @대상년도 AND 협회고유번호 = @협회고유번호 ) BEGIN
			
			IF NOT EXISTS (SELECT 1 FROM #사원매칭) BEGIN
					INSERT INTO 리스크_완전판매교육대상자_비매칭 (
					  대상년도			
					, 협회고유번호		
					, 생보대상건수		
					, 손보대상건수		
					, 생보불판건수		
					, 손보불판건수		
					, 교육이수시작일	
					, 교육이수종료일
					, 교육이수기간
					, 교육이수일자	
					, 매칭여부
					, 등록사원코드, 등록일자
					) VALUES(
						  @대상년도			
						, @협회고유번호		
						, @생보대상건수		
						, @손보대상건수		
						, @생보불판건수		
						, @손보불판건수		
						, @교육이수시작일	
						, @교육이수종료일	
						, @교육이수기간	
						, @교육이수일자	
						, 'N'
						, @등록사원코드, GETDATE()
					)
					RETURN;
				END

			INSERT INTO 리스크_완전판매교육대상자(
				  대상년도			
				, 사원코드			
				, 협회고유번호		
				, 생보대상건수		
				, 손보대상건수		
				, 생보불판건수		
				, 손보불판건수		
				, 교육이수시작일	
				, 교육이수종료일
				, 교육이수기간	
				, 교육이수일자		
				, 등록사원코드, 등록일자
			) VALUES (
				@대상년도			
				, @사원코드
				, @협회고유번호		
				, @생보대상건수		
				, @손보대상건수		
				, @생보불판건수		
				, @손보불판건수		
				, @교육이수시작일	
				, @교육이수종료일	
				, @교육이수기간	
				, @교육이수일자		
				, @등록사원코드, GETDATE()
			)

		END

		ELSE BEGIN

		/** 결과업로드시 이수일자랑 고유번호만 반영 **/
		IF ISNULL(@교육이수일자,'') <> '' AND ISNULL(@협회고유번호,'') <> '' BEGIN
		--	RAISERROR('test',16,1)
			UPDATE	A
			SET		  협회고유번호		= @협회고유번호
					, 교육이수일자		= @교육이수일자	

					, 수정사원코드		= @등록사원코드
					, 수정일자			= GETDATE()
			FROM	리스크_완전판매교육대상자 A
			WHERE	대상년도 = @대상년도 
			AND		A.협회고유번호 = @협회고유번호
			RETURN;
		END

		
		/** 대상자업로드시.. **/
		UPDATE	A
		SET		  대상년도			= @대상년도		
				, 사원코드			= @사원코드		
				, 협회고유번호		= @협회고유번호	
				, 생보대상건수		= @생보대상건수	
				, 손보대상건수		= @손보대상건수	
				, 생보불판건수		= @생보불판건수	
				, 손보불판건수		= @손보불판건수	
				, 교육이수시작일	= @교육이수시작일
				, 교육이수종료일	= @교육이수종료일
				, 교육이수기간		= @교육이수기간
		--		, 교육이수일자		= @교육이수일자	

				, 수정사원코드		= @등록사원코드
				, 수정일자			= GETDATE()
		FROM	리스크_완전판매교육대상자 A
		WHERE	대상년도 = @대상년도 
		AND		A.협회고유번호 = @협회고유번호

		END
	END
	
	

	IF @구분 = 'D'
	BEGIN
		IF @tabindex = 0 BEGIN
			DELETE	A
			FROM	리스크_완전판매교육대상자 A
			WHERE	대상년도 = @대상년도
			AND		협회고유번호 = @협회고유번호
		END

		IF @tabindex = 1 BEGIN
			DELETE	A
			FROM	리스크_완전판매교육대상자_비매칭 A
			WHERE	대상년도 = @대상년도
			AND		협회고유번호 = @협회고유번호
		END

	END


	-- 매칭처리
	IF @구분 = 'MC'
	BEGIN

		DECLARE @고유번호_사원정보 VARCHAR(30)
		SELECT @고유번호_사원정보 = 협회고유번호 FROM 사원마스터 WHERE 사원코드 = @사원코드


		IF ISNULL(@협회고유번호,'') =''
		BEGIN
			RAISERROR('협회고유번호는 필수값입니다.',16,1);
			RETURN;
		END

		IF ISNULL(@협회고유번호,'') <> ISNULL(@고유번호_사원정보,'') 
		BEGIN
			RAISERROR('사원정보의 고유번호와 일치하지 않아 매칭할 수 없습니다.',16,1);
			RETURN;
		END


		INSERT INTO 리스크_완전판매교육대상자(
			대상년도			
		,	사원코드			
		,	협회고유번호		
		,	생보대상건수		
		,	손보대상건수		
		,	생보불판건수		
		,	손보불판건수		
		,	교육이수시작일	
		,	교육이수종료일
		,	교육이수기간	
		,	교육이수일자		
		,	등록사원코드, 등록일자
		) VALUES (
			@대상년도			
		,	@사원코드
		,	@협회고유번호		
		,	@생보대상건수		
		,	@손보대상건수		
		,	@생보불판건수		
		,	@손보불판건수		
		,	@교육이수시작일	
		,	@교육이수종료일	
		,	@교육이수기간	
		,	@교육이수일자		
		,	@등록사원코드, GETDATE()
		)

		UPDATE	A
		SET		  매칭여부			= 'Y'
				, 수정사원코드		= @등록사원코드
				, 수정일자			= GETDATE()
		FROM	리스크_완전판매교육대상자_비매칭 A
		WHERE	대상년도 = @대상년도 
		AND		A.협회고유번호 = @최초협회고유번호


	END



	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


END
