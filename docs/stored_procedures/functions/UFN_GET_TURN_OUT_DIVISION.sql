-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION

 
CREATE FUNCTION [dbo].[UFN_GET_TURN_OUT_DIVISION]
/*========================================================*/
-- 작성일	:	2015.09.16
-- 작성자	:	OH.J.S
-- 설명		:	배출 또는 도입한 지사 리스트
-- 변경이력	:	
-- SELECT J.* FROM  DBO.[UFN_GET_TURN_OUT_DIVISION]('A600000','A601000')	J
/*========================================================*/
(	
 @CD_REGION		AS	NVARCHAR(10)
,@CD_DIVISION	AS	NVARCHAR(10)
)

RETURNS TABLE
AS
 
	RETURN

	--피도입지사
	--SELECT	AC.CD_COMPANY	--피도입
	--,		OU.CD_COMPANY	--도입
	--,		R1.CD_DEPT, R1.NM_DEPT, D1.CD_DEPT, D1.NM_DEPT, B1.CD_DEPT, B1.NM_DEPT 	--도입
	--,		R2.CD_DEPT, R2.NM_DEPT, D2.CD_DEPT, D2.NM_DEPT, B2.CD_DEPT, B2.NM_DEPT 	--피도입

	SELECT	D2.점포코드
	,		D2.점포명		--피도입
	FROM	점포마스터					AC													--지점
			LEFT OUTER JOIN 점포마스터	OU	ON	AC.도입점포코드 = OU.점포코드	--배출지사


			--LEFT OUTER JOIN OG_DEPT			B1	ON	OU.CD_DEPT = B1.CD_DEPT
			LEFT OUTER JOIN 점포마스터			D1	ON	AC.직상점포코드 = D1.점포코드		--지사		select * from 점포마스터 where 점포코드 = '0000000236' 태형지사 태형지점 리치앤머니지사 리치앤머니지점
			LEFT OUTER JOIN 점포마스터			R1	ON	D1.직상점포코드 = R1.점포코드		--본부

			--LEFT OUTER JOIN 점포마스터			B2	ON	AC.CD_DEPT = B2.점포코드
			LEFT OUTER JOIN 점포마스터			D2	ON	AC.직상점포코드 = D2.점포코드		--지사
			LEFT OUTER JOIN 점포마스터			R2	ON	D2.직상점포코드 = R2.점포코드		--본부
	
	WHERE	OU.점포코드 IS NOT NULL
	AND		AC.점포코드 <> OU.점포코드
	AND		AC.점포영업유무 = 'T'
	AND		R1.점포코드 = @CD_REGION
	AND		D1.점포코드 = @CD_DIVISION

	GROUP BY D2.점포코드, D2.점포명

