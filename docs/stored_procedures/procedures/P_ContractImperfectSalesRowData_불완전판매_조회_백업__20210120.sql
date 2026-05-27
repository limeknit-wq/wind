
-- =============================================
-- Author:		박지영
-- Create date: 2020.01.06
-- Description:	불완전판매 조회


-- select * from 리스크_불완전판매
-- EXEC P_ContractImperfectSalesRowData_불완전판매_조회 '0000000000', '', '', '20000101', '99991231', '', '', ''
-- =============================================


-- 생성
CREATE PROCEDURE [dbo].[P_ContractImperfectSalesRowData_불완전판매_조회_백업__20210120]
(
	@점포코드			varchar(10)		= ''
	,@보험사코드		varchar(10)		= ''
	,@증권번호			varchar(50)		= ''
	,@시작일자			varchar(8)		= ''
	,@종료일자			varchar(8)		= ''
	,@관련사원코드		varchar(10)		= ''
	,@보종				varchar(100)	= ''
	,@불판사유코드		varchar(10)		= ''
	,@보험사구분		varchar(10)		= ''
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	A.접수번호
			,A.처리일자
			,A.불판사유코드

			, B.사업단명 AS 사업단명
			, B.본부명 AS 본부명
			, B.지점명 AS 지점명
			, A.관련사원코드
			, B.사원명 AS 사원명

			, A.증권번호
			, A.보험사코드
			, C.보종코드 AS 보종
			, C.실보험료 AS 보험료
			, C.최종납입회차 AS 회차
			, C.계약자명 AS 계약자
			, C.계약일자
			, C.계약상태
			, C.상품명
			, C.모집_사원명 AS 모집인
			, D.사원명 AS 수금인
			, A.비고

			, 0 AS CHK
	
	FROM 리스크_불완전판매 AS A
	LEFT OUTER JOIN
			사원마스터v AS B
	ON		A.관련사원코드 = B.사원코드
	LEFT OUTER JOIN
			계약마스터v AS C
	ON		A.증권번호 = C.증권번호

	LEFT OUTER JOIN 
			사원마스터 AS D 
	ON		D.사원코드 = C.수금사원코드

	INNER JOIN
			F_ORG_TopDown(@점포코드) F 
	on		B.직상점포코드 = F.점포코드
	INNER JOIN
			SY_HRCODE HR
	ON		A.보험사코드 = HR.CD_CODE
	AND		HR.CL_CODE = 'IS01'
	AND		HR.STR_RELATION2 LIKE @보험사구분+'%'
	WHERE A.처리일자 BETWEEN @시작일자 AND @종료일자
	AND	A.증권번호 LIKE '%'+@증권번호+'%'	
	AND	A.보험사코드 LIKE @보험사코드+'%'
	AND A.관련사원코드 LIKE @관련사원코드 +'%'

	AND (	CASE WHEN ISNULL(@보종,'')='' THEN 'A'
			ELSE C.보종코드 
			END
	) LIKE (CASE WHEN ISNULL(@보종,'')='' THEN 'A'
			ELSE '%'+@보종+'%'
			END
	)

	AND (	CASE WHEN ISNULL(@불판사유코드,'')='' THEN 'A'
			ELSE A.불판사유코드 
			END
	) = (CASE WHEN ISNULL(@불판사유코드,'')='' THEN 'A'
			ELSE @불판사유코드
			END
	)

	ORDER BY 처리일자
	

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END