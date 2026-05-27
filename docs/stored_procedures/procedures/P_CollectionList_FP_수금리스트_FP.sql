-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.05
-- Description:	수금리스트 - FP

-- EXEC P_CollectionList_FP_수금리스트_FP '201510','','201169','','','','','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_CollectionList_FP_수금리스트_FP]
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
--,@수금상태			AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	--건별중 최종마지막 작업일자
    SELECT  CONVERT( NVARCHAR(22), DATEADD( DAY, 0, MAX( A.수정일자 ) ), 120 ) + ' 현재' AS 최종수정일
    FROM    계약_수금마스터  A   WITH(NOLOCK)
    WHERE   A.업적년월 = @업적년월


--              2016.02.12  박종규  :   전체 조회시에는 현행대로 하되
--                                      특정 원수사만 조회할때는 해당 원수사의 최종 작업시간이
--                                      표기가 되게

    AND CASE @보험사코드 WHEN '' THEN LEFT(A.보험사코드,3)
						 WHEN 'ISR1' THEN LEFT(A.보험사코드,4)
						 WHEN 'ISR2' THEN LEFT(A.보험사코드,4)
						 ELSE  A.보험사코드	END
		= 
		CASE @보험사코드 WHEN '' THEN 'ISR'
						 WHEN 'ISR1' THEN 'ISR1'
						 WHEN 'ISR2' THEN 'ISR2'
						 ELSE  @보험사코드	END


		SELECT	OC.수금_점포명	AS 지점
		,		S1.NM_CODE		AS 보험사 --A.보험사코드
		,		A.증권번호
		,		CASE WHEN A.계약자명 <> '' AND CHARINDEX ('*', A.계약자명) = 0 THEN A.계약자명 ELSE OC.계약자명 END		AS 계약자명
		,		A.보험료
		,		A.계약일자		
		,		A.최종월도	
		,		A.납입회차
		,		S3.NM_CODE		AS 계약상태 --A.계약상태	
		,		A.최종입금일	
		,		A.수금방법	
		,		A.이체일자
		,		A.계약자연락처

		,		ISNULL(OC.비고,'')					AS 비고

		,	    OC.모집사원코드 AS 모집인사번
		,	    OC.모집_사원명  AS 모집인사원명

		,		CONVERT(NVARCHAR(8), A.수정일자, 112)	AS 수정일자

		,		case when A.최종반영처리구분 = 'A01' then '입금보험료 O -> 최종월도 큰 것으로 업데이트'
				else '입금보험료 X -> 최종월도 작은 것으로 업데이트' end as 최종반영처리내용
 
		FROM	계약_수금마스터	A  WITH(NOLOCK) 
				LEFT OUTER JOIN 계약마스터V OC WITH(NOLOCK) ON A.보험사코드 = OC.보험사코드 AND A.증권번호 = OC.증권번호
				LEFT OUTER JOIN SY_HRCODE	S1 ON S1.CD_CODE = A.보험사코드 AND S1.CL_CODE = 'IS01'
				LEFT OUTER JOIN SY_HRCODE	S3 ON S3.CD_CODE = A.계약상태	AND S3.CL_CODE = 'IS100'

		WHERE	A.업적년월				= @업적년월
		AND		isnull(A.보험사코드,'')			LIKE @보험사코드 + '%'
		AND		isnull(A.증권번호,'')				LIKE @증권번호 + '%'
		AND		isnull(A.납입회차,1)				BETWEEN CAST(@시작회자 AS INT) AND CAST(@종료회자 AS INT)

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

