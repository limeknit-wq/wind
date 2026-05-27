-- =============================================
-- Author:		김정기
-- Create date: 2019.01.28
-- Description:	직책변경 신청 및 승인

-- select * from 사원_직책변경관리 where 신청일자 BETWEEN '20190101' AND '20190131'

-- SELECT * FROM 사원마스터V WHERE 사원코드 in ('000028','000126')

-- exec P_PersonnelChange_조회 '0000000001','20010101','99991231','','','',''

-- exec P_PersonnelChange_조회 '0000000001','','','','','','20190601'

-- =============================================
CREATE PROCEDURE [dbo].[P_PersonnelChange_조회] 
	 @점포코드		VARCHAR(10)	= ''
	, @신청시작일자 VARCHAR(10)	= ''
	, @신청종료일자 VARCHAR(10)	= ''
	, @변경구분		VARCHAR(2)  = ''
	, @승인상태		VARCHAR(2)  = ''
	, @사원코드		VARCHAR(10) = ''
	, @적용일자     varchar(8) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	set @적용일자 = isnull(@적용일자,'')

	IF @적용일자 = ''
	BEGIN
		SELECT	A.신청일자
				, A.사원코드
				, B.사원명
				, A.신청자사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = A.신청자사번) AS 신청자사번명
				, A.변경전_본부
				, (SELECT DISTINCT 본부명 FROM 사원마스터V WHERE 본부 = A.변경전_본부) AS 변경전_본부명
				, A.변경전_지점
				, (SELECT DISTINCT 지점명 FROM 사원마스터V WHERE 지점 = A.변경전_지점) AS 변경전_지점명
				, A.변경전_팀
				, (SELECT DISTINCT 팀명	FROM 사원마스터V WHERE 팀 = A.변경전_팀) AS 변경전_팀명
				, B.위촉일자
				, A.변경전_직책
				, A.변경전_MP사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = A.변경전_MP사번) AS 변경전_MP사번명
				, A.변경전_MT사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = A.변경전_MT사번) AS 변경전_MT사번명
				, A.요청서류명
				, A.요청서류경로
				, A.적용일자
				, A.변경구분
				, A.변경후_직책
				, B.권한명 AS 변경후_직책명
				, A.변경후_본부
				, (SELECT DISTINCT 본부명 FROM 점포마스터V WHERE 본부 = A.변경후_본부) AS 변경후_본부명
				, A.변경후_지점
				, (SELECT DISTINCT 지점명 FROM 점포마스터V WHERE 지점 = A.변경후_지점) AS 변경후_지점명
				, A.변경후_팀
				, (SELECT DISTINCT 팀명	FROM 점포마스터V WHERE 팀 = A.변경후_팀) AS 변경후_팀명
				, A.변경후_MT사번 as  변경후_MT사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 =   A.변경후_MT사번) AS 변경후_MT사번명
				, A.위임월 AS 위임월
				, A.승인상태
				, A.승인일자
				, A.승인자사번
				, A.비고
				, C.변경일자 AS 점포및직책변경일자
		FROM	사원_직책변경관리 AS A
		INNER JOIN 
				사원마스터v AS B
		ON		A.사원코드 = B.사원코드 
		INNER JOIN 
				F_ORG_TopDown(@점포코드) AS DT
		ON		B.직상점포코드 = DT.점포코드
		LEFT OUTER JOIN
				사원점포변경이력 AS C
		ON		A.사원코드 = C.사원코드
		AND		C.종료년월 = '999912'
		WHERE	A.신청일자 BETWEEN @신청시작일자 AND @신청종료일자
		AND		A.사원코드	LIKE @사원코드 + '%'
		AND		A.변경구분	LIKE @변경구분 + '%'
		AND		A.승인상태	LIKE @승인상태 + '%'
		ORDER BY 신청일자 DESC, DT.순서3

	END ELSE
	BEGIN
		SELECT	A.신청일자
				, A.사원코드
				, B.사원명
				, A.신청자사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = A.신청자사번) AS 신청자사번명
				, A.변경전_본부
				, (SELECT DISTINCT 본부명 FROM 사원마스터V WHERE 본부 = A.변경전_본부) AS 변경전_본부명
				, A.변경전_지점
				, (SELECT DISTINCT 지점명 FROM 사원마스터V WHERE 지점 = A.변경전_지점) AS 변경전_지점명
				, A.변경전_팀
				, (SELECT DISTINCT 팀명	FROM 사원마스터V WHERE 팀 = A.변경전_팀) AS 변경전_팀명
				, B.위촉일자
				, A.변경전_직책
				, A.변경전_MP사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = A.변경전_MP사번) AS 변경전_MP사번명
				, A.변경전_MT사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = A.변경전_MT사번) AS 변경전_MT사번명
				, A.요청서류명
				, A.요청서류경로
				, A.적용일자
				, A.변경구분
				, A.변경후_직책
				, B.권한명 AS 변경후_직책명
				, A.변경후_본부
				, (SELECT DISTINCT 본부명 FROM 점포마스터V WHERE 본부 = A.변경후_본부) AS 변경후_본부명
				, A.변경후_지점
				, (SELECT DISTINCT 지점명 FROM 점포마스터V WHERE 지점 = A.변경후_지점) AS 변경후_지점명
				, A.변경후_팀
				, (SELECT DISTINCT 팀명	FROM 점포마스터V WHERE 팀 = A.변경후_팀) AS 변경후_팀명
				, B.Mentor사번 변경후_MT사번
				, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = B.Mentor사번) AS 변경후_MT사번명
				, A.위임월 AS 위임월
				, A.승인상태
				, A.승인일자
				, A.승인자사번
				, A.비고
				, C.변경일자 AS 점포및직책변경일자
		FROM	사원_직책변경관리 AS A
		INNER JOIN 
				사원마스터v AS B
		ON		A.사원코드 = B.사원코드 
		INNER JOIN 
				F_ORG_TopDown(@점포코드) AS DT
		ON		B.직상점포코드 = DT.점포코드
		LEFT OUTER JOIN
				사원점포변경이력 AS C
		ON		A.사원코드 = C.사원코드
		AND		C.종료년월 = '999912'
		WHERE	A.적용일자 = @적용일자
		AND		A.사원코드	LIKE @사원코드 + '%'
		AND		A.변경구분	LIKE @변경구분 + '%'
		AND		A.승인상태	LIKE @승인상태 + '%'
		ORDER BY 신청일자 DESC, DT.순서3
	
	END
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
