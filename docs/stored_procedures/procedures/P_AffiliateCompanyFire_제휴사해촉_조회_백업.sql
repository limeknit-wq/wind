-- =============================================
-- Author:		김정기
-- Create date: 2019-10-23
-- Description:	제휴사해촉신청서
-- =============================================
Create PROCEDURE [dbo].[P_AffiliateCompanyFire_제휴사해촉_조회_백업]
	 @점포코드			VARCHAR(10)	= ''
	, @시작일자			VARCHAR(10)	= ''
	, @종료일자			VARCHAR(10)	= ''
	, @등록구분			VARCHAR(2)	= ''
	, @보험사처리여부	VARCHAR(2)  = ''
	, @보험사코드		varchar(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	SELECT	'' AS 선택
			, A.해촉보험사처리_일련번호
			, A.해촉일련번호
			, B.채널명
			, B.본부명
			, B.지사명
			, B.지점명
			, B.팀명
			, A.해촉사원코드
			, B.사원명 AS 해촉사원명
			, A.보험사코드
			, D.NM_CODE AS 보험사명
			, A.보험사처리여부
			, A.처리일자
			, A.등록구분
			, CASE WHEN ISNULL(A.보험사_최종해촉일,'') = '' THEN C.최종해촉일 ELSE A.보험사_최종해촉일 END  AS 보험사최종해촉일
	FROM	사원_해촉자관리_보험사처리이력 AS A
	INNER JOIN
			사원마스터V AS B	
	ON		A.해촉사원코드 = B.사원코드 
	INNER JOIN
			F_ORG_TOPDOWN(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	LEFT OUTER JOIN
			사원_해촉자관리 AS C
	ON		A.해촉일련번호 = C.해촉일련번호
	AND		C.처리상태 = '02' --HU229 : 02 : 본사승인
	LEFT OUTER JOIN
			SY_HRCODE	AS D
	ON		A.보험사코드 = D.CD_CODE 
	AND		CL_CODE = 'IS01'
	WHERE	A.보험사_최종해촉일 BETWEEN @시작일자 AND @종료일자
	AND		A.보험사코드 LIKE @보험사코드 + '%'
	AND		A.등록구분 LIKE @등록구분 + '%'
	AND		A.보험사처리여부 LIKE @보험사처리여부 + '%'


    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
