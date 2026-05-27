-- Type: SQL_SCALAR_FUNCTION


CREATE FUNCTION [dbo].[UFN_GET_VALUE_USERDEFINE_PREMIUM_SUM_V4]
/*========================================================*/
-- 작성일	:	2016.11.14
-- 작성자	:	BSPARK
-- 설명		:	사용자정의 지급 수수료 계산
-- 변경이력	:	
-- 
/*========================================================*/
(
 @커서_일련번호				AS	BIGINT
,@업적년월					AS	NVARCHAR(6)
,@점포코드					AS	NVARCHAR(10)
,@사원코드					AS	NVARCHAR(10)
,@커서_그룹타입				AS	NVARCHAR(10)
,@커서_그룹성적				AS	NVARCHAR(10)
,@커서_총합					AS	NUMERIC(18, 0)
)
RETURNS NUMERIC(18,0)
AS
BEGIN

DECLARE	@커서_서브_일련번호			AS BIGINT
,		@커서_메인_일련번호			AS BIGINT
,		@커서_보험사코드			AS NVARCHAR(10)
,		@커서_시작회차				AS SMALLINT
,		@커서_종료회차				AS SMALLINT
,		@커서_시작금액				AS NUMERIC(18, 0)
,		@커서_종료금액				AS NUMERIC(18, 0)

,		@커서_계산_필드1			AS NVARCHAR(1)
,		@커서_계산_값1				AS NUMERIC(18, 4)
,		@커서_계산_필드2			AS NVARCHAR(1)
,		@커서_계산_값2				AS NUMERIC(18, 4)
,		@커서__ARITHDESC			AS NVARCHAR(100)

,		@PAY_AMOUNT_SUM			AS	NUMERIC(18,0)
,		@PAY_AMOUNT				AS	NUMERIC(18,0)

