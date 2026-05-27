-- =============================================
-- Author:		김진영
-- Create date: 2019/03/25
-- Description:	교육관리_마스터저장
-- SELECT * FROM 사원_교육관리 update 사원_교육관리 set  신청일자 = '20190301'  where 취소사유 = '002013'
-- =============================================
CREATE PROCEDURE [dbo].[P_MandatoryEducationMag_교육관리_디테일저장]
@MOD					AS VARCHAR(2)	= ''
, @일련번호				AS BIGINT		=''
, @지점코드				AS VARCHAR(10)	=''
, @입과일				AS VARCHAR(8)	=''
, @수료일				AS VARCHAR(8)	=''
, @수료처리일시			AS VARCHAR(8)	=''
, @수료여부				AS VARCHAR(1)	=''
, @승인상태				AS VARCHAR(1)	=''
, @교육취소				AS VARCHAR(1)	=''
, @취소사유				AS VARCHAR(200)	=''
, @교육구분				AS VARCHAR(2) = ''
, @신청일자				AS VARCHAR(8) =''
, @교육년월				AS VARCHAR(6) =''

, @등록수정사번			AS VARCHAR(10)	=''


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
    IF @MOD = 'U'
		BEGIN
		--	IF NOT EXISTS	(
		--							SELECT	1
		--							FROM	사원_교육관리
		--							WHERE	일련번호 = @일련번호
		--					)
		--	
		--		INSERT INTO	사원_교육관리(
		--					 입과일		
		--					, 수료일		
		--					, 수료여부	
		--					, 수료처리일시
		--					, 교육취소	
		--					, 취소사유	
		--					, 교육구분
		--					, 교육년월
		--					, 사원코드
		--					, 신청일자
							
		--					, 등록사원코드
		--					, 등록일자
		--					, 수정사원코드
		--					, 수정일자
		--					) 
		--	
		--			VALUES ( 
		--					  ''
		--					, ''
		--					, ''
		--					, ''
		--					, ''
		--					, ''
		--					, '03'
		--					, '201904'
		--					, '000015'
		--					, '20190301'
		--
		--					, 'ADMIN'
		--					, GETDATE()
		--					, 'ADMIN'
		--					, GETDATE()
		--					)
				 
		--		ELSE
			
				UPDATE	사원_교육관리

				SET		입과일			= @입과일
				,		수료일			= @수료일
				,		수료여부		= @수료여부
				,		수료처리일시	= GETDATE()
				,		교육취소		= @교육취소
				,		취소사유		= @취소사유
				,		교육구분		= @교육구분

				,		신청일자		= @신청일자
				,		교육년월		= @교육년월
				
				,		수정사원코드		= @등록수정사번
				,		수정일자			= GETDATE()
			
				WHERE	일련번호			= @일련번호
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

