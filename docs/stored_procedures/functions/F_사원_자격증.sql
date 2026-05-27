-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION

 
CREATE FUNCTION [dbo].[F_사원_자격증]
/*========================================================*/
-- 작성일	:	2016.06.24
-- 작성자	:	
-- 설명		:	
-- 변경이력	:	
-- SELECT * FROM  DBO.[F_사원_자격증]()
/*========================================================*/

(
 --@CUR_MON_E             AS  NVARCHAR(8) = 'A'
)

RETURNS TABLE
AS
 
	RETURN
	SELECT
		A.CD_DEPT
		,A.NO_EMP
		,A.BR_TEAMCODE
		,A.L004
		,A.L004_DATE
		,A.L005
		,A.L005_DATE
		,A.L006
		,A.L006_DATE
		,A.L007
		,A.L007_DATE
		,A.L008
		,A.L008_DATE
		,A.L999
		,A.L999_DATE
	FROM(
		SELECT
			HU.점포코드			AS CD_DEPT
			,JC.사원코드		AS NO_EMP
			,HU.팀				AS BR_TEAMCODE
			,	MAX(JC.L004)				AS L004		--변액자격증
			,	MAX(JC.L004_DATE)			AS L004_DATE
			,	MAX(JC.L005)				AS L005		--펀드자격증
			,	MAX(JC.L005_DATE)			AS L005_DATE
			,	MAX(JC.L006)				AS L006		--AFPK자격증
			,	MAX(JC.L006_DATE)			AS L006_DATE
			,	MAX(JC.L007)				AS L007		--IFP자격증
			,	MAX(JC.L007_DATE)			AS L007_DATE
			,	MAX(JC.L008)				AS L008		--CFP자격증
			,	MAX(JC.L008_DATE)			AS L008_DATE
			,	MAX(JC.L999)				AS L999		--기타
			,	MAX(JC.L999_DATE)			AS L999_DATE

		FROM (
			SELECT	A.사원코드
				,	MAX(CASE WHEN A.자격구분 = 'L004' THEN 1 ELSE 0 END)				AS L004		--변액자격증
				,	MAX(CASE WHEN A.자격구분 = 'L004' THEN A.취득일자 ELSE '' END)		AS L004_DATE
				,	MAX(CASE WHEN A.자격구분 = 'L005' THEN 1 ELSE 0 END)				AS L005		--펀드자격증
				,	MAX(CASE WHEN A.자격구분 = 'L005' THEN A.취득일자 ELSE '' END)		AS L005_DATE
				,	MAX(CASE WHEN A.자격구분 = 'L006' THEN 1 ELSE 0 END)				AS L006		--AFPK자격증
				,	MAX(CASE WHEN A.자격구분 = 'L006' THEN A.취득일자 ELSE '' END)		AS L006_DATE
				,	MAX(CASE WHEN A.자격구분 = 'L007' THEN 1 ELSE 0 END)				AS L007		--IFP자격증
				,	MAX(CASE WHEN A.자격구분 = 'L007' THEN A.취득일자 ELSE '' END)		AS L007_DATE
				,	MAX(CASE WHEN A.자격구분 = 'L008' THEN 1 ELSE 0 END)				AS L008		--CFP자격증
				,	MAX(CASE WHEN A.자격구분 = 'L008' THEN A.취득일자 ELSE '' END)		AS L008_DATE
				,	MAX(CASE WHEN A.자격구분 = '9999' THEN 1 ELSE 0 END)				AS L999		--기타
				,	MAX(CASE WHEN A.자격구분 = '9999' THEN A.취득일자 ELSE '' END)		AS L999_DATE
			
			FROM	사원_자격면허취득이력					A
					LEFT OUTER JOIN 사원마스터				B	ON	A.사원코드 = B.사원코드
			WHERE	1=1
			AND		ISNULL(B.점포코드, '') <> ''					--무소속제외
			GROUP BY A.사원코드
			)		JC
			LEFT OUTER JOIN 사원마스터		HU	ON	JC.사원코드 = HU.사원코드
			LEFT OUTER JOIN 점포마스터		BR	ON	HU.점포코드 = BR.점포코드
	
			WHERE	
					HU.사원코드 IS NOT NULL
			AND		BR.점포코드 IS NOT NULL
			GROUP BY	JC.사원코드
						, HU.점포코드
						, HU.팀	
			)   A

