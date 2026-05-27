-- =============================================
-- Author:		S.H.J
-- Create date: 2017.01.25
-- Description:	생손보협회등록말소이력 저장

-- 협회등록시 보수교육이력 등록
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonRegPgm_생손보협회등록말소이력_저장]
@MOD				AS VARCHAR(1)
, @사원코드			AS VARCHAR(10)
, @협회구분			AS VARCHAR(10)
, @협회등록일자		AS VARCHAR(8)
, @작업일자			AS VARCHAR(8)
, @작업사원코드		AS VARCHAR(10)
, @등록당시점포코드 AS VARCHAR(10)
, @협회말소일자		AS VARCHAR(8)
, @협회말소구분		AS VARCHAR(10)
, @최초원수사		AS VARCHAR(10)
, @등록지역			AS VARCHAR(30)
, @등록번호			AS VARCHAR(20)
, @등록사원코드		AS VARCHAR(10)

AS

DECLARE @MSG		AS  NVARCHAR(200);

BEGIN

	SET NOCOUNT ON;

	IF @MOD = 'I'
	BEGIN

		IF NOT EXISTS (
						SELECT	'X'
						FROM	사원_생손보협회등록말소이력
						WHERE	사원코드	 =  @사원코드
						AND		협회구분	 =	@협회구분
		)BEGIN 
		/********************************
		 생손보협회등록이력이 없을때..
		*********************************/
			INSERT INTO 사원_생손보협회등록말소이력
						(
						사원코드,
						협회구분,
						협회등록일자,
						등록당시점포코드,
						협회말소일자,
						협회말소구분,
						등록사원코드,
						등록일자,
						수정사원코드,
						수정일자						
						)
			VALUES	(
						@사원코드,
						@협회구분,
						@협회등록일자,
						@등록당시점포코드,
						@협회말소일자,
						@협회말소구분,
						@등록사원코드,
						GETDATE(),
						@등록사원코드,
						GETDATE()
						)
		
			-- 보수교육 이력 추가..
			INSERT INTO	사원_보수교육이력
						( 사원코드
						, 생손보구분
						, 보수교육시작일자
						, 보수교육종료일자
						, 보수교육이수여부
						, 등록사원코드
						, 등록일자
						, 수정사원코드
						, 수정일자
						)
			VALUES	(
						  @사원코드
						, CASE WHEN @협회구분 = 'H01' THEN 'ED0101' ELSE 'ED0102'END 
						, SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @협회등록일자), 112), 1, 8 )
						, SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 30, @협회등록일자), 112), 1, 8 )
						, 'F'
						, @등록사원코드
						, GETDATE()
						, @등록사원코드
						, GETDATE()
						)
			
		END


		ELSE BEGIN
		/********************************
		 생손보협회등록이력이 있을때..
		*********************************/
			IF EXISTS (
					SELECT	'X'
					FROM	사원_생손보협회등록말소이력
					WHERE	사원코드	 =  @사원코드 --@사원코드
					AND		협회구분	 =	@협회구분 --@협회구분
					AND		(협회등록일자 <= @협회등록일자  OR 협회등록일자 >=	@협회등록일자 )--@협회등록일자 
					AND		ISDATE(협회말소일자) = 0
			)	BEGIN
				-- 말소일자 등록 안했을시 .. 
					SET @MSG = '이전 등록한 협회의 말소일자를 먼저 등록하세요.';
			
					RAISERROR(@MSG,16,-1)             
					RETURN;
				END
			ELSE BEGIN
				INSERT INTO 사원_생손보협회등록말소이력
							(
							사원코드,
							협회구분,
							협회등록일자,
							등록당시점포코드,
							협회말소일자,
							협회말소구분,
							등록사원코드,
							등록일자,
							수정사원코드,
							수정일자						
							)
				VALUES		(
							@사원코드,
							@협회구분,
							@협회등록일자,
							@등록당시점포코드,
							@협회말소일자,
							@협회말소구분,
							@등록사원코드,
							GETDATE(),
							@등록사원코드,
							GETDATE()
							)
		
				-- 보수교육 이력 추가..
				INSERT INTO	사원_보수교육이력
							( 사원코드
							, 생손보구분
							, 보수교육시작일자
							, 보수교육종료일자
							, 보수교육이수여부
							, 등록사원코드
							, 등록일자
							, 수정사원코드
							, 수정일자
							)
				VALUES		(
							  @사원코드
							, CASE WHEN @협회구분 = 'H01' THEN 'ED0101' ELSE 'ED0102'END 
							, SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @협회등록일자), 112), 1, 8 )
							, SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 30, @협회등록일자), 112), 1, 8 )
							, 'F'
							, @등록사원코드
							, GETDATE()
							, @등록사원코드
							, GETDATE()
							)	
			END
		END
		
    END
	
	ELSE IF @MOD = 'U'
	BEGIN
		UPDATE	사원_생손보협회등록말소이력
		SET		협회말소일자	= @협회말소일자 
		,		수정사원코드	= @등록사원코드
		,		수정일자		= GETDATE()       
		WHERE	사원코드		= @사원코드
		AND		협회구분		= @협회구분
		AND		협회등록일자	= @협회등록일자

		-- 협회 말소일자가 등록되면 말소일 이후 날짜의 보수교육 갱신 데이터 삭제..
		
		if isnull(@협회말소일자,'') <>''
		BEGIN 
			DELETE	 
		-- SELECT *
			FROM	사원_보수교육이력
			WHERE	사원코드 = @사원코드
			AND		생손보구분 =  (CASE WHEN @협회구분 = 'H01' THEN 'ED0101' ELSE 'ED0102'END)
			AND		보수교육시작일자 > @협회말소일자
		END
	END

	ELSE IF @MOD = 'D'
	BEGIN
		DELETE  a
		FROM	사원_생손보협회등록말소이력 a
		WHERE   사원코드		= @사원코드
		AND		협회구분		= @협회구분
		AND		협회등록일자	= @협회등록일자
		AND		CASE WHEN ISNULL(@협회말소일자,'') = '' THEN 1 ELSE 협회말소일자 END 
				= CASE WHEN ISNULL(@협회말소일자,'') = '' THEN 1 ELSE @협회말소일자 END
		

		--생손보 협회 등록일자 삭제시 협회등록일 이후 보수이력 데이터 삭제..
		--SELECT	* 
		DELETE
		FROM	사원_보수교육이력
		WHERE	사원코드 = @사원코드
		AND		생손보구분 =  (CASE WHEN @협회구분 = 'H01' THEN 'ED0101' ELSE 'ED0102'END)
		AND		보수교육시작일자 >= SUBSTRING(CONVERT(VARCHAR(8),DATEADD(month, 24, @협회등록일자), 112), 1, 8 )

	END
END

