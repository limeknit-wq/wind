-- =============================================
-- Author:		김진영
-- Create date: 2019-11-20
-- Description:	<Description,,>
-- EXEC P_QualifiedFpReg_유자격자신청관리_조회 '0000000000','','01','20200601','20200610','','','',''
-- SELECT * FROM 사원_유자격신청관리
-- =============================================
CREATE PROCEDURE [dbo].[P_QualifiedFpReg_유자격자신청관리_조회]
	@점포코드		VARCHAR(10)
,	@사원코드		VARCHAR(10)
,	@일자구분		VARCHAR(2) -- 01. 우편발송 / 02. 협회반영일
,	@신청시작일		VARCHAR(8) -- 01. 우편발송 / 02. 협회반영일
,	@신청종료일		VARCHAR(8)
,	@신청구분		VARCHAR(2)
,	@신청항목		VARCHAR(2)
,	@협회			VARCHAR(2)
,	@우편발송여부	VARCHAR(10)
AS
BEGIN
	SET NOCOUNT ON;
	

	IF @일자구분 = '02'
	SET @우편발송여부 = 'true';
	
	
	SELECT	DISTINCT
			0 AS CHK
	,		A.일련번호            
	,		A.신청일자            
	,		A.사원코드            
	,		A.신청구분            
	,		A.신청항목            
	,		A.협회구분
	,		A.협회반영일          
	,		A.조회가능일          
	,		A.신청보험사          
	,		A.우편발송일          
	,		A.비고 
	
	,		B.사원명
	,		B.사업단명
	,		B.본부명
	,		B.지점명
	,		B.주민번호
	,		B.협회고유번호
	
	,		A.변경전_협회지점코드
	,		C.협회신고명 AS 변경전_협회지점명
	
	,		A.변경후_협회지점코드 
	,		E.협회신고명 AS 변경후_협회지점명
	
	FROM 사원_유자격신청관리 A
	INNER JOIN 사원마스터V B ON A.사원코드 = B.사원코드
	LEFT OUTER JOIN 점포마스터V C ON B.점포코드 = C.점포코드
--	LEFT OUTER JOIN 점포마스터V D ON B.소속지점협회코드 = D.협회지점번호 and D.협회등록유무 <> 'F' 
	LEFT OUTER JOIN 점포마스터V E ON A.변경후_협회지점코드 = E.협회지점번호 and E.협회등록유무 <> 'F'  AND A.변경후_협회지점코드 <> ''
	INNER JOIN
		    F_ORG_TopDown(@점포코드) AS T
	ON      B.직상점포코드 = T.점포코드

	WHERE	(
				CASE WHEN @우편발송여부 = 'true' THEN 'A'
				ELSE ISNULL(A.우편발송일,'')
				END
			) = (
				CASE WHEN @우편발송여부 = 'true' THEN 'A'
				ELSE ''
				END
			)
	AND( (@일자구분 = '01' AND	(
									CASE	WHEN	ISNULL(A.우편발송일,'')='' THEN 2
									ELSE	ISNULL(A.우편발송일,'')
									END
								) BETWEEN (
									CASE	WHEN	ISNULL(A.우편발송일,'')='' THEN 1
									ELSE	@신청시작일
									END
								) AND (
									CASE	WHEN	ISNULL(A.우편발송일,'')='' THEN 3
									ELSE	@신청종료일
									END
								)
	) OR (@일자구분 = '02' AND	(
									CASE	WHEN	ISNULL(A.협회반영일,'')='' THEN 2
									ELSE	ISNULL(A.협회반영일,'')
									END
								) BETWEEN (
									CASE	WHEN	ISNULL(A.협회반영일,'')='' THEN 1
									ELSE	@신청시작일
									END
								) AND (
									CASE	WHEN	ISNULL(A.협회반영일,'')='' THEN 3
									ELSE	@신청종료일
									END
								) 
	))
	
	AND		A.사원코드 LIKE @사원코드 + '%'
	AND		A.신청구분 LIKE @신청구분+'%'
	
	ORDER BY A.우편발송일
END
