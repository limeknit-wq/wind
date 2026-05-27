-- =============================================
-- Author:		김정기
-- Create date: 2019.04.10
-- Description:	BCM수금이관_계약이관_저장


--select * from 사원_블루계약_이관관리
--select * from 사원_블루계약_이관관리_상세
-- =============================================
CREATE PROCEDURE [dbo].[P_BcmCollectEscalation_BCM수금이관_계약이관_저장]
	 @구분						VARCHAR (1)	= 'I'	
	, @이관일련번호				INT			= 0	
	, @해촉사원코드				VARCHAR(10)	= ''
	, @보험사코드				VARCHAR(10)	= ''
	, @증권번호					VARCHAR(50)	= ''
	, @이관요청_QFP사원코드		VARCHAR(10)	= ''
	, @이관요청_QFP사용인코드	VARCHAR(30)	= ''
	, @이관요청_MP승인여부		VARCHAR(1)	= ''
	, @이관요청_EP승인여부		VARCHAR(1)	= ''
	, @이관요청_본사승인여부	VARCHAR(1)	= ''
	, @등록사원코드				VARCHAR(10)	= ''	
	, @수정사원코드				VARCHAR(10)	= ''	
AS
BEGIN

	SET NOCOUNT ON;

	IF @구분 IN ('I', 'U')
	BEGIN
		
		IF @이관요청_MP승인여부 = 'Y' OR @이관요청_EP승인여부 = 'Y' OR @이관요청_본사승인여부 = 'Y'
		BEGIN
			RAISERROR('승인 된 사원은 수정불가능합니다.',16, 1, '', '', '')
			RETURN;
		END

			UPDATE	A
			SET		이관요청_QFP사원코드		= @이관요청_QFP사원코드
					, 이관요청_QFP사용인코드	= @이관요청_QFP사용인코드
					, 수정사원코드				= @수정사원코드
					, 수정일자					= GETDATE()
			FROM	사원_블루계약_이관관리_상세 AS A
			WHERE	이관일련번호 = @이관일련번호
			AND		해촉사원코드 = @해촉사원코드
			AND		보험사코드	 = @보험사코드
			AND		증권번호	 = @증권번호

		IF @@ROWCOUNT <= 0
		BEGIN
			INSERT INTO 사원_블루계약_이관관리_상세(
				이관일련번호, 해촉사원코드, 보험사코드, 증권번호, 이관요청_QFP사원코드, 이관요청_QFP사용인코드, 등록사원코드, 수정사원코드
			)
			VALUES(
				@이관일련번호, @해촉사원코드, @보험사코드, @증권번호, @이관요청_QFP사원코드, @이관요청_QFP사용인코드, @등록사원코드, @수정사원코드
			)
		END

	END 

END
