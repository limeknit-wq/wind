
-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.03.14
-- Description:	JointWork 신규신청

-- select * from 사원_JointWork order by 신청일자 DESC
-- =============================================
CREATE PROCEDURE [dbo].[P_JointWorkMag_신규신청]
@MOD					AS VARCHAR(2)	
, @멘티사원코드			AS VARCHAR(10)	
, @jw일자				AS VARCHAR(8)	
, @jw구분				AS VARCHAR(3)	--공통코드(HU238) , 01:Mentee JointWork, 02:Mentor JointWork, 03:Role Play, 04:Sit Plan
, @멘토사원코드			AS VARCHAR(10)	
, @상담요청내용			AS VARCHAR(max)	
, @등록사원코드			AS VARCHAR(10)	


AS

DECLARE @현재날짜      AS VARCHAR(8)   
,		@익월03일      AS VARCHAR(8)

--Joint Work 등록 가능기한(D월+03일, =jw일자 기준으로 익월03일까지 Joint Work 등록 가능함.)
SELECT @현재날짜 = CONVERT(VARCHAR(8), GETDATE(),112)
SELECT @익월03일 = CONVERT(VARCHAR(8), DATEADD(MONTH, 1, CAST(LEFT(@jw일자,6)+'03' AS DATE)),112)
;

BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @MOD = 'I'
	BEGIN
		declare @error varchar(200)

		--Joint Work 등록 가능기한(D월+03일, =jw일자 기준으로 익월03일까지 Joint Work 등록 가능함.)
		IF (@현재날짜 > @익월03일)
		BEGIN
			SET @error = 'Joint Work 등록 가능기간(JW일자의 익월 03일까지)을 초과하였습니다.'
			RAISERROR(@error,16,1)
		END

		--신규신청시 결과(01:신청중,02:승인,03:반려)는 신청중(01)으로 insert처리.
		INSERT INTO 사원_JointWork(
				멘티사원코드, 신청일자, jw일자, jw구분, 멘토사번, 상담요청내용, 결과, 수정사원코드, 등록사원코드
		) VALUES (
				@멘티사원코드, CONVERT(VARCHAR(8),GETDATE(),112), @jw일자, @jw구분, @멘토사원코드, @상담요청내용, '01', @등록사원코드, @등록사원코드
		)
		
	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

