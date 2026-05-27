-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.01
-- DescriptiON:	수금리스트 리포트

-- EXEC P_CollectionList_FP_수금리스트_리포트 '201702','207309'

-- =============================================
CREATE PROCEDURE [dbo].[P_CollectionList_FP_수금리스트_리포트]
@업적년월			AS VARCHAR(6)
,@보험사코드		AS VARCHAR(10)
,@사원코드			AS VARCHAR(10)
,@증권번호			AS VARCHAR(20)
,@계약자명			AS VARCHAR(30)
,@최종월도			AS VARCHAR(6)
,@계약상태			AS VARCHAR(10)
,@연체구분			AS VARCHAR(10)
,@시작회자			AS VARCHAR(10)
,@종료회자			AS VARCHAR(10)
AS
BEGIN
	 
	SET NOCOUNT ON;

	/*************************************************************************************************************************************************************************************************
	 1.메인
	*************************************************************************************************************************************************************************************************/
	SELECT	사원명+'님의 수금리스트'	AS 타이틀
	,		지점명 AS 소속조직명, @업적년월 AS 기준년월, 사원코드, 사원명
	FROM	사원마스터_시점별V
	WHERE	사원코드 = @사원코드
	AND		@업적년월 BETWEEN 시작년월 AND 종료년월

	/*************************************************************************************************************************************************************************************************
	 1.수금 리스트
	*************************************************************************************************************************************************************************************************/

	SELECT	ISNULL(s1.NM_CODE, '')	AS 보험사
	,		A.증권번호
	,		CASE WHEN A.계약자명 <> '' AND CHARINDEX ('*', A.계약자명) = 0 THEN A.계약자명 ELSE OC.계약자명 END		AS 계약자명
	,		ISNULL(보험료, 0)		AS 보험료
	,		ISNULL(A.계약일자, '')	AS 계약일자
	,		A.최종월도
	,		A.납입회차
	,		S3.NM_CODE				AS 계약상태
	,		A.최종입금일
	,		A.수금방법				AS 수금방법

	,		A.수금인사번
	,		A.수금인사원명

	,		ISNULL(OC.상품명,'')					AS 비고

	FROM	계약_수금마스터				A WITH(nolock)
			LEFT OUTER JOIN 계약마스터V OC WITH(NOLOCK) ON A.보험사코드 = OC.보험사코드 AND A.증권번호 = OC.증권번호
			LEFT OUTER JOIN SY_HRCODE	S1 ON S1.CD_CODE = A.보험사코드 AND S1.CL_CODE = 'IS01'
			LEFT OUTER JOIN SY_HRCODE	S3 ON S3.CD_CODE = A.계약상태	AND S3.CL_CODE = 'IS100'

	WHERE	A.업적년월				= @업적년월
		AND		A.보험사코드			LIKE @보험사코드 + '%'
		AND		A.증권번호				LIKE @증권번호 + '%'
		AND		A.납입회차				BETWEEN CAST(@시작회자 AS INT) AND CAST(@종료회자 AS INT)

		/*AND		(CASE WHEN @매칭여부 = 'Y' THEN a.수금인사번 ELSE 1 END = CASE WHEN @매칭여부 ='Y' THEN '203739' ELSE 1 END
				AND		CASE WHEN @매칭여부 = 'Y' THEN  isnull(OC.수금_점포코드, '') ELSE 1 END = CASE WHEN @매칭여부 ='Y' THEN '' ELSE 1 END)

		AND		(CASE WHEN @매칭여부 = 'N' THEN a.수금인사번 ELSE 1 END <> CASE WHEN @매칭여부 ='N' THEN '203739' ELSE 1 END
				AND		CASE WHEN @매칭여부 = 'N' THEN  isnull(OC.수금_점포코드, '') ELSE 1 END <> CASE WHEN @매칭여부 ='N' THEN '' ELSE 1 END)
		*/

		AND		ISNULL(A.수금인사번,'')	= @사원코드 
		AND		ISNULL(A.계약자명,'')	LIKE @계약자명 +'%' 
		AND		ISNULL(A.최종월도,'')	LIKE @최종월도 +'%'
		AND		ISNULL(A.계약상태,'')	LIKE @계약상태 +'%'
		-- 연체구분 00:당월, 01:1연체, 02:2연체, 03:3연체, 04:4연체이상
		AND		(CASE WHEN @연체구분 = '00' THEN A.최종월도 ELSE '1' END)
			=	(CASE WHEN @연체구분 = '00' THEN @업적년월 ELSE '1' END)

		AND		(CASE WHEN @연체구분 = '01' THEN A.최종월도 ELSE '1' END )
			=	(CASE WHEN @연체구분 = '01' THEN RIGHT(LEFT(CAST(DATEADD(mm, -1, @업적년월 + '01') AS NVARCHAR(20)), 10), 4) + LEFT(CAST(DATEADD(mm, -1, @업적년월 + '01') AS NVARCHAR(20)), 2) ELSE '1' END )

		AND		(CASE WHEN @연체구분 = '02' THEN A.최종월도 ELSE '1' END )
			=	(CASE WHEN @연체구분 = '02' THEN RIGHT(LEFT(CAST(DATEADD(mm, -2, @업적년월 + '01') AS NVARCHAR(20)), 10), 4) + LEFT(CAST(DATEADD(mm, -2, @업적년월 + '01') AS NVARCHAR(20)), 2) ELSE '1' END )

		AND		(CASE WHEN @연체구분 = '03' THEN A.최종월도 ELSE '1' END )
			=	(CASE WHEN @연체구분 = '03' THEN RIGHT(LEFT(CAST(DATEADD(mm, -3, @업적년월 + '01') AS NVARCHAR(20)), 10), 4) + LEFT(CAST(DATEADD(mm, -3, @업적년월 + '01') AS NVARCHAR(20)), 2) ELSE '1' END )

		AND		(CASE WHEN @연체구분 = '04' THEN A.최종월도 ELSE '1' END )
			=	(CASE WHEN @연체구분 = '04' THEN RIGHT(LEFT(CAST(DATEADD(mm, -4, @업적년월 + '01') AS NVARCHAR(20)), 10), 4) + LEFT(CAST(DATEADD(mm, -4, @업적년월 + '01') AS NVARCHAR(20)), 2) ELSE '1' END )

		AND		(CASE WHEN @연체구분 = '05' THEN A.최종월도 ELSE '1' END )
			=	(CASE WHEN @연체구분 = '05' THEN RIGHT(LEFT(CAST(DATEADD(mm, -5, @업적년월 + '01') AS NVARCHAR(20)), 10), 4) + LEFT(CAST(DATEADD(mm, -5, @업적년월 + '01') AS NVARCHAR(20)), 2) ELSE '1' END )

		AND		(CASE WHEN @연체구분 = '06' THEN A.최종월도 ELSE '1' END )
			=	(CASE WHEN @연체구분 = '06' THEN RIGHT(LEFT(CAST(DATEADD(mm, -6, @업적년월 + '01') AS NVARCHAR(20)), 10), 4) + LEFT(CAST(DATEADD(mm, -6, @업적년월 + '01') AS NVARCHAR(20)), 2) ELSE '1' END )

		AND		(CASE WHEN @연체구분 = '07' THEN A.최종월도 ELSE '1' END )
			=	(CASE WHEN @연체구분 = '07' THEN RIGHT(LEFT(CAST(DATEADD(mm, -7, @업적년월 + '01') AS NVARCHAR(20)), 10), 4) + LEFT(CAST(DATEADD(mm, -7, @업적년월 + '01') AS NVARCHAR(20)), 2) ELSE '1' END )

		AND		(CASE WHEN @연체구분 = '08' THEN A.최종월도 ELSE '1' END )
			=	(CASE WHEN @연체구분 = '08' THEN RIGHT(LEFT(CAST(DATEADD(mm, -8, @업적년월 + '01') AS NVARCHAR(20)), 10), 4) + LEFT(CAST(DATEADD(mm, -8, @업적년월 + '01') AS NVARCHAR(20)), 2) ELSE '1' END )

		AND		(CASE WHEN @연체구분 = '09' THEN A.최종월도 ELSE '1' END )
			=	(CASE WHEN @연체구분 = '09' THEN RIGHT(LEFT(CAST(DATEADD(mm, -9, @업적년월 + '01') AS NVARCHAR(20)), 10), 4) + LEFT(CAST(DATEADD(mm, -9, @업적년월 + '01') AS NVARCHAR(20)), 2) ELSE '1' END )

		AND		(CASE WHEN @연체구분 = '10' THEN A.최종월도 ELSE '1' END )
			<=	(CASE WHEN @연체구분 = '10' THEN RIGHT(LEFT(CAST(DATEADD(mm, -10, @업적년월 + '01') AS NVARCHAR(20)), 10), 4) + LEFT(CAST(DATEADD(mm, -10, @업적년월 + '01') AS NVARCHAR(20)), 2) ELSE '1' END )

		AND		(CASE WHEN @연체구분 = '10' THEN LEN(A.최종월도) ELSE '1' END )
			=	(CASE WHEN @연체구분 = '10' THEN 6 ELSE '1' END )
	
END

