-- =============================================
-- Author:		S.H.J
-- Create date: 2016.06.08
-- Description:	전화설치 사용현황 저장
-- =============================================
CREATE PROCEDURE [dbo].[P_NetworkInstallationUseList_전화설치사용_저장]
@MOD						AS NVARCHAR(1)
, @점포코드					AS NVARCHAR(10)
, @보험사지원여부			AS NVARCHAR(1)
, @명의						AS VARCHAR(10)
, @인터넷계약통신사			AS NVARCHAR(10)
, @인터넷약정기간			AS NVARCHAR(10)
, @인터넷잔여기간			AS NVARCHAR(10)
, @인터넷월약정금액			AS NUMERIC(18, 0)
, @유선총회선수				AS SMALLINT
, @유선전화번호				AS NVARCHAR(15)
, @유선팩스번호				AS NVARCHAR(15)
, @유선계약통신사			AS NVARCHAR(10)
, @유선월평균사용료			AS NUMERIC(18, 0)
, @인터넷총회선수			AS SMALLINT
, @인터넷전화번호			AS NVARCHAR(15)
, @인터넷팩스번호			AS NVARCHAR(15)
, @인터넷전화계약통신사		AS NVARCHAR(10)
, @인터넷전화월평균사용료	AS NUMERIC(18, 0)
, @비고						AS NVARCHAR(50)

, @수정사원코드				AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;
	
	IF @MOD = 'U'
		BEGIN
			UPDATE	점포_통신기기
			
			SET		  보험사지원여부			= @보험사지원여부
					, 명의						= @명의
					, 인터넷계약통신사			= @인터넷계약통신사
					, 인터넷약정기간			= @인터넷약정기간
					, 인터넷잔여기간			= @인터넷잔여기간
					, 인터넷월약정금액			= @인터넷월약정금액
					, 유선총회선수				= @유선총회선수
					, 유선전화번호				= @유선전화번호
					, 유선팩스번호				= @유선팩스번호
					, 유선계약통신사			= @유선계약통신사
					, 유선월평균사용료			= @유선월평균사용료
					, 인터넷총회선수			= @인터넷총회선수
					, 인터넷전화번호			= @인터넷전화번호
					, 인터넷팩스번호			= @인터넷팩스번호
					, 인터넷전화계약통신사		= @인터넷전화계약통신사
					, 인터넷전화월평균사용료	= @인터넷전화월평균사용료
					, 비고						= @비고

					, 수정사원코드				= @수정사원코드
					, 수정일자					= GETDATE()						
			
			WHERE	점포코드 = @점포코드
		END

	IF @MOD = 'D'
		BEGIN
			DELETE FROM 점포_통신기기
			WHERE 점포코드 = @점포코드
		END



END

