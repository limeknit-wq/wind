

-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.03.18
-- Description:	JointWork 상담관리


-- =============================================
CREATE PROCEDURE [dbo].[P_JointWorkMag_상담관리]
@MOD					AS VARCHAR(2)			
, @gbn					AS VARCHAR(6)			
, @일련번호				AS int					
, @jw일자				AS VARCHAR(8)			
, @jw구분				AS VARCHAR(3)		--공통코드(HU238) , 01:Mentee JointWork, 02:Mentor JointWork, 03:Role Play, 04:Sit Plan
, @멘티사원코드			AS VARCHAR(10)			
, @MP사번				AS VARCHAR(10)			
, @상담요청내용			NVARCHAR(MAX) = ''		
, @멘토코멘트			NVARCHAR(MAX) = ''		
, @MP코멘트				NVARCHAR(MAX) = ''		
, @결과					AS VARCHAR(3)		--Mentor가 승인(반려)시 사용, 01:신청중,02:승인,03:반려	


AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @MOD = 'U'
	BEGIN
		IF @gbn = 'Mentee'	--Mentee 상담내용 저장
		BEGIN
			UPDATE 
				사원_JointWork
			SET 
				jw일자			= @jw일자
				,jw구분			= @jw구분
				,수정사원코드	= @멘티사원코드
				,수정일자		= GETDATE()
				,상담요청내용	= @상담요청내용
			WHERE 
				일련번호 = @일련번호
		END--END IF @gbn = 'Mentee'

		IF @gbn = 'Mentor'	--Mentor가 승인 또는 반려시 결과값 담아 처리
		BEGIN
			UPDATE 
				사원_JointWork
			SET 
				멘토코멘트		= @멘토코멘트
				,멘토코멘트일자	= CONVERT(VARCHAR, GETDATE(), 112)
				,결과			= @결과
				,결과처리일자	= CONVERT(VARCHAR, GETDATE(), 112)
			WHERE 
				일련번호 = @일련번호
		END--END IF @gbn = 'Mentor'

		IF @gbn = 'MP'	-- MP가 검토시 사용
		BEGIN
			UPDATE 
				사원_JointWork
			SET 
				MP사번			= @MP사번
				,MP코멘트		= 
				(case 
					when @MP코멘트 = '' then NULL else @MP코멘트 
				 END
				) 
				,MP코멘트일자	= CONVERT(VARCHAR, GETDATE(), 112)
			WHERE 
				일련번호 = @일련번호
		END--END IF @gbn = 'MP'

	END--END IF @MOD = 'U'

	IF @MOD = 'D'
	BEGIN
		IF @gbn = 'Mentee'	--Mentee가 삭제시
		BEGIN
			DELETE 사원_JointWork WHERE 일련번호 = @일련번호
		END--END IF @gbn = 'Mentee'
		
	END--END IF @MOD = 'D'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

