









-- =============================================
-- Author:		Y.H.Y
-- Create date: 2019.05.02
-- Description:	경리회계 미환수관리 상환안내문 저장

-- 
-- =============================================
CREATE PROCEDURE [dbo].[P_경리회계_미환수관리_상환안내문_저장]
@MOD					AS VARCHAR(1)
, @사원코드				AS VARCHAR(10)
, @일련번호				AS BIGINT
, @지급년월				AS VARCHAR(6)
, @귀속년도				AS VARCHAR(4)
, @정산기준년월			AS VARCHAR(6)
, @요청금액				AS NUMERIC(18, 0)
, @상환기한				AS VARCHAR(8)
, @발송일자				AS VARCHAR(8)
, @발송방식				AS VARCHAR(3)	--공통코드(IS1427, 미환수 사건발송방식) - 01:우편, 02:이메일, 03:직접방문, 04:기타
, @등록사원코드			AS VARCHAR(10)
, @등록일자				AS DATETIME
, @수정사원코드			AS VARCHAR(10)
, @수정일자				AS DATETIME
, @비고					AS VARCHAR(255)

AS
DECLARE @문서번호	AS  NVARCHAR(12)
;
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @MOD = 'I'
	BEGIN
		--문서번호 포맷 : 년월일+4자리(EX.201905200001), 단 일련번호가 5자리(10000) 이상인 경우 RIGHT 4자리로 함.
		SELECT  @문서번호		=	(select CONVERT(VARCHAR,GETDATE(),112)
									+CASE 
										WHEN max(일련번호)+1 >= 1000 THEN RIGHT(CONVERT(VARCHAR,max(일련번호)+1),4)
										WHEN max(일련번호)+1 < 1000 AND max(일련번호)+1 >= 1000	THEN '0'  +RIGHT(CONVERT(VARCHAR,max(일련번호)+1),4)
										WHEN max(일련번호)+1 < 100  AND max(일련번호)+1 >= 10	THEN '00' +RIGHT(CONVERT(VARCHAR,max(일련번호)+1),4) 
										WHEN max(일련번호)+1 < 10  AND max(일련번호)+1 >= 1		THEN '000'+RIGHT(CONVERT(VARCHAR,max(일련번호)+1),4) 
										ELSE '0000'
									 END as 문서번호 
									 from Pay_미환수_상환안내문)

		INSERT INTO 
			Pay_미환수_상환안내문 
		( 
			문서번호	, 사원코드	, 지급년월	, 귀속년도		, 정산기준년월	
			, 요청금액	, 상환기한	, 발송일자	, 발송방식		, 등록사원코드	
			, 등록일자	, 비고
		) VALUES (
			
			@문서번호	, @사원코드	, @지급년월		, @귀속년도		, @정산기준년월	
			, @요청금액	, @상환기한	, @발송일자		, @발송방식		, @등록사원코드	
			, GETDATE()	, @비고
		)

	END--END IF @MOD = 'I'

	IF @MOD = 'U'
	BEGIN
		UPDATE 
			Pay_미환수_상환안내문
		SET 
			귀속년도		= @귀속년도
			, 정산기준년월	= @정산기준년월
			, 요청금액		= @요청금액
			, 상환기한		= @상환기한
			, 발송일자		= @발송일자
			, 발송방식		= @발송방식
			, 수정사원코드	= @수정사원코드
			, 수정일자		= GETDATE()
			, @비고			= @비고
		WHERE 일련번호		= @일련번호

	END--END IF @MOD = 'U'

	IF @MOD = 'D'
	BEGIN

		DELETE 
			Pay_미환수_상환안내문 
		WHERE 일련번호 = @일련번호

		
	END--END IF @MOD = 'D'
   
   SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

