-- =============================================
-- Author:		김정기
-- Create date: 2019-10-23
-- Description:	제휴사해촉신청서

-- exec P_AffiliateCompanyFire_제휴사해촉_조회 'S1','0000000000','200101','201910','',''
-- exec P_AffiliateCompanyFire_제휴사해촉_조회 N'S2',N'0000000001',N'201910',N'201910',N'',N'ISR101'
-- =============================================
CREATE PROCEDURE [dbo].[P_AffiliateCompanyFire_제휴사해촉_조회]
	@구분				VARCHAR(10)	 = ''
	, @점포코드			VARCHAR(10)	 = ''
	, @시작일자			VARCHAR(6)	 = ''
	, @종료일자			VARCHAR(6)	 = ''
	, @해촉접수명		VARCHAR(100) = ''
	, @보험사코드		VARCHAR(10)  = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	IF @구분 = 'S1'
	BEGIN
		SELECT	A.해촉보험사처리_일련번호
				, A.해촉년월
				, A.보험사코드
				, A.해촉차수
				, A.해촉접수명
				, A.신청시작일자
				, A.신청종료일자
				, A.비고
				, A.제휴사_해촉건수
		FROM	사원_해촉자관리_보험사처리 AS A
		LEFT OUTER JOIN
				SY_HRCODE	AS D
		ON		A.보험사코드 = D.CD_CODE 
		AND		CL_CODE = 'IS01'
		WHERE	A.해촉년월 BETWEEN @시작일자 AND @종료일자
		AND		A.보험사코드 LIKE @보험사코드 + '%'
		AND		A.해촉접수명 LIKE @해촉접수명 + '%'
	END


	IF @구분 = 'S2'
	BEGIN
		SELECT	'' AS 선택
				, A.해촉보험사처리_일련번호
				, A.해촉년월
				, A.보험사코드
				, A.해촉차수
				, B.채널명
				, B.본부명
				, B.지사명
				, B.지점명
				, B.팀명
				, C.사원코드 AS 해촉사원코드
				, B.사원명 AS 해촉사원명
				, E.NM_CODE AS 보험사명
				, F.보험사처리여부
				, F.처리일자
				, F.등록구분
				, CASE WHEN ISNULL(F.제휴사최종해촉일,'') = '' THEN C.최종해촉일 ELSE F.제휴사최종해촉일 END  AS 제휴사최종해촉일
		FROM	사원_해촉자관리_보험사처리 AS A
		LEFT OUTER JOIN
				사원_해촉자관리_보험사처리_상세 AS F
		ON		A.해촉보험사처리_일련번호 = F.해촉보험사처리_일련번호
		AND		A.해촉년월 = F.해촉년월
		AND		A.보험사코드 = F.보험사코드
		AND		A.해촉차수 = F.해촉차수
		LEFT OUTER JOIN
				사원_해촉자관리 AS C
		ON		C.처리상태 = '02' --HU229 : 02 : 본사승인
		AND		C.최종해촉일 BETWEEN A.신청시작일자 AND A.신청종료일자
		LEFT OUTER JOIN
				사원_해촉자관리_상세 AS D
		ON		A.보험사코드 = D.보험사코드
		INNER JOIN
				사원마스터V AS B	
		ON		C.사원코드 = B.사원코드 
		INNER JOIN
				F_ORG_TOPDOWN(@점포코드) AS DT
		ON		B.직상점포코드 = DT.점포코드
		LEFT OUTER JOIN
				SY_HRCODE	AS E
		ON		A.보험사코드 = E.CD_CODE 
		AND		E.CL_CODE = 'IS01'
		WHERE	A.보험사코드 = @보험사코드
	END

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
