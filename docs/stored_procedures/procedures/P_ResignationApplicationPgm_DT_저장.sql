-- =============================================
-- Author:		김정기
-- Create date: 2019.10.25
-- Description:	해촉신청서 등록





--delete from 사원_해촉자관리_상세




-- =============================================
CREATE PROCEDURE [dbo].[P_ResignationApplicationPgm_DT_저장]			--			exec P_ResignationApplicationPgm_DT_저장
	@구분							VARCHAR(1)	= 'I'				--			'I'
	, @해촉일련번호					INT			= 0					--			,1
	, @해촉사원코드					VARCHAR(10)	= ''				--			,N'M000003'
	, @보험사코드					VARCHAR(10)	= ''				--			,N'ISR103'
	, @수금이관대상자_사원코드		VARCHAR(10)	= ''				--			,N'M215120'
	, @수금이관대상자_사용인코드	VARCHAR(50)	= ''				--			,N'1452600'
	, @수금이관_계약건수			INT			= 0					--			,53
	, @전권이관여부					VARCHAR(1)	= ''
	, @등록사원코드					VARCHAR(10)	= ''				--			,N'admin'
AS
BEGIN

  	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	
	
	IF @구분 IN ('U')
	BEGIN
		
		IF EXISTS ( SELECT	'X' 
					FROM	사원_해촉자관리
					WHERE	해촉일련번호 = @해촉일련번호
					AND		사원코드	 = @해촉사원코드
					AND		사업단_처리상태	 = '02'
					AND		본사_승인사원코드 = ''
		)BEGIN
			RAISERROR('사업단에서 승인되었습니다. [수정불가]',16, 1, '', '', '')
			RETURN;
		END

		IF EXISTS ( SELECT	'X' 
					FROM	사원_해촉자관리
					WHERE	해촉일련번호	= @해촉일련번호
					AND		사원코드		= @해촉사원코드
					AND		본사_처리상태	= '02'
		)BEGIN
			RAISERROR('본사에서 승인되었습니다. [수정불가]',16, 1, '', '', '')
			RETURN;
		END



		UPDATE	A
		SET		 수금이관대상자_사원코드	= @수금이관대상자_사원코드
				, 수금이관대상자_사용인코드 = @수금이관대상자_사용인코드
				, 수금이관_계약건수			= @수금이관_계약건수
				, 전권이관여부				= @전권이관여부
				, 수정사원코드				= @등록사원코드
				, 수정일자					= GETDATE()
		FROM	사원_해촉자관리_상세 AS A
		WHERE	해촉일련번호 = @해촉일련번호
		AND		해촉사원코드 = @해촉사원코드
		AND		보험사코드   = @보험사코드


	END

	IF @구분 IN ('I')
	BEGIN			
		
		INSERT INTO 사원_해촉자관리_상세(
			해촉일련번호, 해촉사원코드, 보험사코드, 수금이관대상자_사원코드, 수금이관대상자_사용인코드, 수금이관_계약건수, 전권이관여부, 등록사원코드, 등록일자
		)
		VALUES(
			@해촉일련번호, @해촉사원코드, @보험사코드, @수금이관대상자_사원코드, @수금이관대상자_사용인코드, @수금이관_계약건수, @전권이관여부, @등록사원코드, GETDATE()
		)

	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
