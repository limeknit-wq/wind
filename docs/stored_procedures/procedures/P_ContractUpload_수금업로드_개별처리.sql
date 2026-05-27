-- =============================================
-- Author:		오종민
-- Create date: 2016.03.10
-- Description:	계약_수금마스터

-- select * from 계약_수금업로드 where 작업일자 like '201603%'
-- delete from 계약_수금업로드 where 작업일자 like '201603%'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_수금업로드_개별처리](
	@구분				VARCHAR(2)		= 'i'
	,@업적년월			VARCHAR(6)		= ''
	,@보험사코드		VARCHAR(15)		= ''
	,@증권번호			VARCHAR(20)		= ''
	,@납입회차			INT				= 0
	,@일련번호			INT				= 0
	,@수금반영일자		VARCHAR(10)		= ''
	,@수금인사용인		VARCHAR(20)		= ''
	,@계약자명			VARCHAR(30)		= ''
	,@보험료			NUMERIC(18, 0)	= 0
	,@입금보험료		NUMERIC(18, 0)	= 0
	,@최종월도			VARCHAR(8)		= ''
	,@최종입금일		VARCHAR(10)		= ''
	,@수금방법			VARCHAR(50)		= ''
	,@이체일자			VARCHAR(10)		= ''
	,@원수사계약상태	VARCHAR(20)		= ''
	,@계약일자			VARCHAR(10)		= ''
	,@소멸일자			VARCHAR(10)		= ''
	,@계약자연락처		VARCHAR(15)		= ''
	,@납입방법			VARCHAR(10)		= ''
	,@등록사원코드		VARCHAR(10)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	-- 삭제만 처리
	IF @구분 = 'd'
	BEGIN
		DELETE	A
		FROM	계약_수금업로드 AS A
		WHERE	업적년월 = @업적년월
		AND		보험사코드 = @보험사코드
		AND		증권번호 = @증권번호
		AND		납입회차 = @납입회차
		AND		일련번호 = @일련번호

		IF @@ROWCOUNT = 0
		BEGIN
			--다건에 대한 처리
			IF EXISTS (SELECT '1' FROM 계약_수금업로드 WHERE 업적년월 = @업적년월 AND 보험사코드 = @보험사코드 AND 증권번호 = @증권번호)
			BEGIN
				DELETE	A
				FROM	계약_수금업로드 AS A
				WHERE	업적년월 = @업적년월
				AND		보험사코드 = @보험사코드
				AND		증권번호 = @증권번호
			END
		END
	END -- end of if 구분 = 'd'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END