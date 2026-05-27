-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.07
-- Description:	갱신대상건

-- exec P_RenewalTargetContractList_갱신대상건 '0000000001','','218023','20160','20170101'
-- =============================================
CREATE PROCEDURE [dbo].[P_RenewalTargetContractList_갱신대상건]
@점포코드		AS NVARCHAR(10)
, @보험사코드	AS NVARCHAR(10)
--, @수납상태		AS NVARCHAR(10)
, @사원코드		AS NVARCHAR(10)
, @시작일자		AS NVARCHAR(8)
, @종료일자		AS NVARCHAR(9)
AS
BEGIN

	SET NOCOUNT ON;

    SELECT	CD.단축본부명 as 본부명
	,		CD.지사명
	,		CD.지점명
	,		RC.모집사원코드
	,		RC.모집_사원명
	,		RC.보험사명
	,		RC.증권번호
	,		RC.상품명
	,		RC.계약일자
	,		RC.보험개시일자
	,		RC.보험종기일자
	,		RC.차량번호
	,		RC.계약자
	,		RC.피보험자
	,		RC.보험료
	
	
	FROM	계약마스터_자동차2V							RC WITH(NOLOCK)
			INNER JOIN F_ORG_TopDown_현시점(@점포코드)	CD ON RC.모집_점포코드 = CD.점포코드

	WHERE	RC.보험사코드		LIKE @보험사코드 +'%'
	AND		RC.보험종기일자		BETWEEN @시작일자 AND @종료일자
	AND		RC.모집사원코드		LIKE @사원코드 + '%'
 
END

