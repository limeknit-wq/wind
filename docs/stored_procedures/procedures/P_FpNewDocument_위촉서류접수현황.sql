-- =============================================
-- Author:		김진영
-- Create date: 2019 / 04 / 19
-- select * from 사원_위촉관련서류
-- select * from 사원_위촉서류
-- exec P_FpNewDocument_위촉서류접수현황 '0000000001', '', '20000101','20190505'
-- =============================================
CREATE PROCEDURE [dbo].[P_FpNewDocument_위촉서류접수현황]
	-- Add the parameters for the stored procedure here
	@점포코드		VARCHAR(10)=''
	,@사원코드		VARCHAR(10)=''
	,@조회시작일	VARCHAR(8)=''
	,@조회종료일	VARCHAR(8)=''
	,@위촉상태		VARCHAR(3)=''
	,@제출여부		VARCHAR(1)=''
AS
BEGIN
	
	SET NOCOUNT ON;
	
	SELECT	0 AS CHK
	,		M.사원코드
	,		M.사원명
	,		M.사업단명
	,		M.본부명
	,		M.지점명
	,		M.센터명
	,		M.팀명
	,		M.입사일자 AS 위촉일자
	,		'' AS 멘토코드
	,		'' AS 멘토명
	,		M.직책
	,		CASE
				WHEN @위촉상태 <> '102' THEN M.재직구분명 --임직원 후보자로 통합검색
				WHEN @위촉상태 = '102' THEN '후보자'
			END AS 위촉상태
	,		case when isnull(B.파일건수,0) > 0 then 'Y' else 'N' end as 위촉서류제출여부
	,       isnull(B.파일건수,0) as 파일건수 
	--,		B.파일명 AS 위촉서류명
	--,		B.파일경로
	,		'' 비고

	FROM 사원마스터V M (nolock)
	inner join F_ORG_TopDown(@점포코드) d on d.점포코드 = M.직상점포코드
	--LEFT OUTER JOIN ( SELECT 사원코드, COUNT(일련번호) 건수 FROM 사원_위촉서류(nolock) GROUP BY 사원코드 )A  ON A.사원코드 = M.사원코드 
	LEFT OUTER JOIN ( SELECT 사원코드, count(사원코드) 파일건수 FROM 사원_파일업로드(nolock) WHERE 구분 = 'ENT' group by 사원코드 ) B ON M.사원코드 = B.사원코드
	
	WHERE M.사원코드 LIKE @사원코드 + '%'
	AND (M.입사일자 BETWEEN @조회시작일 and @조회종료일) -- or M.입사일자 = '') 
	AND (
		CASE	WHEN @위촉상태 <> '102' THEN M.재직구분 
				WHEN @위촉상태 = '102' THEN M.재직상세 
		END
	) LIKE (
		CASE	WHEN @위촉상태 <> '102' THEN @위촉상태 + '%'
				WHEN @위촉상태 = '102' THEN '108' + '%'
		END
	)
	AND (
	(CASE WHEN @제출여부 = 'Y' THEN ISNULL(B.파일건수,0) END) > 0
	OR (CASE WHEN @제출여부 = 'N' THEN ISNULL(B.파일건수,0) END) = 0
	OR (CASE WHEN @제출여부 = '' THEN 'x' END) = 'x'
	)

	ORDER BY M.입사일자 desc,d.순서3


END
