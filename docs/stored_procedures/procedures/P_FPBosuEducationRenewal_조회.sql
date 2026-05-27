

CREATE PROCEDURE [dbo].[P_FPBosuEducationRenewal_조회]
/*========================================================*/
-- 작성일	:	2016.06.02
-- 작성자	:	
-- 설명		:	FP보수교육 갱신 - 조회
-- 변경내용	:	
-- exec P_FPBosuEducationRenewal_조회 '0000000001', '', ''
-- select * from 사원_보수교육이력 where 사원코드 = '209515'
-- select * from 사원_상세2 where 사원코드 = '220090'
/*========================================================*/
 @점포코드			AS NVARCHAR(10)
 ,@시작일자			AS NVARCHAR(8)
 ,@종료일자			AS NVARCHAR(8)
AS

BEGIN

SET NOCOUNT ON; 

		DECLARE @재적기준종료일자 varchar(8)
		
		IF ISNULL(@점포코드,'') ='' SET @점포코드='0000000001'

		IF len(@시작일자) > 0
		BEGIN
			SET @시작일자 = @시작일자 + '01'		
		END

		IF len(@종료일자) > 0
		BEGIN
			SET @종료일자 = CONVERT(NVARCHAR, DATEADD(MM, 1, CONVERT(DATETIME, @종료일자 + '01')), 112);
			SET @종료일자 = CONVERT(NVARCHAR, DATEADD(DD, -1, CONVERT(DATETIME, @종료일자)), 112);
			SET @재적기준종료일자 = @종료일자
		END
		ELSE IF len(@종료일자) = 0
		BEGIN
			SET @재적기준종료일자 = CONVERT(VARCHAR(8),GETDATE(),112)
		END

		DECLARE @본부코드 NVARCHAR(10)	=	''
		DECLARE @지사코드 NVARCHAR(10)	=	''
		DECLARE @지점코드 NVARCHAR(10)	=	''
		DECLARE @점포레벨 NVARCHAR(1)	=	''


		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드

		IF @점포레벨 = '2'	--본부
			BEGIN
				SET @본부코드 = @점포코드
				SET @지사코드 = ''
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '4'		--지사
			BEGIN
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SET @지사코드 = @점포코드
				SET @지점코드 = ''
			END
		ELSE IF @점포레벨 = '5'		--지점
			BEGIN
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
				SET @지점코드 = @점포코드
			END


	SELECT	HU.사원코드
	--,		BS.NO_EMP
	,		HU.사원명
	,		BR.본부명									AS 본부명
	,		BR.지사명									AS 지사명
	,		BR.지점명									AS 지점명
	,		RE.NM_CODE									AS 직책

	,		ISNULL((	
			SELECT TOP 1 
			CASE WHEN ISDATE(협회등록일자) = 1
			THEN CONVERT(VARCHAR(10), CAST(협회등록일자 AS DATETIME)  , 112) ELSE 협회등록일자 END
			FROM	사원_생손보협회등록말소이력	HPD11 
			WHERE HPD11.사원코드 = HU.사원코드
			AND 협회구분 = 'H01'
			and	isdate(협회말소일자) = 0
			ORDER BY 협회등록일자 DESC
			), '')										AS 생보협회등록일자
	,		ISNULL((
			SELECT TOP 1 
			CASE WHEN ISDATE(협회등록일자) = 1
			THEN CONVERT(VARCHAR(10), CAST(협회등록일자 AS DATETIME) , 112) ELSE 협회등록일자 END
			FROM 사원_생손보협회등록말소이력 HPD11 
			WHERE HPD11.사원코드 = HU.사원코드
			AND 협회구분 = 'H02'
			and	isdate(협회말소일자) = 0
			ORDER BY 협회등록일자 DESC
			), '')										AS 손보협회등록일자

	,		BS.생보보수교육시작일자
	,		BS.생보보수교육종료일자
	,		(CASE WHEN ISNULL(BS.생보보수전교육이수여부,'F') = 'F' THEN 0 ELSE 1 END)	AS 생보보수전교육이수여부
	,		(CASE WHEN ISNULL(BS.생보보수교육이수여부,'F') = 'F' THEN 0 ELSE 1 END)		AS 생보보수교육이수여부

	,		BS.손보보수교육시작일자
	,		BS.손보보수교육종료일자
	,		(CASE WHEN ISNULL(BS.손보보수전교육이수여부,'F') = 'F' THEN 0 ELSE 1 END)	AS 손보보수전교육이수여부
	,		(CASE WHEN ISNULL(BS.손보보수교육이수여부,'F') = 'F' THEN 0 ELSE 1 END)		AS 손보보수교육이수여부
 
	,		HU.등록사원코드

	FROM	(
			SELECT	A.사원코드
			,		MAX(A.생보보수교육시작일자)		AS 생보보수교육시작일자
			,		MAX(A.생보보수교육종료일자)		AS 생보보수교육종료일자
			,		''								AS 생보보수전교육이수여부
			,		MAX(A.생보보수교육이수여부)		AS 생보보수교육이수여부

			,		MAX(A.손보보수교육시작일자)		AS 손보보수교육시작일자
			,		MAX(A.손보보수교육종료일자)		AS 손보보수교육종료일자
			,		''								AS 손보보수전교육이수여부
			,		MAX(A.손보보수교육이수여부)		AS 손보보수교육이수여부
			,		''					AS 등록사원코드

			FROM	(
					SELECT	A.사원코드
					,		A.보수교육시작일자		AS 생보보수교육시작일자
					,		A.보수교육종료일자		AS 생보보수교육종료일자
					,		A.보수교육이수여부		AS 생보보수교육이수여부

					,		''			AS 손보보수교육시작일자
					,		''			AS 손보보수교육종료일자
					,		''			AS 손보보수교육이수여부
					,		A.등록사원코드
					FROM	사원_보수교육이력			A		--select * from 사원_보수교육이력 where 사원코드 = '218446'
							INNER JOIN	(
										SELECT	a.사원코드
										,		MAX(a.보수교육시작일자)	AS 보수교육시작일자
										FROM	사원_보수교육이력 a
												INNER JOIN 사원_생손보협회등록말소이력 B ON A.사원코드 = B.사원코드  AND A.생손보구분 = (CASE WHEN B.협회구분 = 'H01' THEN 'ED0101' ELSE 'ED0102' END) 
										WHERE	a.생손보구분 = 'ED0101'
										and		isdate(b.협회말소일자) = 0
										GROUP BY a.사원코드
										)		B	ON	A.사원코드 = B.사원코드 AND A.보수교육시작일자 = B.보수교육시작일자
					WHERE	A.생손보구분 = 'ED0101'
					AND		(len(@시작일자)=0 OR A.보수교육종료일자 BETWEEN @시작일자 AND @종료일자) -- @시작일자 @종료일자
					
					UNION ALL

					SELECT	A.사원코드
					,		''			AS 생보보수교육시작일자
					,		''			AS 생보보수교육종료일자
					,		''			AS 생보보수교육이수여부

					,		A.보수교육시작일자	AS 손보보수교육시작일자
					,		A.보수교육종료일자	AS 손보보수교육종료일자
					,		A.보수교육이수여부	AS 손보보수교육이수여부
					,		A.등록사원코드
					FROM	사원_보수교육이력	A
							INNER JOIN	(
										SELECT	a.사원코드
										,		MAX(a.보수교육시작일자)	AS 보수교육시작일자
										FROM	사원_보수교육이력 a
												INNER JOIN 사원_생손보협회등록말소이력 B  ON A.사원코드 = B.사원코드  AND A.생손보구분 = (CASE WHEN B.협회구분 = 'H01' THEN 'ED0101' ELSE 'ED0102' END) 
										WHERE	a.생손보구분 = 'ED0102'
										and		isdate(b.협회말소일자) = 0
										GROUP BY a.사원코드
										)		B	ON	A.사원코드 = B.사원코드 AND A.보수교육시작일자 = B.보수교육시작일자
					WHERE	A.생손보구분 = 'ED0102'
					AND		(len(@시작일자)=0 OR A.보수교육종료일자 BETWEEN @시작일자 AND @종료일자)
					)	A
			GROUP BY A.사원코드
			)													BS
			INNER JOIN 사원마스터							HU(nolock) 	ON 	BS.사원코드 = HU.사원코드
			LEFT OUTER JOIN F_재적기준_사용인코드_전체기준(@재적기준종료일자) 	SR	ON	HU.사원코드 = SR.사원코드	--재적인

			INNER join F_ORG_TopDown_현시점(@점포코드) BR on HU.직상점포 = BR.점포코드
			--LEFT OUTER JOIN 점포마스터							BR	ON	HU.직상점포 = BR.점포코드
			--LEFT OUTER JOIN 점포마스터							DV	ON	BR.직상점포코드 = DV.점포코드
			--LEFT OUTER JOIN 점포마스터							RG	ON	DV.직상점포코드 = RG.점포코드

			LEFT OUTER JOIN SY_HRCODE							RE (nolock) ON	RE.CL_CODE = 'IS10' AND HU.직책코드 = RE.CD_CODE	--직책

			

	WHERE	1=1
	--재적FP만 조회할 경우
	AND		SR.사원코드 IS NOT NULL
	AND		ISNULL(HU.퇴직여부, 'F') = 'F'

	--AND		(len(@본부코드)=0 OR RG.점포코드 = @본부코드)
	--AND		(len(@지사코드)=0 OR DV.점포코드 = @지사코드)
	--AND		(len(@지점코드)=0 OR BR.점포코드 = @지점코드)
	AND		
		((len(@시작일자)=0 OR BS.생보보수교육종료일자 BETWEEN @시작일자 AND @종료일자)
		OR
		(len(@시작일자)=0 OR BS.손보보수교육종료일자 BETWEEN @시작일자 AND @종료일자))
	
	ORDER BY BR.순서3, HU.사원명
	;
	
END

