-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.03
-- Description:	공통코드 조회

--	EXEC P_CommonCode_공통코드_조회 'DT','','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_CommonCode_공통코드_조회]
@MOD		AS NVARCHAR(10)
,@CAT		AS NVARCHAR(10)
,@CL_CODE	AS NVARCHAR(10)
,@NM_CODE	AS NVARCHAR(40)
AS
BEGIN
	
	SET NOCOUNT ON;
	
	IF @MOD = 'M'
		BEGIN	
			SELECT	CL_CODE					
					, CD_CODE
					, NM_CODE
					, NM_REMARK 
					, (case when YN_USE = 'T' then 1 else 0 end) AS YN_USE
					, STR_RELATION1 
					, STR_RELATION2 
					, STR_RELATION3 
					, STR_RELATION4 
					, STR_RELATION5 
					, STR_RELATION6 
					, STR_RELATION7 
					, STR_RELATION8 
					, STR_RELATION9 
					, STR_RELATION10 
					, NUM_RELATION1 
					, NUM_RELATION2 
					, NUM_RELATION3 
					, NUM_RELATION4 
					, YN_SYSTEM
					, NO_SORT 
			
			FROM	SY_HRCODE
			
			WHERE	CD_CODE = '*'
			AND		CL_CODE like @CAT + '%'
			AND		CL_CODE like @CL_CODE + '%'
			AND		NM_CODE like '%'+ @NM_CODE + '%'

			order by len(CL_CODE), CL_CODE ASC
		END

	ELSE IF @MOD = 'DT'
		BEGIN
			SELECT	CL_CODE					
					, CD_CODE
					, NM_CODE
					, NM_REMARK 
					, (case when YN_USE = 'T' then 1 else 0 end) AS YN_USE
					, STR_RELATION1 
					, STR_RELATION2 
					, STR_RELATION3 
					, STR_RELATION4 
					, STR_RELATION5 
					, STR_RELATION6 
					, STR_RELATION7 
					, STR_RELATION8 
					, STR_RELATION9 
					, STR_RELATION10 
					, NUM_RELATION1 
					, NUM_RELATION2 
					, NUM_RELATION3 
					, NUM_RELATION4 
					, YN_SYSTEM
					, NO_SORT 
			
			FROM	SY_HRCODE

			WHERE	CD_CODE <> '*'
			AND		CL_CODE = @CL_CODE
			--AND		NM_CODE like '%'+ @NM_CODE + '%'

			ORDER BY NO_SORT

		END
	ELSE IF @MOD = 'SDT'
		BEGIN
			SELECT	CL_CODE					
					, CD_CODE
					, NM_CODE
					, NM_REMARK 
					, (case when YN_USE = 'T' then 1 else 0 end) AS YN_USE
					, STR_RELATION1 
					, STR_RELATION2 
					, STR_RELATION3 
					, STR_RELATION4 
					, STR_RELATION5 
					, STR_RELATION6 
					, STR_RELATION7 
					, STR_RELATION8 
					, STR_RELATION9 
					, STR_RELATION10 
					, NUM_RELATION1 
					, NUM_RELATION2 
					, NUM_RELATION3 
					, NUM_RELATION4 
					, YN_SYSTEM
					, NO_SORT 
			
			FROM	SY_HRCODE

			WHERE	CD_CODE <> '*'
			AND		CL_CODE LIKE @CL_CODE+'%'
			AND		NM_CODE like '%'+ @NM_CODE + '%'

			ORDER BY NO_SORT

		END


    --계약구분 조회 ------------------------------//시작
	ELSE IF @MOD IN ('CONT_ALL', 'CONT')
		BEGIN
		    IF @MOD = 'CONT_ALL'
			   BEGIN
			        --전체 공백추가
			        SELECT 
					         '' AS CL_CODE					
					       , '' AS CD_CODE
					       , '' AS NM_CODE
					       , '' AS NM_REMARK 
					       , 1  AS YN_USE
					       , '' AS STR_RELATION1 
					       , '' AS STR_RELATION2 
					       , '' AS STR_RELATION3 
					       , '' AS STR_RELATION4 
					       , '' AS STR_RELATION5 
					       , '' AS STR_RELATION6 
						   , '' AS STR_RELATION7 
						   , '' AS STR_RELATION8 
						   , '' AS STR_RELATION9 
						   , '' AS STR_RELATION10 
					       , 0  AS NUM_RELATION1 
					       , 0  AS NUM_RELATION2 
					       , 0  AS NUM_RELATION3 
					       , 0  AS NUM_RELATION4 
					       , '' AS YN_SYSTEM
					       , 0  AS NO_SORT 

					UNION ALL
			        SELECT  CL_CODE					
			        	  , CD_CODE
			        	  , NM_CODE
			        	  , NM_REMARK 
			        	  , (case when YN_USE = 'T' then 1 else 0 end) AS YN_USE
			        	  , STR_RELATION1 
			        	  , STR_RELATION2 
			        	  , STR_RELATION3 
			        	  , STR_RELATION4 
			        	  , STR_RELATION5 
			        	  , STR_RELATION6 
						  , STR_RELATION7 
						  , STR_RELATION8 
						  , STR_RELATION9 
						  , STR_RELATION10 
			        	  , NUM_RELATION1 
			        	  , NUM_RELATION2 
			        	  , NUM_RELATION3 
			        	  , NUM_RELATION4 
			        	  , YN_SYSTEM
			        	  , NO_SORT 			        	  
			        FROM	SY_HRCODE			        
			        WHERE	CL_CODE = 'IS74'
			        AND		CD_CODE <> '*'
			        AND     YN_USE = 'T'
			        AND     STR_RELATION2 = 'T' --신규,갱신,분납,추징,해지,환급 제외			        
               END
            ELSE
			   BEGIN
			        SELECT	CL_CODE					
			        		, CD_CODE
			        		, NM_CODE
			        		, NM_REMARK 
			        		, (case when YN_USE = 'T' then 1 else 0 end) AS YN_USE
			        		, STR_RELATION1 
			        		, STR_RELATION2 
			        		, STR_RELATION3 
			        		, STR_RELATION4 
			        		, STR_RELATION5 
			        		, STR_RELATION6 
							, STR_RELATION7 
							, STR_RELATION8 
							, STR_RELATION9 
							, STR_RELATION10 
			        		, NUM_RELATION1 
			        		, NUM_RELATION2 
			        		, NUM_RELATION3 
			        		, NUM_RELATION4 
			        		, YN_SYSTEM
			        		, NO_SORT 
			        
			        FROM	SY_HRCODE
			        
			        WHERE	CL_CODE = 'IS74'
			        AND		CD_CODE <> '*'
			        AND     YN_USE = 'T'
			        AND     STR_RELATION2 = 'T' --신규,갱신,분납,추징,해지,환급 제외
			        ORDER BY NO_SORT
               END
		END
    --계약구분 조회 ------------------------------//끝
END


