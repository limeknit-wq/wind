-- =============================================
-- Author:		김정기
-- Create date: 2019.08.07
-- Description:	
 
-- exec P_PayEtcDeductMaster_Inner_내근급여항목관리_저장 'I',N'201905',N'001',0,N'20190501',N'기본급',NULL,N'ADMIN'
-- =============================================
CREATE PROCEDURE [dbo].[P_PayEtcDeductMaster_Inner_내근급여항목관리_저장]
	@구분           VARCHAR(1)		= 'I'		
	,@지급년월       VARCHAR(6)		= ''
	,@항목구분       VARCHAR(5)		= ''
	,@항목코드       INT			= 0
	,@지급일자       VARCHAR(8)		= ''
	,@급여항목명     VARCHAR(80)	= ''
	,@비고           VARCHAR(300)	= ''
	,@행번호		 INT = 0
	,@열번호		 INT = 0
	,@등록사원코드   VARCHAR(10)	= 'ADMIN'
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE
		 @전월  VARCHAR(6)
		,@MSG   VARCHAR(100)
   
	SET		@급여항목명 = REPLACE(@급여항목명,' ','')

	IF @구분 = 'I' -- 등록, 수정
	BEGIN  
     
		IF EXISTS(SELECT 'X' FROM 사원_내근_급여마스터 WHERE 항목코드 = @항목코드 )
		BEGIN
			UPDATE A
			SET		지급년월       = @지급년월
					, 지급일자     = @지급일자
					, 항목구분     = @항목구분
					, 급여항목명   = @급여항목명
					, 비고         = @비고
					, 행번호	   = @행번호
					, 열번호	   = @열번호
					, 수정사원코드 = @등록사원코드
					, 수정일자     = GETDATE()
			FROM	사원_내근_급여마스터 A
			WHERE	항목코드 = @항목코드 
		
		END ELSE
		BEGIN
			  
			IF EXISTS(SELECT 'X' FROM 사원_내근_급여마스터 WHERE 지급년월 = @지급년월 AND 지급일자 = @지급일자 AND 항목구분 = @항목구분 AND 급여항목명 = @급여항목명)
			BEGIN
			
				SET @MSG = '[' + @급여항목명 +  '] 이미 '+ @지급년월+'-'+@지급일자+' 에 등록된 항목이 있습니다. 확인하고 다시 등록하세요.';
				RAISERROR(@MSG,16,-1)
				RETURN
			END ELSE
			BEGIN
			
				INSERT INTO 사원_내근_급여마스터(지급년월, 지급일자, 항목구분, 급여항목명, 비고, 행번호, 열번호, 등록사원코드, 수정사원코드)
				SELECT @지급년월,@지급일자,@항목구분,@급여항목명,@비고,@행번호,@열번호,@등록사원코드,@등록사원코드

			END
		END
	END

	IF @구분 = 'D'  -- 삭제
	BEGIN
		DELETE FROM 사원_내근_급여마스터 WHERE 항목코드 = @항목코드 
	END

	IF @구분 = 'C' 
	BEGIN   -- 전월자료 강제생성
		SET @전월 = CONVERT(VARCHAR(6),DATEADD(MM,-1,@지급년월+'01'),112)
		  
		-- 삭제
		DELETE	사원_내근_급여마스터 WHERE	지급년월 = @지급년월
		-- 등록
		INSERT INTO 사원_내근_급여마스터(지급년월,지급일자,항목구분,급여항목명,비고,행번호,열번호,등록사원코드,수정사원코드)
		SELECT	@지급년월,@지급년월+'01',항목구분,급여항목명,비고,행번호,열번호,@등록사원코드,@등록사원코드
		FROM	사원_내근_급여마스터
		WHERE	지급년월 = @전월
	END 

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
