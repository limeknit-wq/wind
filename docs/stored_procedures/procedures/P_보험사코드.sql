-- =============================================
-- Author:		S.H.J
-- Create date: 2016.12.01
-- Description: 보험사코드 	
-- =============================================
CREATE PROCEDURE [dbo].[P_보험사코드]
@MOD	AS NVARCHAR(10)

AS
BEGIN
	 
	SET NOCOUNT ON;

	IF @MOD = 'A' -- 생보, 손보
	BEGIN
		SELECT  CD_CODE, NM_CODE, NO_SORT, YN_USE
		FROM	SY_HRCODE
		WHERE	CL_CODE = 'IS01'
		AND		CD_CODE NOT IN ('*','ISR000','ISR100','ISR200')
		AND		NO_SORT < 777
	END

	else IF @MOD = 'B' -- 생보, 손보 구분
	BEGIN
		SELECT  '' AS ISRCORPCD, '- 전체 -' AS ISRCORPNM, 0 AS NO_SORT,'T' YN_USE
		UNION ALL
		SELECT  CD_CODE, NM_CODE, NO_SORT, YN_USE
		FROM	SY_HRCODE
		WHERE	CL_CODE = 'IS01'
		AND		CD_CODE NOT IN ('*','ISR000')
		AND		NO_SORT < 777
	END


	ELSE IF @MOD = '1'  -- 생손보 ,자동차 추가 , STR_RELATION4 = 'T'
		BEGIN
			SELECT  '' AS ISRCORPCD, '- 전체 -' AS ISRCORPNM, 0 AS NO_SORT
			
			UNION ALL
			SELECT	CD_CODE AS ISRCORPCD
				,		NM_CODE AS ISRCORPNM
				,		NO_SORT
				FROM	SY_HRCODE
				WHERE	CL_CODE = 'IS01'
				AND		CD_CODE = 'ISR000'
			
			UNION ALL
				
				SELECT	CD_CODE AS ISRCORPCD
				,		NM_CODE AS ISRCORPNM
				,		NO_SORT
				FROM	SY_HRCODE
				WHERE	CL_CODE = 'IS01'
				AND		CD_CODE <> '*'
				AND		STR_RELATION4 = 'T'
			UNION ALL
				SELECT  'CAR' AS ISRCORPCD, '자동차' AS ISRCORPNM, 999999 AS NO_SORT
			
				ORDER BY NO_SORT
		END

	ELSE IF @MOD = '2'
		BEGIN

			SELECT  '' AS ISRCORPCD, '- 전체 -' AS ISRCORPNM, 0 AS NO_SORT
			
			UNION ALL
			SELECT	CD_CODE AS ISRCORPCD
				,		NM_CODE AS ISRCORPNM
				,		NO_SORT
			
			FROM	SY_HRCODE
			
			WHERE	CL_CODE = 'IS01'
			AND		CD_CODE NOT IN ('*','ISR000')
			AND		STR_RELATION3 = 'T'
			
			ORDER BY NO_SORT
		END

	 ELSE IF @MOD = '3'  -- 생손보 ,자동차 추가
		BEGIN
			SELECT  '' AS ISRCORPCD, '- 전체 -' AS ISRCORPNM, 0 AS NO_SORT
		
			UNION ALL
				
				SELECT	CD_CODE AS ISRCORPCD
				,		NM_CODE AS ISRCORPNM
				,		NO_SORT
				FROM	SY_HRCODE
				WHERE	CL_CODE = 'IS01'
				AND		CD_CODE <> '*'
				AND		YN_USE = 'T'
			UNION ALL
				SELECT  'CAR' AS ISRCORPCD, '자동차' AS ISRCORPNM, 999999 AS NO_SORT
			
				ORDER BY NO_SORT
		END

	 ELSE IF @MOD = '4'  -- 생손보 ,자동차 추가
		BEGIN
			SELECT  '' AS ISRCORPCD, '- 선택 -' AS ISRCORPNM, 0 AS NO_SORT
		
			UNION ALL
				
				SELECT	CD_CODE AS ISRCORPCD
				,		NM_CODE AS ISRCORPNM
				,		NO_SORT
				FROM	SY_HRCODE
				WHERE	CL_CODE = 'IS01'
				AND		CD_CODE <> '*'
				AND		YN_USE = 'T'
			UNION ALL
				SELECT  'CAR' AS ISRCORPCD, '자동차' AS ISRCORPNM, 999999 AS NO_SORT
			
				ORDER BY NO_SORT
		END

END

