-- =============================================
-- Author:		오종민
-- Create date: 2016.02.29
-- Description:	신계약 장기건 업로드
-- 변경사항:	2016.12.01 KDB생명 증번 13자리 설정 BSPARK

-- select * from 계약_장기신계약업로드 where 업로드구분 = '신계약'
-- delete from 계약_장기신계약업로드 where 작업일자 like '201603%' and 업로드구분 = '신계약'
-- exec P_ContractUpload_장기신계약 'jisaD', '20170904', '160695', 'ISR101'
-- exec P_ContractUpload_장기신계약 'i', NULL, 'ADMIN', 'ISR121', NULL, '7450001941', 'GKX63', 79555000, 1034215, NULL, NULL, '20190213', '전*숙', '전*숙', '무) 달러 평생소득 변액연금', '일시납', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '정상'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractUpload_장기신계약](
	@구분					VARCHAR(10)		= 'I'
	,@작업일자				VARCHAR(8)		= ''
	,@등록사원코드			VARCHAR(10)		= ''
	,@보험사코드			VARCHAR(15)		= ''
	,@접수상태				VARCHAR(10)		= ''

	,@증권번호				VARCHAR(50)		= ''
	,@FP코드				VARCHAR(50)		= ''

	,@보험료				NUMERIC(18, 0)	= 0
	,@실보험료				NUMERIC(18, 0)	= 0
	,@월납환산P				NUMERIC(18, 0)	= 0
	,@환산성적				NUMERIC(18, 0)	= 0
	,@보험가입금액			NUMERIC(18, 0)	= 0

	,@계약일자				VARCHAR(10)		= ''
	,@계약자명				VARCHAR(80)		= ''
	,@주피보험자			VARCHAR(80)		= ''
	,@상품명				VARCHAR(100)	= ''
	,@납입방법				VARCHAR(10)		= ''	-- 납입주기
	
	,@계약자주민번호		VARCHAR(15)		= ''
	,@계약자연락처			VARCHAR(20)		= ''
	,@계약자주소			VARCHAR(200)	= ''
	,@주피보험자주민번호	VARCHAR(15)		= ''
	,@주피보험자연락처		VARCHAR(20)		= ''
	,@주피보험자주소		VARCHAR(200)	= ''
	,@자동이체은행명		VARCHAR(30)		= ''
	,@자동이체계좌번호		VARCHAR(30)		= ''
	,@자동이체예금주		VARCHAR(30)		= ''
	,@이체일				VARCHAR(10)		= ''
	,@계약상태				VARCHAR(50)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SET	@접수상태		= (CASE WHEN ISNULL(@접수상태, '') = '' THEN '접수' ELSE @접수상태 END)

	SET	@증권번호		= DBO.F_증번_복호화(@보험사코드, @증권번호) -- KB손보는 원장에서 끝3자리가 암호화되어 오므로 복호화 처리 필요

	SET @보험료			= ISNULL(@보험료, 0)
	SET @월납환산P		= ISNULL(@월납환산P, 0)
	SET @환산성적		= ISNULL(@환산성적, 0)
	SET @보험가입금액	= ISNULL(@보험가입금액, 0)
	SET @계약자명		= RTRIM(LTRIM(@계약자명))
	SET @주피보험자		= RTRIM(LTRIM(@주피보험자))
	SET @상품명			= RTRIM(LTRIM(@상품명))

	SET @계약일자		= REPLACE(@계약일자, '-', '')
	SET @계약일자		= REPLACE(@계약일자, '/', '')
	SET @계약일자		= REPLACE(@계약일자, '.', '')
	SET @계약일자		= LEFT(@계약일자, 8)


	IF @구분 = 'd'
	BEGIN
		DELETE	A
		FROM	계약_장기신계약업로드 AS A
		WHERE	보험사코드 = @보험사코드
		AND		계약일자 LIKE LEFT(@작업일자, 6) + '%'
		AND		접수상태 = @접수상태
	END -- END OF IF @구분 = 'd'

	IF @구분 = 'i'
	BEGIN
		IF ISNULL(@증권번호, '') <> ''
		BEGIN
			IF EXISTS (
						SELECT	1
						FROM	계약_장기신계약업로드
						WHERE	보험사코드 = @보험사코드
						AND		증권번호 = @증권번호
						AND		접수상태 = @접수상태
					)
			BEGIN
				UPDATE	A
				SET		모집인사용인코드	= (CASE WHEN ISNULL(@FP코드, '') = '' THEN 모집인사용인코드 ELSE @FP코드 END)

						,원보험료			= (CASE WHEN @접수상태 = '접수' THEN @보험료 ELSE A.원보험료 END)
						,실납입보험료		= (CASE WHEN @접수상태 = '접수' THEN @실보험료 ELSE A.실납입보험료 END)
						,월납환산P			= (CASE WHEN @접수상태 = '접수' THEN @월납환산P ELSE A.월납환산P END)
						,보험가입금액		= (CASE WHEN @접수상태 = '접수' THEN @보험가입금액 ELSE A.보험가입금액 END)

						,계약일자			= (CASE WHEN ISNULL(@계약일자, '') = '' THEN 계약일자 ELSE @계약일자 END)
						,계약자명			= (CASE WHEN ISNULL(@계약자명, '') = '' THEN 계약자명 ELSE @계약자명 END)
						,주피보험자			= (CASE WHEN ISNULL(@주피보험자, '') = '' THEN 주피보험자 ELSE @주피보험자 END)
						,상품명				= (CASE WHEN ISNULL(@상품명, '') = '' THEN 상품명 ELSE @상품명 END)
						,납입방법			= (CASE WHEN ISNULL(@납입방법, '') = '' THEN 납입방법 ELSE @납입방법 END)

						,계약자주민번호		= (CASE WHEN ISNULL(@계약자주민번호, '') = '' THEN 계약자주민번호 ELSE @계약자주민번호 END)
						,계약자연락처		= (CASE WHEN ISNULL(@계약자연락처, '') = '' THEN 계약자연락처 ELSE @계약자연락처 END)
						,계약자주소			= (CASE WHEN ISNULL(@계약자주소, '') = '' THEN 계약자주소 ELSE @계약자주소 END)

						,주피보험자주민번호	= (CASE WHEN ISNULL(@주피보험자주민번호, '') = '' THEN 주피보험자주민번호 ELSE @주피보험자주민번호 END)
						,주피보험자연락처	= (CASE WHEN ISNULL(@주피보험자연락처, '') = '' THEN 주피보험자연락처 ELSE @주피보험자연락처 END)
						/*
						,자동이체은행명		= (CASE WHEN ISNULL(@자동이체은행명, '') = '' THEN 자동이체은행명 ELSE @자동이체은행명 END)
						,자동이체계좌번호	= (CASE WHEN ISNULL(@자동이체계좌번호, '') = '' THEN 자동이체계좌번호 ELSE @자동이체계좌번호 END)
						,자동이체예금주		= (CASE WHEN ISNULL(@자동이체예금주, '') = '' THEN 자동이체예금주 ELSE @자동이체예금주 END)
						*/
						,이체일				= (CASE WHEN ISNULL(@이체일, '') = '' THEN 이체일 ELSE @이체일 END)
						,계약상태_원수사	= (CASE WHEN ISNULL(@계약상태, '') = '' THEN 계약상태_원수사 ELSE @계약상태 END)

						,수정사원코드		= @등록사원코드
						,수정일자			= GETDATE()
				FROM	계약_장기신계약업로드 AS A
				WHERE	보험사코드 = @보험사코드
				AND		증권번호 = @증권번호
				AND		접수상태 = @접수상태
			END
			ELSE
			BEGIN
				INSERT INTO 계약_장기신계약업로드(
					보험사코드, 증권번호, 접수상태, 모집인사용인코드
					,원보험료, 실납입보험료, 월납환산P, 보험가입금액
					,계약일자, 계약자명, 주피보험자, 상품명, 납입방법
					,계약자주민번호, 계약자연락처, 계약자주소
					,주피보험자주민번호, 주피보험자연락처, 이체일, 계약상태_원수사
					--,자동이체은행명, 자동이체계좌번호, 자동이체예금주
					,등록사원코드, 수정사원코드
				) VALUES (
					@보험사코드, @증권번호, @접수상태, @FP코드
					,@보험료, @실보험료, @월납환산P, @보험가입금액
					,@계약일자, @계약자명, @주피보험자, @상품명, @납입방법
					,@계약자주민번호, @계약자연락처, @계약자주소
					,@주피보험자주민번호, @주피보험자연락처, @이체일, @계약상태
					--,@자동이체은행명, @자동이체계좌번호, @자동이체예금주
					,@등록사원코드, @등록사원코드
				)
			END
		END -- END OF IF ISNULL(@증권번호, '') <> ''
	END -- END OF IF @구분 = 'i'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END