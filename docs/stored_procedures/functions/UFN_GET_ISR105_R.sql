-- Type: SQL_TABLE_VALUED_FUNCTION

/***************************************************************
-- 작성일	:	2016.02.25
-- 작성자	:	B.S.H
-- 설명		:	지사수수료>원수사별 업적 및 수수료(세부)>KDB생명 : 업적분 - 유지율(%) R114, 지표값 R120, 가삭감율(%) R121

-- 변경이력	: 
-- 참고사항	: 

-- 구 PROC : SELECT * FROM [K-TAMS].[UFN_GET_ISR105_R]('201510', 'A601000')
-- 신 PROC : SELECT * FROM [KGA_MAIN].[UFN_GET_ISR105_R]('201510', 'A601000')

-- Drop FUNCTION UFN_GET_ISR105_R
***************************************************************/

CREATE FUNCTION [dbo].[UFN_GET_ISR105_R]
(	
 @ACCYYMM		AS	NVARCHAR(10)		--기준년월
,@CD_DEPT		AS	NVARCHAR(30)		--소속사코드(부서코드로변경)
)
RETURNS @Return_Table TABLE 
(
CD_DEPT				NVARCHAR(10)
,C01_R114_R			NUMERIC(10, 4)
,C01_R120_R			NUMERIC(10, 4)
,C01_R121_R			NUMERIC(10, 4)
)

BEGIN 

	DECLARE @I_CD_DEPT AS	NVARCHAR(10);

DECLARE @C01_R114_R		AS NUMERIC(10, 4)
,		@C01_R120_R		AS NUMERIC(10, 4)
,		@C01_R121_R		AS NUMERIC(10, 4);

	IF @CD_DEPT = '%' OR @CD_DEPT = ''
		SET @I_CD_DEPT = 'AAAA';
		
	--지사전체의 소속사명을 보여주기 위한 
	IF LEFT(@CD_DEPT ,2) = 'JI'
		SET @I_CD_DEPT = RTRIM(SUBSTRING(@CD_DEPT, 3, 20));
	ELSE
		SET @I_CD_DEPT = @CD_DEPT;
	
			SELECT  
					@C01_R114_R = ISNULL(R114.CONTACTAMT, 0)

			,		@C01_R120_R = ISNULL(R120.CONTACTAMT, 0)

			,		@C01_R121_R = CASE WHEN ( ISNULL(R114.CONTACTAMT, 0)	 = 0 ) THEN 100 ELSE
						CASE WHEN ( ISNULL(R120.CONTACTAMT, 0) < 7 ) AND ( ISNULL(R114.CONTACTAMT, 0)	 < 90 ) THEN 80 ELSE
							CASE WHEN (ISNULL(R120.CONTACTAMT, 0) < 7 ) AND ( ISNULL(R114.CONTACTAMT, 0)	 >= 90 ) THEN 100 ELSE
								CASE WHEN ( ISNULL(R120.CONTACTAMT, 0) >= 7 ) AND ( ISNULL(R114.CONTACTAMT, 0)	 >= 95 ) THEN 110 ELSE
									CASE WHEN ( ISNULL(R120.CONTACTAMT, 0) >= 7 ) AND ( ISNULL(R114.CONTACTAMT, 0)	 >= 90 ) THEN 105 ELSE
										CASE WHEN ( ISNULL(R120.CONTACTAMT, 0) >= 7 ) AND ( ISNULL(R114.CONTACTAMT, 0)	 >= 85 ) THEN 100 ELSE
											CASE WHEN ( ISNULL(R120.CONTACTAMT, 0) >= 7 ) AND ( ISNULL(R114.CONTACTAMT, 0)	 >= 80 ) THEN 95 ELSE
												CASE WHEN ( ISNULL(R120.CONTACTAMT, 0) >= 7 ) AND ( ISNULL(R114.CONTACTAMT, 0)	 < 80 ) THEN 80 ELSE 0 END
											END
										END
									END
								END
							END
						END
					END

			FROM	(
					SELECT	
							A.ACCYYMM
					,		ISNULL(SUM(A.PAYTOTAL), 0)		PAYTOTAL
					,		ISNULL(SUM(A.TAXAMT), 0)		TAXAMT
					,		ISNULL(SUM(A.FIRMBANKAMT), 0)	FIRMBANKAMT
					FROM	IS_INCOMETOTAL A
					INNER JOIN [K-TAMS]..UFN_GET_DEPT_TO_COMPANY3(@I_CD_DEPT) B ON A.CD_COMPANY= B.CD_COMPANY	--조회조건
					WHERE	A.ACCYYMM = @ACCYYMM
					AND		A.ISRCORPCD = 'ISR105'
					GROUP BY A.ACCYYMM
					) IC

						LEFT OUTER JOIN (
										--유지율
											SELECT ACCYYMM, 
														( CASE WHEN SUM(A.R999) > 0 THEN ROUND(SUM(A.R998)  / SUM(A.R999) * 100  ,1,1) ELSE 0 END )  	AS CONTACTAMT
											FROM 
												( 
													SELECT  ACCYYMM
															,		CASE WHEN INITEMGBCD = 'C01' AND INITEMCD = '998' THEN ISNULL((CONTACTAMT), 0) ELSE 0 END AS R998
															,		CASE WHEN INITEMGBCD = 'C01' AND INITEMCD = '999' THEN ISNULL((CONTACTAMT), 0) ELSE 0 END AS R999

													FROM	IS_INCOMERESULT A	WITH(NOLOCK)
													INNER JOIN [K-TAMS]..UFN_GET_DEPT_TO_COMPANY3(@I_CD_DEPT) B ON A.CD_COMPANY= B.CD_COMPANY	--조회조건
													WHERE	ACCYYMM = @ACCYYMM
				--									AND		CD_COMPANY = @I_CD_DEPT
													AND		ISRCORPCD = 'ISR105'
													AND		INITEMGBCD = 'C01'
												)	A

											GROUP BY ACCYYMM

										) R114
	--						ON	IC.CD_COMPANY = R115.CD_COMPANY
							ON	IC.ACCYYMM = R114.ACCYYMM

						LEFT OUTER JOIN (
										--지표적용회차
										SELECT  ACCYYMM
										,		ISNULL(MAX(CONTACTAMT), 0) AS CONTACTAMT
										FROM	IS_INCOMERESULT A	WITH(NOLOCK)
										INNER JOIN [K-TAMS]..UFN_GET_DEPT_TO_COMPANY3(@I_CD_DEPT) B ON A.CD_COMPANY= B.CD_COMPANY	--조회조건
										WHERE	ACCYYMM = @ACCYYMM
	--									AND		CD_COMPANY = @I_CD_DEPT
										AND		ISRCORPCD = 'ISR105'
										AND		INITEMGBCD = 'C01'
										AND		INITEMCD = '120'
										GROUP BY ACCYYMM
										) R120
	--						ON	IC.CD_COMPANY = R115.CD_COMPANY
							ON	IC.ACCYYMM = R120.ACCYYMM
	
	INSERT INTO @Return_Table	(	CD_DEPT
									,C01_R114_R
									,C01_R120_R
									,C01_R121_R
								)
						VALUES	(	@CD_DEPT,
									ISNULL(@C01_R114_R, 0),
									ISNULL(@C01_R120_R, 0),
									ISNULL(@C01_R121_R, 0)
								)
	;

	RETURN
END



