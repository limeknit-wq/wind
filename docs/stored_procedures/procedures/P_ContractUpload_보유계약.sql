-- =============================================
-- Author:		오종민
-- Create date: 2016.08.17
-- Description:	장기 보유계약 업로드(선택한 것만 올림) 처리
-- EXEC P_ContractUpload_보유계약 'd','20170306','ADMIN','ISR110','93372907'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_보유계약](
	@구분			VARCHAR(10)		= 'i'
	,@작업일자		VARCHAR(8)		= ''
	,@등록사원코드	VARCHAR(50)		= ''

	,@보험사코드	VARCHAR(15)		= ''
	,@증권번호		VARCHAR(20)		= ''
	,@계약상태		VARCHAR(50)		= ''
	,@소멸일자		VARCHAR(10)		= ''
	,@유지회차		BIGINT			= 0
	,@익월환수금액	NUMERIC(18, 0)	= 0
	,@당월환수금액	NUMERIC(18, 0)	= 0
	,@부활금액		NUMERIC(18, 0)	= 0

	,@계약일자		VARCHAR(10)		= ''
	,@모집인코드	VARCHAR(50)		= ''
	,@수금인코드	VARCHAR(50)		= ''
	,@계약자명		VARCHAR(80)		= ''
	,@주피보험자	VARCHAR(80)		= ''
	,@상품명		VARCHAR(100)	= ''
	,@납입방법		VARCHAR(10)		= ''
	,@보험가입금액	NUMERIC(18, 0)	= 0
	,@모바일계약	VARCHAR(50)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SET @작업일자		= CONVERT(VARCHAR(8), GETDATE(), 112)

	-- 보험사별로 증번 처리 기준 설정
	SET	@증권번호		= (CASE	WHEN @보험사코드 = 'ISR201'
								THEN
									-- KB손보는 뒤 끝 3자리가 암호화되어 오므로, 복호화 처리
									DBO.F_증번_복호화(@보험사코드, @증권번호)

								WHEN @보험사코드 = 'ISR207' AND LEN(@증권번호) = 12
								THEN
									-- 현대해상은 뒤에 '000' 추가
									@증권번호 + '000'
								ELSE
									@증권번호
								END)

	SET @납입방법		= (CASE WHEN ISNUMERIC(@납입방법) = 1 AND @납입방법 < 10 THEN '0' + @납입방법 ELSE @납입방법 END)

	SET @익월환수금액	= ISNULL(@익월환수금액, 0)
	SET @당월환수금액	= ISNULL(@당월환수금액, 0)
	SET @부활금액		= ISNULL(@부활금액, 0)
	SET @보험가입금액	= ISNULL(@보험가입금액, 0)

	SET @계약자명		= RTRIM(LTRIM(@계약자명))
	SET @주피보험자		= RTRIM(LTRIM(@주피보험자))
	SET @상품명			= RTRIM(LTRIM(@상품명))

	SET @계약일자		= REPLACE(@계약일자, '-', '')
	SET @계약일자		= REPLACE(@계약일자, '/', '')
	SET @계약일자		= REPLACE(@계약일자, '.', '')
	SET @계약일자		= LEFT(@계약일자, 8)

	SET @소멸일자		= REPLACE(@소멸일자, '-', '')
	SET @소멸일자		= REPLACE(@소멸일자, '/', '')
	SET @소멸일자		= REPLACE(@소멸일자, '.', '')
	SET @소멸일자		= LEFT(@소멸일자, 8)

	SET @모바일계약		= RTRIM(LTRIM(@모바일계약))

	-- 2019.05.24 강제 값설정 부분 추가
	/*IF @보험사코드 = 'ISR103'
	BEGIN
		-- 동양생명은 모바일계약의 값이 "신계약(모바일)"이면 모바일 계약으로 구분함
		SET @모바일계약	= (CASE WHEN @모바일계약 = '신계약(모바일)' THEN 'Y' ELSE 'N' END)
	END
	ELSE
	BEGIN
		SET @모바일계약	= (CASE WHEN ISNULL(@모바일계약, '') = '' THEN 'N' ELSE 'Y' END)
	END
	*/

	IF @구분 = 'd'
	BEGIN
		DELETE	A
		FROM	계약_보유계약업로드 AS A
		WHERE	보험사코드 = @보험사코드
		AND		작업일자 = @작업일자
	END -- end of if @구분 = 'd'

	IF @구분 = 'i'
	BEGIN
		IF ISNULL(@증권번호, '') <> ''
		BEGIN
			INSERT INTO 계약_보유계약업로드(
				보험사코드, 증권번호, 작업일자
				,원수사계약상태, 소멸일자, 유지회차, 익월환수금액, 당월환수금액, 부활금액
				,계약일자, 모집인사용인코드, 수금인사용인코드, 계약자명, 주피보험자, 상품명, 납입방법, 보험가입금액
				,모바일계약여부
				,등록사원코드, 수정사원코드
			) VALUES (
				@보험사코드, @증권번호, @작업일자
				,@계약상태, @소멸일자, @유지회차, @익월환수금액, @당월환수금액, @부활금액
				,@계약일자, @모집인코드, @수금인코드, @계약자명, @주피보험자, @상품명, @납입방법, @보험가입금액
				,@모바일계약
				,@등록사원코드, @등록사원코드
			)
		END -- end of if isnull(@증권번호, '') <> ''
	END -- end of if @구분 = 'i'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END