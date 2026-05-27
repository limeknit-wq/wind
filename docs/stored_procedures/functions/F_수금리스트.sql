-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION
-- =============================================
-- Author:		오종민
-- Create date: 2016.07.13
-- Description:	수금리스트 최종회차, 최종월도 조회
/*
	REASON - 같은 기준년월에 증권번호 2개이상일 경우
	다건 분석은 입금일자 값이 존재 CASE를 3가지로 분류한다.
	1. 입금일자 값이 모두없는 경우		> 0 AND = 0
	2. 입금일자 값이 모두있는 경우		= 0 AND > 0
	3. 입금일자 최소 한개이상 있는 경우	> 0 AND > 0

	* 최종입금일 존재					: 최종월도/납입횟수 - 최대
	* 최종입금일 NULL AND 입금액 > 0	: 최종월도/납입횟수 - 최대
	* 최종입금일 NULL AND 입금액 <= 0	: 최종월도/납입횟수 - 최소
	* 최종입금일 OX 일 경우				: 최종입금일 O 인 것 중 최종월도/납입횟수 - 최대로

	기존 TAMS에 있던 UFN_GET_IS_COLLECTLIST_FOR_SELECT_02 함수 인용
*/
-- =============================================
CREATE FUNCTION [dbo].[F_수금리스트](
	@업적년월		varchar(6)
	, @증권번호		varchar(20)
	, @보험사코드	varchar(10)
)
RETURNS TABLE 
AS
RETURN 
(
	SELECT	A.업적년월
	,		A.보험사코드
	,		A.증권번호
	,		CASE
			WHEN B.DATA_TYPE = 'MAX'	THEN MAX(ISNULL(CONVERT(INT, A.납입회차), 0))
			WHEN B.DATA_TYPE = 'SHAKE'	THEN	(
												SELECT	MAX(CONVERT(INT, 납입회차)) 
												FROM	계약_수금마스터  WITH (NOLOCK)
												WHERE	업적년월	= A.업적년월
												AND		보험사코드	= A.보험사코드
												AND		증권번호	= A.증권번호
												AND		ISNULL(최종입금일, '') <> ''
												)
			ELSE MIN(ISNULL(CONVERT(INT, A.납입회차), 0))
			END													AS 납입회차
				
	,		CASE
			WHEN B.DATA_TYPE = 'MAX'	THEN MAX(ISNULL(A.최종월도, 0))
			WHEN B.DATA_TYPE = 'SHAKE'	THEN	(
												SELECT	MAX(최종월도)
												FROM	계약_수금마스터  WITH (NOLOCK)
												WHERE	업적년월	= A.업적년월
												AND		보험사코드	= A.보험사코드
												AND		증권번호	= A.증권번호
												AND		ISNULL(최종입금일, '') <> ''
												)
			ELSE MIN(ISNULL(A.최종월도, 0))
			END													AS 최종월도
				
	,		CASE
			WHEN B.DATA_TYPE = 'MAX'	THEN MAX(ISNULL(A.최종입금일, 0))
			WHEN B.DATA_TYPE = 'SHAKE'	THEN	(
												SELECT	MAX(최종입금일)
												FROM	계약_수금마스터  WITH (NOLOCK)
												WHERE	업적년월	= A.업적년월
												AND		보험사코드	= A.보험사코드
												AND		증권번호	= A.증권번호
												AND		ISNULL(최종입금일, '') <> ''
												)
			ELSE MIN(ISNULL(A.최종입금일, 0))
			END													AS 최종입금일

	,		CASE
			WHEN B.DATA_TYPE = 'MAX'	THEN MAX(A.수금상태)
			WHEN B.DATA_TYPE = 'SHAKE'	THEN	(
												SELECT	MAX(수금상태)
												FROM	계약_수금마스터  WITH (NOLOCK)
												WHERE	업적년월	= A.업적년월
												AND		보험사코드	= A.보험사코드
												AND		증권번호	= A.증권번호
												AND		ISNULL(최종입금일, '') <> ''
												)
			ELSE MIN(A.수금상태)
			END													AS 수금상태
	,		CASE
			WHEN B.DATA_TYPE = 'MAX'	THEN MAX(A.계약상태)
			WHEN B.DATA_TYPE = 'SHAKE'	THEN	(
												SELECT	MAX(계약상태)
												FROM	계약_수금마스터  WITH (NOLOCK)
												WHERE	업적년월	= A.업적년월
												AND		보험사코드	= A.보험사코드
												AND		증권번호	= A.증권번호
												AND		ISNULL(최종입금일, '') <> ''
												)
			ELSE MIN(A.계약상태)
			END													AS 계약상태
	FROM	계약_수금마스터 as A WITH (NOLOCK)
			INNER JOIN	(
						SELECT	A.업적년월
						,		A.보험사코드
						,		A.증권번호
						,		CASE
								WHEN A.보험사코드 IN ('ISR101', 'ISR102', 'ISR203') THEN 'MAX'
								--다건 중 입금일자 최소 한개이상 있는 경우
								WHEN ISNULL(SUM(EMPTY_DATA), 0) > 0 AND ISNULL(SUM(FULL_DATA), 0) > 0											THEN 'SHAKE'
								--다건중 모두 최종입금일이 있는 경우
								WHEN (ISNULL(SUM(EMPTY_DATA), 0) = 0 AND ISNULL(SUM(FULL_DATA), 0) > 0)											THEN 'MAX'
								--다건중 모두 최종입금일이 없는 경우
								WHEN ISNULL(SUM(EMPTY_DATA), 0) > 0 AND ISNULL(SUM(FULL_DATA), 0) = 0 AND ISNULL(MAX(A.입금보험료), 0) > 0		THEN 'MAX'
								WHEN ISNULL(SUM(EMPTY_DATA), 0) > 0 AND ISNULL(SUM(FULL_DATA), 0) = 0 AND ISNULL(MAX(A.입금보험료), 0) <= 0		THEN 'MIN'
								END DATA_TYPE
						FROM	(
								SELECT	A.업적년월
								,		A.보험사코드
								,		A.증권번호
								,		A.입금보험료
								,		CASE WHEN ISNULL(A.최종입금일, '') = '' THEN 1 ELSE 0 END EMPTY_DATA
								,		CASE WHEN ISNULL(A.최종입금일, '') = '' THEN 0 ELSE 1 END FULL_DATA
								FROM	계약_수금마스터										A	WITH (NOLOCK)
								WHERE	A.업적년월 = @업적년월
									
								AND		CASE WHEN @증권번호 = '' OR @증권번호 = '%' THEN '1' ELSE A.증권번호 END 
									=	CASE WHEN @증권번호 = '' OR @증권번호 = '%' THEN '1' ELSE @증권번호 END
									
								AND		CASE WHEN @보험사코드 = '' OR @보험사코드 = '%' THEN '1' ELSE A.보험사코드 END 
									=	CASE WHEN @보험사코드 = '' OR @보험사코드 = '%' THEN '1' ELSE @보험사코드 END
								) as A
						GROUP BY A.업적년월, A.보험사코드, A.증권번호
						) as B
				ON	A.업적년월 = B.업적년월 AND A.보험사코드 = B.보험사코드 AND A.증권번호 = B.증권번호
	WHERE	A.업적년월 = @업적년월

	AND		CASE WHEN @증권번호 = '' OR @증권번호 = '%' THEN '1' ELSE A.증권번호 END 
		=	CASE WHEN @증권번호 = '' OR @증권번호 = '%' THEN '1' ELSE @증권번호 END

	AND		CASE WHEN @보험사코드 = '' OR @보험사코드 = '%' THEN '1' ELSE A.보험사코드 END 
		=	CASE WHEN @보험사코드 = '' OR @보험사코드 = '%' THEN '1' ELSE @보험사코드 END

	GROUP BY A.업적년월, A.보험사코드, A.증권번호, B.DATA_TYPE
)

