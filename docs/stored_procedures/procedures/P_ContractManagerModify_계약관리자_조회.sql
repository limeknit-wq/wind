-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.17
-- Description:	계약관리자 변경
-- EXEC P_ContractManagerModify_계약관리자_조회 '0000000011','S'

-- 2016.09.28 S.H.J 관리인<>수금인 다른 사람만 조회조건 추가
-- =============================================
CREATE PROCEDURE [dbo].[P_ContractManagerModify_계약관리자_조회]
@점포코드			AS	NVARCHAR(10)
,@관리구분			AS	NVARCHAR(1)	-- 수금인 OR 모집인 OR 관리인 소속 기준
,@보험사코드		AS	NVARCHAR(10)
,@증권번호			AS	NVARCHAR(20)
,@시작일자			AS	NVARCHAR(8)
,@종료일자			AS	NVARCHAR(8)
,@모집사원코드 		AS	NVARCHAR(10)
,@수금사원코드 		AS	NVARCHAR(10)
,@관리사원코드		AS	NVARCHAR(10)
,@계약자명			AS	NVARCHAR(80)
,@주피보험자명		AS	NVARCHAR(80)
,@납입주기			AS	NVARCHAR(10)
,@구증권번호		AS	NVARCHAR(20)

,@조직소속기준		AS	NVARCHAR(6)

AS
BEGIN
	 
	SET NOCOUNT ON;

	IF @보험사코드 = 'ISR100' OR @보험사코드 = 'ISR200' BEGIN SET @보험사코드 = LEFT(@보험사코드,4) END
	
	SELECT	OC.증권번호
	,		OC.보험사코드

	,		OC.모집_지점명
	,		OC.모집사용인코드
	,		OC.모집사원코드
	,		OC.모집_사원명

	,		OC.수금_지점명
	,		OC.수금사용인코드
	,		OC.수금사원코드
	,		OC.수금_사원명

	,		OC.관리_지점명
	,		OC.관리인사용인코드
	,		OC.관리사원코드
	,		OC.관리_사원명

	,		OC.원보험료
	,		OC.실보험료
	,		OC.총환산P

	,		OC.계약일자
	,		OC.계약자명
	,		OC.상품명

	,		OC.등록사원코드
	,		OC.최종등록사원명
	,		CONVERT(NVARCHAR(22), OC.등록일자, 120)	AS 등록일자 --최초등록일시

	,		OC.수정사원코드
	,		CASE WHEN OC.수정사원코드 IN ('ADMIN','BATCH') THEN '시스템' ELSE OC.최종수정사원명 END AS 최종수정사원명
	,		CONVERT(NVARCHAR(22), OC.수정일자, 120)	AS 수정일자		--최종수정일자


	,		(CASE WHEN  OC.수금사원코드 = '203739' OR OC.관리_지점 = '0000000920' OR OC.관리_지점 = '0000000921' OR OC.관리_지점 = '0000000922'  THEN 'F' ELSE 'T' END) AS 변경가능여부
	--,		(CASE WHEN  OC.수금사원코드 = '203739'  THEN 'F' ELSE 'T' END) AS 변경가능여부
	--,		'T' AS 변경가능여부
	,		0																							 AS 체크
			 
	FROM	계약마스터V OC
			INNER JOIN F_ORG_TopDown_과거시점조직연동(@점포코드,@조직소속기준)	D				ON	D.점포코드			= CASE
																								  WHEN @관리구분 = 'S' THEN OC.수금_점포코드
																								  WHEN @관리구분 = 'M' THEN OC.모집_점포코드
																								  WHEN @관리구분 = 'O' THEN OC.관리_점포코드
																								  ELSE OC.수금_점포코드
																								  END
	WHERE	OC.보험사코드				LIKE @보험사코드 +'%'
	AND		OC.증권번호					LIKE @증권번호 +'%'
	AND		OC.계약일자					BETWEEN @시작일자 AND @종료일자
	AND		ISNULL(OC.모집사원코드,'')	LIKE @모집사원코드 +'%'
	AND		ISNULL(OC.관리사원코드,'')	<> ISNULL(OC.수금사원코드,'')
	AND		ISNULL(OC.관리사원코드,'')	LIKE @관리사원코드 +'%'
	AND		ISNULL(OC.수금사원코드,'')	LIKE @수금사원코드 +'%'
	AND		ISNULL(OC.계약자명,'')		LIKE @계약자명 +'%'
	AND		ISNULL(OC.주피보험자명,'')	LIKE @주피보험자명 +'%'
	AND		ISNULL(OC.납입주기,'')		LIKE @납입주기 +'%'
	AND		ISNULL(OC.구증권번호,'')	LIKE @구증권번호 +'%'
 
		
END

