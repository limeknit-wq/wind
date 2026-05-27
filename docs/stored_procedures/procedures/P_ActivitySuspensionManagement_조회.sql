-- =============================================
-- Author:		김정기
-- Create date: 2019.01.14
-- Description:	활동중지대상자관리

-- exec P_ActivitySuspensionManagement_조회 N'0000000001',N'03',N'20010101',N'99991231',N'',N'',N'',N''

-- =============================================
CREATE PROCEDURE [dbo].[P_ActivitySuspensionManagement_조회]
	 @점포코드		VARCHAR(10)	= ''
	, @조회구분		VARCHAR(10)	= ''
	, @시작일자		VARCHAR(10)	= ''
	, @종료일자		VARCHAR(10)	= ''
	, @사원코드		VARCHAR(10) = ''
	, @활동상태구분 VARCHAR(10)	= ''	-- 공통코드 : HU120 , 01:활동중지, 02:활동해제
	, @활동중지사유 VARCHAR(10)	= ''
	, @승인상태구분 VARCHAR(10)	= ''
AS
BEGIN

	SET NOCOUNT ON;
 
		SELECT	'' AS 선택							
				, A.사원코드
				, B.본부명
				, B.지점명
				, B.사원명
				, B.권한명 AS 직책명
				, B.위촉일자
				, A.신청일자
				--, A.영업정지여부 --컬럼안씀 2019.05.31 김정기
				, ISNULL(F.최종여부,'N') AS 영업정지여부

				--, A.활동상태구분
				, A.활동중지사유
				, C.NM_CODE AS 활동중지사유명
				, A.활동중지개월
				, A.활동중지시작일
				, A.활동중지종료일
				, A.강제해제일자
				, (select 사원명 from 사원마스터V where 사원코드 = A.강제해제처리자) AS 강제해제처리자
				, ''AS 강제해제여부
				, A.첨부파일명
				, A.첨부파일경로
				, A.활동중지해제일자
				, A.승인상태
				, D.NM_CODE AS 승인상태명
				, A.승인사원코드
				, A.비고
				, (CASE WHEN  A.활동중지해제일자  > CONVERT(VARCHAR(8),GETDATE(),112) THEN '01' ELSE '02' END) AS 활동상태구분
				, E.NM_CODE AS 활동상태구분명
		FROM   사원_활동중지관리 A
		--	DBO.F_사원_활동중지관리(@기준년월) A 
		INNER JOIN 
				사원마스터v AS B (NOLOCK) 
		ON		A.사원코드 = B.사원코드 
		INNER JOIN 
				F_ORG_TopDown(@점포코드) AS DT
		ON		B.직상점포코드 = DT.점포코드
		LEFT OUTER JOIN
				SY_HRCODE AS C
		ON		A.활동중지사유 = C.CD_CODE
		AND		C.CL_CODE = 'HU121'
		LEFT OUTER JOIN
				SY_HRCODE AS D
		ON		A.승인상태 = D.CD_CODE
		AND		D.CL_CODE = 'HU122'
		LEFT OUTER JOIN
				SY_HRCODE AS E
		ON		(CASE WHEN  A.활동중지해제일자  > CONVERT(VARCHAR(8),GETDATE(),112) THEN '01' ELSE '02' END) = E.CD_CODE
		AND		E.CL_CODE = 'HU120'
		LEFT OUTER JOIN
				사원_제재이력관리 AS F
		ON		A.사원코드 = F.사원코드
		AND		F.최종여부 = 'Y'
		WHERE	(CASE @조회구분 
				 WHEN '01' THEN A.활동중지시작일 
				 WHEN '02' THEN A.활동중지종료일
				 ELSE A.신청일자 END) BETWEEN @시작일자 AND @종료일자 --@조회구분 : 01 = 활동중지시작일, 02 = 활동중지해제일, 03 = 신청일자
		AND		A.사원코드		LIKE @사원코드	+ '%'
		and     (CASE WHEN  A.활동중지해제일자  > CONVERT(VARCHAR(8),GETDATE(),112) THEN '01' ELSE '02' END) LIKE @활동상태구분 + '%'
		--AND		A.활동상태구분	LIKE @활동상태구분 + '%'
		AND		A.활동중지사유	LIKE @활동중지사유 + '%'
		AND		A.승인상태		LIKE @승인상태구분 + '%'
		order by A.신청일자, 순서3
	 
END
