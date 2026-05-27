
-- =============================================
-- Author:		김진영
-- Create date: <2019-01-23>
-- Description:	<Description,,>
-- SELECT * from 사원_제재이력관리 WHERE 원심_일련번호 is null '001439' select * FROM 사원마스터v where 사원명 = '이정옥'
-- exec P_Pop_FPSan_FP제재이력팝업_조회 '0000000001','000006','Y', 'MP' ,'201903' select 위촉일자,* from 사원마스터v where 사원명 = '김진아' or 사원코드 = 'admin'

-- =============================================
CREATE PROCEDURE [dbo].[P_Pop_FPSan_FP제재이력팝업_조회]
	@점포코드			varchar(10)=''
,	@사원코드			varchar(10)=''

,	@사원코드2			varchar(10)=''
,	@직책				varchar(10)=''
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	SELECT	a.원심_일련번호
	,		M.사원코드
	,		M.사원명
	,		M2.본부명
	,		M2.지점명
	,		a.사원코드 AS 제재사원코드
	,		M2.사원명 AS 제재사원명
	,		a.Mentor 
	,		a.MP
	,		a.EP
	,		a.제재양정항목
	,		a.비고 AS 위반세부비고
	,		a.귀속영윤위월 AS 영윤위회차
	,		a.구분
	,		a.제재점수 AS 점수
	,		a.최종여부

	FROM 사원_제재이력관리 a
--	INNER JOIN 사원마스터V M ON M.사원코드 = @사원코드	-- MGR
--	INNER JOIN 사원마스터V M2 ON a.사원코드 = M2.사원코드 --제재사원
--	INNER JOIN 사원_제재이력_관리자집계 b ON b.사원코드 = @사원코드
--	INNER JOIN 사원_제재이력관리 c ON a.사원코드 = c.사원코드 and c.최종여부 = 'Y'
--	INNER JOIN F_ORG_TopDown(@점포코드) D on D.점포코드 = m.직상점포코드
	
	INNER JOIN 사원마스터V M ON M.사원코드 =	(	
													CASE	WHEN @직책 = 'EP' THEN A.EP
															WHEN @직책 = 'MP' THEN A.MP
															WHEN @직책 = 'Mentor' THEN A.Mentor
													END
												)	-- MGR
	INNER JOIN 사원마스터V M2 ON a.사원코드 = M2.사원코드 --제재사원
	INNER JOIN 사원_제재이력_관리자집계 b ON b.사원코드 = M.사원코드
	INNER JOIN 사원_제재이력관리 c ON a.사원코드 = c.사원코드 and c.최종여부 = 'Y'
	INNER JOIN F_ORG_TopDown(@점포코드) D on D.점포코드 = m.직상점포코드

	WHERE	(
			CASE	WHEN @직책 = 'EP' AND @사원코드2 <> 'Y' THEN a.EP
					WHEN @직책 = 'MP' AND @사원코드2 <> 'Y' THEN a.MP
					WHEN @직책 = 'Mentor' AND @사원코드2 <> 'Y' THEN a.Mentor
					WHEN @사원코드2 = 'Y' THEN @사원코드
			END
	) LIKE @사원코드 + '%'
	AND		a.조치일자 IS NOT NULL 
	AND		a.최종여부 = 'Y'
	

	GROUP BY a.원심_일련번호
	,		M.사원코드
	,		M.사원명
	,		M2.본부명
	,		M2.지점명
	,		a.사원코드
	,		M2.사원명 
	,		a.Mentor 
	,		a.MP
	,		a.EP
	,		a.제재양정항목
	,		a.비고
	,		a.귀속영윤위월
	,		a.구분
	,		a.제재점수
	,		a.최종여부
	,		d.순서3

	ORDER BY D.순서3,M.사원코드
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END	