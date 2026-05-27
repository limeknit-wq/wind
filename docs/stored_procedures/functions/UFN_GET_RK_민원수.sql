-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION


CREATE FUNCTION [dbo].[UFN_GET_RK_민원수]
/*========================================================*/
-- 작성일	:	2016.06.29
-- 작성자	:	
-- 설명		:	조회기준 점포장 소속으로
--				점포기준 민원수 참조할 경우 점포장소속(대분류)
--				FP기준인 경우는 이전, 현 소속 관계없이 카운트(인사마스터 조회화면)(대분류)
-- 변경이력	:	
-- SELECT U.* FROM  DBO.[UFN_GET_RK_민원수]('20000101','20151231')	U
/*========================================================*/
(
 @APP_DATE_S			AS	NVARCHAR(8)
,@APP_DATE_E			AS	NVARCHAR(8)
)

RETURNS TABLE
AS
 
	RETURN

	--민원
	SELECT	CD_BRANCH	= RK.CD_BRANCH
	,		NO_EMP		= RK.NO_EMP
	,		BON_CNT		= COUNT(CASE WHEN RK.CD_INOUT = 'C01' THEN CD_INOUT ELSE NULL END)		--본사
	,		KUM_CNT		= COUNT(CASE WHEN RK.CD_INOUT = 'C02' THEN CD_INOUT ELSE NULL END)		--금감원

	FROM	(
			SELECT	RK.점포장소속				AS CD_BRANCH
			,		RK.점포장사원번호			AS NO_EMP
			--,		RK.APP_DNO					AS APP_DNO
			,		MAX(RK.대내외구분)			AS CD_INOUT
			
			FROM	리스크_FP민원	RK		-- select * from 리스크_FP민원	RK_COMPLAIN_MGT_VER2

			WHERE	RK.접수일 BETWEEN @APP_DATE_S AND @APP_DATE_E
			
			GROUP BY RK.점포장소속, RK.점포장사원번호	--, RK.APP_DNO
			)	RK
	GROUP BY RK.CD_BRANCH, RK.NO_EMP


