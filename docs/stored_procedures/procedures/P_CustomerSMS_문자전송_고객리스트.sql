-- =============================================
-- Author:		S.H.J
-- Create date: 2016.11.29
-- Description:	문자전송 - 고객리스트

-- P_CustomerSMS_문자전송_고객리스트 '0000000001','201379','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_CustomerSMS_문자전송_고객리스트]
 @점포코드			AS	NVARCHAR(10)
,@관리사원코드		AS	NVARCHAR(10)
,@고객명			AS	NVARCHAR(30)

,@고객그룹			AS	NVARCHAR(20)
		
 
AS
BEGIN
 
	SET NOCOUNT ON;
	
	-- 그룹 조회
	SELECT '- 전체 -' NM_GROUP,0 SEQ_GROUP,0 NO_SORT
		
	UNION ALL


	SELECT DISTINCT NM_GROUP, SEQ_GROUP,NO_SORT
	FROM IS_CUSTOMERGROUP
	WHERE NO_EMP = @관리사원코드

	-- 고객리스트

	SELECT	0			AS 체크
	,		A.고객번호	
	,		A.고객명
	,		REPLACE(A.휴대폰,'*','') AS 휴대폰										
	,		A.관리사원코드									
	,		B.사원명						
								
			
	FROM	계약_고객마스터 A	
			LEFT OUTER JOIN IS_CUSTOMERINGROUP GP			ON A.고객번호 = GP.NO_CUSTOMER AND A.관리사원코드 = GP.DELEGATEMPNO
			LEFT OUTER JOIN 사원마스터			B(nolock)	ON A.관리사원코드 = B.사원코드
			INNER JOIN F_ORG_TopDown_현시점(@점포코드) C	ON B.직상점포 = C.점포코드

	WHERE	B.점포코드 IS NOT NULL
	AND		A.관리사원코드	LIKE @관리사원코드 +'%' 
	AND		A.고객명		LIKE @고객명	+'%'
	AND		ISNULL(A.휴대폰,'') <> ''				-- 휴대폰번호 없는 고객 제외
	AND		LEN(REPLACE(A.휴대폰,'*','')) > 10		-- 휴대폰번호 잘못들어간 고객 제외
	AND		ISNULL(GP.SEQ_GROUP,'') LIKE @고객그룹 +'%'  

	ORDER BY A.고객번호	



END