,		@본부					AS	NVARCHAR(10)
,		@지사					AS	NVARCHAR(10)
,		@FA_DEPTCD				AS	NVARCHAR(10)
;
SET @PAY_AMOUNT_SUM = 0;
SET @PAY_AMOUNT = 0;

	--소속정보
	/*-------------------------------------------------------------------------*/
	SELECT	@본부			= HU.본부
	,		@지사			= HU.지사
	,		@점포코드		= HU.지점
	FROM	사원마스터_시점별V						HU
			--LEFT OUTER JOIN OG_DEPTCLASS	BR	WITH(NOLOCK)	ON	BR.DT_REORG = @업적년월 AND HU.CD_DEPT = BR.CD_DEPT
			--LEFT OUTER JOIN OG_DEPTCLASS	DV	WITH(NOLOCK)	ON	DV.DT_REORG = @업적년월 AND BR.CD_DIVISION = DV.CD_DEPT
			--LEFT OUTER JOIN OG_DEPTCLASS	RG	WITH(NOLOCK)	ON	RG.DT_REORG = @업적년월 AND DV.CD_DIVISION = RG.CD_DEPT
	WHERE	사원코드 = @사원코드
	AND		@업적년월 BETWEEN 시작년월 AND 종료년월
	;
	
	--증권별
	IF @커서_그룹타입 = 'E'
	BEGIN
	
		DECLARE OPER_CUR1 CURSOR FOR	(	
										SELECT	SUB_SEQNO
										,		MAIN_SEQNO
										,		ISRCORPCD
										,		S_PAIDTIMES
										,		E_PAIDTIMES
										,		S_AMOUNT
										,		E_AMOUNT
										,		OPER_FIELD1
										,		OPER_VALUE1
										,		OPER_FIELD2
										,		OPER_VALUE2
										,		ARITHDESC
										FROM	FAV4_USERDEFINE_PAY_TABLE	WITH(NOLOCK)
										WHERE	MAIN_SEQNO = @커서_일련번호
										)
		OPEN  OPER_CUR1
		FETCH NEXT FROM OPER_CUR1 INTO @커서_서브_일련번호, @커서_메인_일련번호, @커서_보험사코드, @커서_시작회차, @커서_종료회차, @커서_시작금액, @커서_종료금액, @커서_계산_필드1, @커서_계산_값1, @커서_계산_필드2, @커서_계산_값2, @커서__ARITHDESC

		WHILE (@@FETCH_STATUS = 0)
		BEGIN
				--보험사 그룹조건
				IF @커서_보험사코드 = 'ISR000'
				BEGIN
				--생손보전체
					SELECT	@PAY_AMOUNT		=	ISNULL(SUM(
												CASE ISNULL(@커서_계산_필드1, '')
												WHEN '+' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)
																END
												WHEN '-' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)
																END
												WHEN 'X' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))
																END
												WHEN '/' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))
																END
												ELSE ISNULL(K_PREMIUM, 0)
												END), 0)
					FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
					WHERE	ACCYYMM	= @업적년월
					--AND		CD_BRANCH = @점포코드
					AND		NO_EMP = @사원코드
					AND		ACCITEMCODE IN ('F0101','F0102','F0103')
					AND		YN_TARGET = 'T'
					AND		(PAIDTIMES BETWEEN @커서_시작회차 AND @커서_종료회차)
					AND		(K_PREMIUM BETWEEN @커서_시작금액 AND @커서_종료금액)
					;
				END
				ELSE IF @커서_보험사코드 = 'ISR100'
				BEGIN
				--생보사
					SELECT	@PAY_AMOUNT		=	ISNULL(SUM(
												CASE ISNULL(@커서_계산_필드1, '')
												WHEN '+' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)
																END
												WHEN '-' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)
																END
												WHEN 'X' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))
																END
												WHEN '/' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))
																END
												ELSE ISNULL(K_PREMIUM, 0)
												END), 0)
					FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
					WHERE	ACCYYMM	= @업적년월
					--AND		CD_BRANCH = @점포코드
					AND		NO_EMP = @사원코드
					AND		ACCITEMCODE IN ('F0101','F0102','F0103')
					AND		YN_TARGET = 'T'
					AND		LEFT(ISRCORPCD, 4) = 'ISR1'
					AND		(PAIDTIMES BETWEEN @커서_시작회차 AND @커서_종료회차)
					AND		(K_PREMIUM BETWEEN @커서_시작금액 AND @커서_종료금액)
					;
				END
				ELSE IF @커서_보험사코드 = 'ISR200'
				BEGIN
				--손보사
					SELECT	@PAY_AMOUNT		=	ISNULL(SUM(
												CASE ISNULL(@커서_계산_필드1, '')
												WHEN '+' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)
																END
												WHEN '-' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)
																END
												WHEN 'X' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))
																END
												WHEN '/' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))
																END
												ELSE ISNULL(K_PREMIUM, 0)
												END), 0)
					FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
					WHERE	ACCYYMM	= @업적년월
					--AND		CD_BRANCH = @점포코드
					AND		NO_EMP = @사원코드
					AND		ACCITEMCODE IN ('F0101','F0102','F0103')
					AND		YN_TARGET = 'T'
					AND		LEFT(ISRCORPCD, 4) = 'ISR2'
					AND		(PAIDTIMES BETWEEN @커서_시작회차 AND @커서_종료회차)
					AND		(K_PREMIUM BETWEEN @커서_시작금액 AND @커서_종료금액)
					;
				END
				ELSE IF @커서_보험사코드 = 'ISR777'
				BEGIN
				--생보사
					SELECT	@PAY_AMOUNT		=	ISNULL(SUM(
												CASE ISNULL(@커서_계산_필드1, '')
												WHEN '+' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)
																END
												WHEN '-' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)
																END
												WHEN 'X' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))
																END
												WHEN '/' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))
																END
												ELSE ISNULL(K_PREMIUM, 0)
												END), 0)
					FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
					WHERE	ACCYYMM	= @업적년월
					--AND		CD_BRANCH = @점포코드
					AND		NO_EMP = @사원코드
					AND		ACCITEMCODE IN ('F0101','F0102','F0103')
					AND		YN_TARGET = 'T'
					AND		LEFT(ISRCORPCD, 4) = 'ISR1'
					AND     LEFT(BOJONG_CODE, 2) = '생종'
					AND		(PAIDTIMES BETWEEN @커서_시작회차 AND @커서_종료회차)
					AND		(K_PREMIUM BETWEEN @커서_시작금액 AND @커서_종료금액)
					;
				END
				ELSE IF @커서_보험사코드 = 'ISR888'
				BEGIN
				--손보사
					SELECT	@PAY_AMOUNT		=	ISNULL(SUM(
												CASE ISNULL(@커서_계산_필드1, '')
												WHEN '+' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)
																END
												WHEN '-' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)
																END
												WHEN 'X' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))
																END
												WHEN '/' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))
																END
												ELSE ISNULL(K_PREMIUM, 0)
												END), 0)
					FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
					WHERE	ACCYYMM	= @업적년월
					--AND		CD_BRANCH = @점포코드
					AND		NO_EMP = @사원코드
					AND		ACCITEMCODE IN ('F0101','F0102','F0103')
					AND		YN_TARGET = 'T'
					AND		LEFT(ISRCORPCD, 4) = 'ISR2'
					AND     LEFT(BOJONG_CODE, 2) = '손보'
					AND		(PAIDTIMES BETWEEN @커서_시작회차 AND @커서_종료회차)
					AND		(K_PREMIUM BETWEEN @커서_시작금액 AND @커서_종료금액)
					;
				END
				ELSE 
				BEGIN
				--보험사별 (G999)
					SELECT	@PAY_AMOUNT		=	ISNULL(SUM(
												CASE ISNULL(@커서_계산_필드1, '')
												WHEN '+' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)
																END
												WHEN '-' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)
																END
												WHEN 'X' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))
																END
												WHEN '/' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))
																END
												ELSE ISNULL(K_PREMIUM, 0)
												END), 0)
					FROM	FAV4_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
					WHERE	ACCYYMM	= @업적년월
					--AND		CD_BRANCH = @점포코드
					AND		NO_EMP = @사원코드
					AND		ACCITEMCODE IN ('F0101','F0102','F0103')
					AND		YN_TARGET = 'T'
					AND		ISRCORPCD = @커서_보험사코드
					AND		(PAIDTIMES BETWEEN @커서_시작회차 AND @커서_종료회차)
					AND		(K_PREMIUM BETWEEN @커서_시작금액 AND @커서_종료금액)
					;
				END
				
			--총계 누적
			SET @PAY_AMOUNT_SUM = @PAY_AMOUNT_SUM + @PAY_AMOUNT;
			
			FETCH NEXT FROM OPER_CUR1 INTO @커서_서브_일련번호, @커서_메인_일련번호, @커서_보험사코드, @커서_시작회차, @커서_종료회차, @커서_시작금액, @커서_종료금액, @커서_계산_필드1, @커서_계산_값1, @커서_계산_필드2, @커서_계산_값2, @커서__ARITHDESC
		END

		CLOSE  OPER_CUR1
		DEALLOCATE  OPER_CUR1
	END

	--성적별
	ELSE IF @커서_그룹타입 = 'G'
	BEGIN
	
		DECLARE OPER_CUR1 CURSOR FOR	(	
										SELECT	SUB_SEQNO
										,		MAIN_SEQNO
										,		ISRCORPCD
										,		S_PAIDTIMES
										,		E_PAIDTIMES
										,		S_AMOUNT
										,		E_AMOUNT
										,		OPER_FIELD1
										,		OPER_VALUE1
										,		OPER_FIELD2
										,		OPER_VALUE2
										,		ARITHDESC
										FROM	FAV4_USERDEFINE_PAY_TABLE	WITH(NOLOCK)
										WHERE	MAIN_SEQNO = @커서_일련번호
										)
		OPEN  OPER_CUR1
		FETCH NEXT FROM OPER_CUR1 INTO @커서_서브_일련번호, @커서_메인_일련번호, @커서_보험사코드, @커서_시작회차, @커서_종료회차, @커서_시작금액, @커서_종료금액, @커서_계산_필드1, @커서_계산_값1, @커서_계산_필드2, @커서_계산_값2, @커서__ARITHDESC

		WHILE (@@FETCH_STATUS = 0)
		BEGIN
				--보험사 그룹조건
				IF @커서_보험사코드 = 'ISR000'
				BEGIN
				--생손보전체
					SELECT	@PAY_AMOUNT		=	ISNULL(SUM(
												CASE ISNULL(@커서_계산_필드1, '')
												WHEN '+' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)
																END
												WHEN '-' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)
																END
												WHEN 'X' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))
																END
												WHEN '/' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))
																END
												ELSE ISNULL(A.K_PREMIUM, 0)
												END), 0)
					FROM	(
							SELECT	ISNULL(SUM(K_PREMIUM), 0) AS K_PREMIUM
							FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
							WHERE	ACCYYMM	= @업적년월
							--AND		CD_BRANCH = @점포코드
							AND		NO_EMP = @사원코드
							AND		ACCITEMCODE IN ('F0101','F0102','F0103')
							AND		YN_TARGET = 'T'
							AND		(PAIDTIMES BETWEEN @커서_시작회차 AND @커서_종료회차)
							) A
					WHERE	1=1
					--AND		(A.K_PREMIUM BETWEEN @커서_시작금액 AND @커서_종료금액)
					AND		(@커서_총합 BETWEEN @커서_시작금액 AND @커서_종료금액)
					;
				END
				ELSE IF @커서_보험사코드 = 'ISR100'
				BEGIN
				--생보사
					SELECT	@PAY_AMOUNT		=	ISNULL(SUM(
												CASE ISNULL(@커서_계산_필드1, '')
												WHEN '+' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)
																END
												WHEN '-' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)
																END
												WHEN 'X' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))
																END
												WHEN '/' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))
																END
												ELSE ISNULL(A.K_PREMIUM, 0)
												END), 0)
					FROM	(
							SELECT	ISNULL(SUM(K_PREMIUM), 0) AS K_PREMIUM
							FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
							WHERE	ACCYYMM	= @업적년월
							--AND		CD_BRANCH = @점포코드
							AND		NO_EMP = @사원코드
							AND		ACCITEMCODE IN ('F0101','F0102','F0103')
							AND		YN_TARGET = 'T'
							AND		LEFT(ISRCORPCD, 4) = 'ISR1'
							AND		(PAIDTIMES BETWEEN @커서_시작회차 AND @커서_종료회차)
							) A
					WHERE	1=1
					--AND		(A.K_PREMIUM BETWEEN @커서_시작금액 AND @커서_종료금액)
					AND		(@커서_총합 BETWEEN @커서_시작금액 AND @커서_종료금액)
					;
				END
				ELSE IF @커서_보험사코드 = 'ISR200'
				BEGIN
				--손보사
					SELECT	@PAY_AMOUNT		=	ISNULL(SUM(
												CASE ISNULL(@커서_계산_필드1, '')
												WHEN '+' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)
																END
												WHEN '-' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)
																END
												WHEN 'X' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))
																END
												WHEN '/' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))
																END
												ELSE ISNULL(A.K_PREMIUM, 0)
												END), 0)
					FROM	(
							SELECT	ISNULL(SUM(K_PREMIUM), 0) AS K_PREMIUM
							FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
							WHERE	ACCYYMM	= @업적년월
							--AND		CD_BRANCH = @점포코드
							AND		NO_EMP = @사원코드
							AND		ACCITEMCODE IN ('F0101','F0102','F0103')
							AND		YN_TARGET = 'T'
							AND		LEFT(ISRCORPCD, 4) = 'ISR2'
							AND		(PAIDTIMES BETWEEN @커서_시작회차 AND @커서_종료회차)
							) A
					WHERE	1=1
					--AND		(A.K_PREMIUM BETWEEN @커서_시작금액 AND @커서_종료금액)
					AND		(@커서_총합 BETWEEN @커서_시작금액 AND @커서_종료금액)
					;
				END
				ELSE IF @커서_보험사코드 = 'ISR777'
				BEGIN
				--생보사
					SELECT	@PAY_AMOUNT		=	ISNULL(SUM(
												CASE ISNULL(@커서_계산_필드1, '')
												WHEN '+' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)
																END
												WHEN '-' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)
																END
												WHEN 'X' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))
																END
												WHEN '/' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))
																END
												ELSE ISNULL(A.K_PREMIUM, 0)
												END), 0)
					FROM	(
							SELECT	ISNULL(SUM(K_PREMIUM), 0) AS K_PREMIUM
							FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
							WHERE	ACCYYMM	= @업적년월
							--AND		CD_BRANCH = @점포코드
							AND		NO_EMP = @사원코드
							AND		ACCITEMCODE IN ('F0101','F0102','F0103')
							AND		YN_TARGET = 'T'
							AND		LEFT(ISRCORPCD, 4) = 'ISR1'
							AND     LEFT(BOJONG_CODE, 2) = '생종'
							AND		(PAIDTIMES BETWEEN @커서_시작회차 AND @커서_종료회차)
							) A
					WHERE	1=1
					--AND		(A.K_PREMIUM BETWEEN @커서_시작금액 AND @커서_종료금액)
					AND		(@커서_총합 BETWEEN @커서_시작금액 AND @커서_종료금액)
					;
				END
				ELSE IF @커서_보험사코드 = 'ISR888'
				BEGIN
				--생보사
					SELECT	@PAY_AMOUNT		=	ISNULL(SUM(
												CASE ISNULL(@커서_계산_필드1, '')
												WHEN '+' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)
																END
												WHEN '-' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)
																END
												WHEN 'X' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))
																END
												WHEN '/' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))
																END
												ELSE ISNULL(A.K_PREMIUM, 0)
												END), 0)
					FROM	(
							SELECT	ISNULL(SUM(K_PREMIUM), 0) AS K_PREMIUM
							FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
							WHERE	ACCYYMM	= @업적년월
							--AND		CD_BRANCH = @점포코드
							AND		NO_EMP = @사원코드
							AND		ACCITEMCODE IN ('F0101','F0102','F0103')
							AND		YN_TARGET = 'T'
							AND		LEFT(ISRCORPCD, 4) = 'ISR2'
							AND     LEFT(BOJONG_CODE, 2) = '손보'
							AND		(PAIDTIMES BETWEEN @커서_시작회차 AND @커서_종료회차)
							) A
					WHERE	1=1
					--AND		(A.K_PREMIUM BETWEEN @커서_시작금액 AND @커서_종료금액)
					AND		(@커서_총합 BETWEEN @커서_시작금액 AND @커서_종료금액)
					;
				END
				ELSE 
				BEGIN
				--보험사별 (G999)
					SELECT	@PAY_AMOUNT		=	ISNULL(SUM(
												CASE ISNULL(@커서_계산_필드1, '')
												WHEN '+' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(A.K_PREMIUM, 0) + ISNULL(@커서_계산_값1, 0)
																END
												WHEN '-' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE ISNULL(A.K_PREMIUM, 0) - ISNULL(@커서_계산_값1, 0)
																END
												WHEN 'X' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(A.K_PREMIUM, 0) * ISNULL(@커서_계산_값1, 0))
																END
												WHEN '/' THEN
																CASE ISNULL(@커서_계산_필드2, '')
																WHEN '+' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) + ISNULL(@커서_계산_값2, 0)
																WHEN '-' THEN (FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))) - ISNULL(@커서_계산_값2, 0)
																WHEN 'X' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) * ISNULL(@커서_계산_값2, 0))
																WHEN '/' THEN FLOOR((ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0)) / ISNULL(@커서_계산_값2, 0))
																ELSE FLOOR(ISNULL(A.K_PREMIUM, 0) / ISNULL(@커서_계산_값1, 0))
																END
												ELSE ISNULL(A.K_PREMIUM, 0)
												END), 0)
					FROM	(
							SELECT	ISNULL(SUM(K_PREMIUM), 0) AS K_PREMIUM
							FROM	FAV5_PREMIUM_EACHDATA_RESULT	WITH(NOLOCK)
							WHERE	ACCYYMM	= @업적년월
							--AND		CD_BRANCH = @점포코드
							AND		NO_EMP = @사원코드
							AND		ACCITEMCODE IN ('F0101','F0102','F0103')
							AND		YN_TARGET = 'T'
							AND		ISRCORPCD = @커서_보험사코드
							AND		(PAIDTIMES BETWEEN @커서_시작회차 AND @커서_종료회차)
							) A
					WHERE	1=1
					--AND		(A.K_PREMIUM BETWEEN @커서_시작금액 AND @커서_종료금액)
					AND		(@커서_총합 BETWEEN @커서_시작금액 AND @커서_종료금액)
					;
				END
			
			--총계 누적
			SET @PAY_AMOUNT_SUM = @PAY_AMOUNT_SUM + @PAY_AMOUNT;
			
			FETCH NEXT FROM OPER_CUR1 INTO @커서_서브_일련번호, @커서_메인_일련번호, @커서_보험사코드, @커서_시작회차, @커서_종료회차, @커서_시작금액, @커서_종료금액, @커서_계산_필드1, @커서_계산_값1, @커서_계산_필드2, @커서_계산_값2, @커서__ARITHDESC
		END

		CLOSE  OPER_CUR1
		DEALLOCATE  OPER_CUR1
	END
		
	RETURN @PAY_AMOUNT_SUM;
	
END

