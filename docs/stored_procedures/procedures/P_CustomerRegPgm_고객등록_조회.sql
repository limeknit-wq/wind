-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.03
-- Description:	고객등록_조회

-- exec [P_CustomerRegPgm_고객등록_조회] '0000000001','',''

--SELECT * FROM IS_CUSTOMER ORDER BY  DT_MODIFY DESC
-- =============================================
CREATE PROCEDURE [dbo].[P_CustomerRegPgm_고객등록_조회]
 @점포코드				AS	NVARCHAR(10)
,@관리사원코드			AS	NVARCHAR(10)
,@고객명				AS	NVARCHAR(30)
--,@RES_CUSTOMER			AS	NVARCHAR(20)

AS
BEGIN

	SET NOCOUNT ON;

	    SELECT A.고객명										

		,		A.관리사원코드									
		,		B.사원명						
	
		,		A.전화
		,		A.휴대폰

		,		A.직장명
		,		A.이메일
												
		,		A.주민등록지우편번호		
		,		A.주민등록지주소1+' '+A.주민등록지주소2 AS 주소
		
		,		A.소개자
		,		A.소개자연락처	

		,		A.고객번호										
				
		,		A.고객생년월일

		,		A.직함업종
	
		,		A.직장전화
		,		A.직장팩스
		,		A.직장주소1+' '+A.직장주소2 AS 직장주소
		,		A.직장주소우편번호
	
								
		,		A.자동이체은행
		,		A.계좌번호
		,		A.예금주
		,		A.비고
		,		A.주민등록지주소1 AS 주소1
		,		A.주민등록지주소2 AS 주소2
		,		A.직장주소1
		,		A.직장주소2
		,		A.피보험자1
		,		A.피보험자2
		,		A.피보험자3
		,		'' AS 엑셀
	
		FROM	계약_고객마스터 A	
				LEFT OUTER JOIN 사원마스터			B(nolock)	ON A.관리사원코드 = B.사원코드
				INNER JOIN F_ORG_TopDown_현시점(@점포코드) C			ON B.직상점포 = C.점포코드

		WHERE	B.점포코드 IS NOT NULL
		AND		A.관리사원코드	LIKE @관리사원코드 +'%' 
		AND		A.고객명		LIKE @고객명	+'%'

		ORDER BY A.고객번호	



END

