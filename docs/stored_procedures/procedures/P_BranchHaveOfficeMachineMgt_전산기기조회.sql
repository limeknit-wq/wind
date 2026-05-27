
 
CREATE PROC [dbo].[P_BranchHaveOfficeMachineMgt_전산기기조회]
/*========================================================*/
-- 작성일	:	2016.06.02
-- 작성자	:	 
-- 설명		:	전산기기 보유등록 - 조회
-- 변경이력	:	
--	P_BranchHaveOfficeMachineMgt_전산기기조회 '','',''
/*========================================================*/
 @점포코드			AS	NVARCHAR(10)
,@보험사코드		AS	NVARCHAR(10)
,@전산기기코드		AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON
 
    if isnull(@점포코드,'') = '' 
	   set @점포코드 ='0000000001'

	--신고자료
	SELECT	MC.일련번호
	,       OG.본부 						AS 본부코드 
	,		OG.본부명						AS 본부 
	,		OG.지점 						AS 지점코드
	,		OG.지점명						AS 지점


	,		MC.보험사코드
	,		MC.전산기기코드	
	,		MC.전산기기관리번호
	,		MC.설치일자
	,		MC.반납일자
	,		MC.비고
	,		OG.순서3

	FROM	점포_전산기기					MC
	        inner join F_ORG_TopDown(@점포코드) OG on MC.점포코드 = OG.점포코드   
			LEFT OUTER JOIN SY_HRCODE		S1	ON	S1.CL_CODE = 'IS01' AND MC.보험사코드 = S1.CD_CODE
			LEFT OUTER JOIN SY_HRCODE		S2	ON	S2.CL_CODE = 'IS140' AND MC.전산기기코드 = S2.CD_CODE
			
	WHERE	1=1 

	AND		CASE WHEN @보험사코드 = '' OR @보험사코드 = '%' THEN '1' ELSE MC.보험사코드 END
		=	CASE WHEN @보험사코드 = '' OR @보험사코드 = '%' THEN '1' ELSE @보험사코드 END

	AND		CASE WHEN @전산기기코드 = '' OR @전산기기코드 = '%' THEN '1' ELSE MC.전산기기코드 END
		=	CASE WHEN @전산기기코드 = '' OR @전산기기코드 = '%' THEN '1' ELSE @전산기기코드 END

  ORDER BY S1.NUM_RELATION4, MC.보험사코드, OG.순서3
	;

END
 