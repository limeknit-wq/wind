

CREATE PROC [dbo].[P_BranchHaveOfficeMachineReport_전산기기조회]
/*========================================================*/
-- 작성일	:	2016.05.31
-- 작성자	:	
-- 설명		:	전산기기 보유현황 조회
-- 변경이력	:	
-- EXEC [P_BranchHaveOfficeMachineReport_전산기기조회] '%', '%', '%', '%'
-- SELECT * FROM OG_DEPT
/*========================================================*/
 @점포코드			AS  NVARCHAR(10)
,@보험사코드		AS	NVARCHAR(10)
AS
  
BEGIN
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED 
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON

		DECLARE @본부코드 NVARCHAR(10)	=	''
		DECLARE @지사코드 NVARCHAR(10)	=	''
		DECLARE @지점코드 NVARCHAR(10)	=	''
		DECLARE @점포레벨 NVARCHAR(1)	=	''


		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드
		PRINT @점포레벨
		PRINT len(@점포레벨)

		IF @점포레벨 = '2'
			BEGIN
				SET @본부코드 = @점포코드
				SET @지사코드 = ''
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '4'
			BEGIN
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SET @지사코드 = @점포코드
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '5'
			BEGIN
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
				SET @지점코드 = @점포코드
			END

	--
	SELECT	CASE WHEN BR.점포코드 = '0000000010' AND RG.점포코드 IS NULL		--select * from 점포마스터 where 과거조직코드 = 'A000101'
			THEN '본사'
			ELSE RG.점포명
			END					AS NM_REGION
	,		CASE WHEN BR.점포코드 = '0000000010' AND RG.점포코드 IS NULL		--A000101
			THEN '본사'
			ELSE DV.점포명
			END					AS NM_DIVISION
	,		BR.점포명			AS NM_BRANCH
	,		S1.NM_CODE			AS NM_ISRCORP
	,		OM.REC_NUMBER

	,		MAX(OM.M01_MANAGE)													AS M01_MANAGE
	,		MAX(OM.M01_MEMO)													AS M01_MEMO
	,		CASE WHEN ISNULL(MAX(OM.M01_MANAGE), '') = '' THEN 0 ELSE 1 END		AS M01_COUNT
	,		MAX(OM.M02_MANAGE)													AS M02_MANAGE
	,		MAX(OM.M02_MEMO)													AS M02_MEMO
	,		CASE WHEN ISNULL(MAX(OM.M02_MANAGE), '') = '' THEN 0 ELSE 1 END		AS M02_COUNT
	,		MAX(OM.M03_MANAGE)													AS M03_MANAGE
	,		MAX(OM.M03_MEMO)													AS M03_MEMO
	,		CASE WHEN ISNULL(MAX(OM.M03_MANAGE), '') = '' THEN 0 ELSE 1 END		AS M03_COUNT
	,		MAX(OM.M04_MANAGE)													AS M04_MANAGE
	,		MAX(OM.M04_MEMO)													AS M04_MEMO
	,		CASE WHEN ISNULL(MAX(OM.M04_MANAGE), '') = '' THEN 0 ELSE 1 END		AS M04_COUNT
	,		MAX(OM.M05_MANAGE)													AS M05_MANAGE
	,		MAX(OM.M05_MEMO)													AS M05_MEMO
	,		CASE WHEN ISNULL(MAX(OM.M05_MANAGE), '') = '' THEN 0 ELSE 1 END		AS M05_COUNT
	,		MAX(OM.M06_MANAGE)													AS M06_MANAGE
	,		MAX(OM.M06_MEMO)													AS M06_MEMO
	,		CASE WHEN ISNULL(MAX(OM.M06_MANAGE), '') = '' THEN 0 ELSE 1 END		AS M06_COUNT
	,		MAX(OM.M07_MANAGE)													AS M07_MANAGE
	,		MAX(OM.M07_MEMO)													AS M07_MEMO
	,		CASE WHEN ISNULL(MAX(OM.M07_MANAGE), '') = '' THEN 0 ELSE 1 END		AS M07_COUNT
	,		RG.순서1															AS NO_SORT

	FROM	(
			SELECT	점포코드
			,		보험사코드
			,		ROW_NUMBER() OVER(PARTITION BY 점포코드, 보험사코드 ORDER BY 전산기기코드, 전산기기관리번호)	AS REC_NUMBER
			,		CASE WHEN 전산기기코드 = 'M01' THEN 전산기기관리번호 ELSE '' END	AS M01_MANAGE
			,		CASE WHEN 전산기기코드 = 'M01' THEN 비고 ELSE '' END			AS M01_MEMO
			,		''																	AS M02_MANAGE
			,		''																	AS M02_MEMO
			,		''																	AS M03_MANAGE
			,		''																	AS M03_MEMO
			,		''																	AS M04_MANAGE
			,		''																	AS M04_MEMO
			,		''																	AS M05_MANAGE
			,		''																	AS M05_MEMO
			,		''																	AS M06_MANAGE
			,		''																	AS M06_MEMO
			,		''																	AS M07_MANAGE
			,		''																	AS M07_MEMO
			FROM	점포_전산기기
			WHERE	전산기기코드 = 'M01'
			AND		ISNULL(반납일자, '') = ''
			UNION ALL
			SELECT	점포코드
			,		보험사코드
			,		ROW_NUMBER() OVER(PARTITION BY 점포코드, 보험사코드 ORDER BY 전산기기코드, 전산기기관리번호)	AS REC_NUMBER
			,		''															AS M01_MANAGE
			,		''															AS M01_MEMO
			,		CASE WHEN 전산기기코드 = 'M02' THEN 전산기기관리번호 ELSE '' END	AS M02_MANAGE
			,		CASE WHEN 전산기기코드 = 'M02' THEN 비고 ELSE '' END				AS M02_MEMO
			,		''																	AS M03_MANAGE
			,		''																	AS M03_MEMO
			,		''																	AS M04_MANAGE
			,		''																	AS M04_MEMO
			,		''																	AS M05_MANAGE
			,		''																	AS M05_MEMO
			,		''																	AS M06_MANAGE
			,		''																	AS M06_MEMO
			,		''																	AS M07_MANAGE
			,		''																	AS M07_MEMO
			FROM	점포_전산기기
			WHERE	전산기기코드 = 'M02'
			AND		ISNULL(반납일자, '') = ''
			UNION ALL
			SELECT	점포코드
			,		보험사코드
			,		ROW_NUMBER() OVER(PARTITION BY 점포코드, 보험사코드 ORDER BY 전산기기코드, 전산기기관리번호)	AS REC_NUMBER
			,		''																	AS M01_MANAGE
			,		''																	AS M01_MEMO
			,		''																	AS M02_MANAGE
			,		''																	AS M02_MEMO
			,		CASE WHEN 전산기기코드 = 'M03' THEN 전산기기관리번호 ELSE '' END	AS M03_MANAGE
			,		CASE WHEN 전산기기코드 = 'M03' THEN 비고 ELSE '' END				AS M03_MEMO
			,		''																	AS M04_MANAGE
			,		''																	AS M04_MEMO
			,		''																	AS M05_MANAGE
			,		''																	AS M05_MEMO
			,		''																	AS M06_MANAGE
			,		''																	AS M06_MEMO
			,		''																	AS M07_MANAGE
			,		''																	AS M07_MEMO
			FROM	점포_전산기기
			WHERE	전산기기코드 = 'M03'
			AND		ISNULL(반납일자, '') = ''
			UNION ALL
			SELECT	점포코드
			,		보험사코드
			,		ROW_NUMBER() OVER(PARTITION BY 점포코드, 보험사코드 ORDER BY 전산기기코드, 전산기기관리번호)	AS REC_NUMBER
			,		''																	AS M01_MANAGE
			,		''																	AS M01_MEMO
			,		''																	AS M02_MANAGE
			,		''																	AS M02_MEMO
			,		''																	AS M03_MANAGE
			,		''																	AS M03_MEMO
			,		CASE WHEN 전산기기코드 = 'M04' THEN 전산기기관리번호 ELSE '' END	AS M04_MANAGE
			,		CASE WHEN 전산기기코드 = 'M04' THEN 비고 ELSE '' END				AS M04_MEMO
			,		''																	AS M05_MANAGE
			,		''																	AS M05_MEMO
			,		''																	AS M06_MANAGE
			,		''																	AS M06_MEMO
			,		''																	AS M07_MANAGE
			,		''																	AS M07_MEMO
			FROM	점포_전산기기
			WHERE	전산기기코드 = 'M04'
			AND		ISNULL(반납일자, '') = ''
			UNION ALL
			SELECT	점포코드
			,		보험사코드
			,		ROW_NUMBER() OVER(PARTITION BY 점포코드, 보험사코드 ORDER BY 전산기기코드, 전산기기관리번호)	AS REC_NUMBER
			,		''																	AS M01_MANAGE
			,		''																	AS M01_MEMO
			,		''																	AS M02_MANAGE
			,		''																	AS M02_MEMO
			,		''																	AS M03_MANAGE
			,		''																	AS M03_MEMO
			,		''																	AS M04_MANAGE
			,		''																	AS M04_MEMO
			,		CASE WHEN 전산기기코드 = 'M05' THEN 전산기기관리번호 ELSE '' END	AS M05_MANAGE
			,		CASE WHEN 전산기기코드 = 'M05' THEN 비고 ELSE '' END				AS M05_MEMO
			,		''																	AS M06_MANAGE
			,		''																	AS M06_MEMO
			,		''																	AS M07_MANAGE
			,		''																	AS M07_MEMO
			FROM	점포_전산기기
			WHERE	전산기기코드 = 'M05'
			AND		ISNULL(반납일자, '') = ''
			UNION ALL
			SELECT	점포코드
			,		보험사코드
			,		ROW_NUMBER() OVER(PARTITION BY 점포코드, 보험사코드 ORDER BY 전산기기코드, 전산기기관리번호)	AS REC_NUMBER
			,		''																	AS M01_MANAGE
			,		''																	AS M01_MEMO
			,		''																	AS M02_MANAGE
			,		''																	AS M02_MEMO
			,		''																	AS M03_MANAGE
			,		''																	AS M03_MEMO
			,		''																	AS M04_MANAGE
			,		''																	AS M04_MEMO
			,		''																	AS M05_MANAGE
			,		''																	AS M05_MEMO
			,		CASE WHEN 전산기기코드 = 'M06' THEN 전산기기관리번호 ELSE '' END	AS M06_MANAGE
			,		CASE WHEN 전산기기코드 = 'M06' THEN 비고 ELSE '' END				AS M06_MEMO
			,		''																	AS M07_MANAGE
			,		''																	AS M07_MEMO
			FROM	점포_전산기기
			WHERE	전산기기코드 = 'M06'
			AND		ISNULL(반납일자, '') = ''
			UNION ALL
			SELECT	점포코드
			,		보험사코드
			,		ROW_NUMBER() OVER(PARTITION BY 점포코드, 보험사코드 ORDER BY 전산기기코드, 전산기기관리번호)	AS REC_NUMBER
			,		''																	AS M01_MANAGE
			,		''																	AS M01_MEMO
			,		''																	AS M02_MANAGE
			,		''																	AS M02_MEMO
			,		''																	AS M03_MANAGE
			,		''																	AS M03_MEMO
			,		''																	AS M04_MANAGE
			,		''																	AS M04_MEMO
			,		''																	AS M05_MANAGE
			,		''																	AS M05_MEMO
			,		''																	AS M06_MANAGE
			,		''																	AS M06_MEMO
			,		CASE WHEN 전산기기코드 = 'M07' THEN 전산기기관리번호 ELSE '' END	AS M07_MANAGE
			,		CASE WHEN 전산기기코드 = 'M07' THEN 비고 ELSE '' END				AS M07_MEMO
			FROM	점포_전산기기
			WHERE	전산기기코드 = 'M07'
			AND		ISNULL(반납일자, '') = ''
			)						OM	
			LEFT JOIN 점포마스터	BR	ON	OM.점포코드 = BR.점포코드
			LEFT JOIN 점포마스터	DV	ON	BR.직상점포코드 = DV.점포코드
			LEFT JOIN 점포마스터	RG	ON	DV.직상점포코드 = RG.점포코드

			LEFT JOIN SY_HRCODE	S1	ON	S1.CL_CODE = 'IS01' AND OM.보험사코드 = S1.CD_CODE

	WHERE	1 = 1
					
	AND		CASE WHEN @본부코드 = '' OR @본부코드 = '%' OR @본부코드 = '0000000010' THEN '1' ELSE RG.점포코드 END
		=	CASE WHEN @본부코드 = '' OR @본부코드 = '%' OR @본부코드 = '0000000010' THEN '1' ELSE @본부코드 END
					
	AND		CASE WHEN @지사코드 = '' OR @지사코드 = '%' OR @지사코드 = '0000000010' THEN '1' ELSE DV.점포코드 END
		=	CASE WHEN @지사코드 = '' OR @지사코드 = '%' OR @지사코드 = '0000000010' THEN '1' ELSE @지사코드 END
					
	AND		CASE WHEN @지점코드 = '' OR @지점코드 = '%' OR @지점코드 = '0000000010' THEN '1' ELSE BR.점포코드 END
		=	CASE WHEN @지점코드 = '' OR @지점코드 = '%' OR @지점코드 = '0000000010' THEN '1' ELSE @지점코드 END
					
	AND		CASE WHEN @본부코드 = '0000000010' OR @지사코드 = '0000000010' OR @지점코드 = '0000000010' THEN BR.점포코드 ELSE '1' END
		=	CASE WHEN @본부코드 = '0000000010' OR @지사코드 = '0000000010' OR @지점코드 = '0000000010' THEN '0000000010' ELSE '1' END

	AND		( CASE WHEN @보험사코드 = '' OR @보험사코드 = '%' THEN '1' ELSE OM.보험사코드 END)
		=	( CASE WHEN @보험사코드 = '' OR @보험사코드 = '%' THEN '1' ELSE @보험사코드 END)

	GROUP BY RG.점포명, RG.점포코드, DV.점포명, DV.점포코드, BR.점포명, BR.점포코드, S1.NM_CODE, OM.REC_NUMBER, RG.순서1
	ORDER BY RG.순서1
	;

END

