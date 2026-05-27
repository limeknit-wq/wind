-- =============================================
-- Author:		김진영
-- Create date: 2019/03/25
-- Description:	교육관리_마스터저장
-- SELECT * FROM 사원_교육관리_마스터
-- =============================================
CREATE PROCEDURE [dbo].[P_MandatoryEducationMag_교육관리_마스터저장]
@MOD					AS VARCHAR(2)	= ''
, @기준년월				AS VARCHAR(6)	=''
, @교육구분				AS VARCHAR(3)	=''
, @지점코드				AS VARCHAR(10)	=''
, @출석부파일명			AS VARCHAR(100)	=''
, @출석부파일경로		AS VARCHAR(200)	=''
, @업로드날짜			AS VARCHAR(8)	=''
, @승인사원코드			AS VARCHAR(10)	=''
, @승인일자				AS VARCHAR(8)	=''
, @최종승인				AS VARCHAR(1)	=''
										
, @등록수정사번			AS VARCHAR(10)	=''


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    IF @MOD = 'U'
		BEGIN
			
			UPDATE	사원_교육관리_마스터

			SET		교육년월			= @기준년월
			,		출석부파일명		= @출석부파일명
			,		출석부파일경로		= @출석부파일경로
			,		업로드날짜			= @업로드날짜
			,		승인사원코드		= @승인사원코드
			,		승인일자			= @승인일자
			,		최종승인			= @최종승인

						
			,		수정사원코드		= @등록수정사번
			,		수정일자			= GETDATE()
			
			WHERE	교육년월			= @기준년월
			AND		지점코드			= @지점코드
			AND		교육구분			= @교육구분
		END

--	IF @MOD = 'D'
--		BEGIN
--			DELETE FROM 사원_교육관리_마스터
--			WHERE	신청년월			= @신청년월
--			AND		지점코드			= @지점코드
--			AND		교육구분			= @교육구분
--		END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

