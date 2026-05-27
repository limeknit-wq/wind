

CREATE PROC [dbo].[P_RecruitTurnOutDivisionAnalysis02_조회]
/*========================================================*/
-- 작성일	:	2016.07.24
-- 작성자	:	
-- 설명		:	리크루팅지사관리 - 조회(점포등급사정평가)
-- 변경이력	:	
-- EXEC USP_RecruitTurnOutDivisionAnalysis02_Sel01 'A600000','A601000',''		,'2015','1','1'
-- EXEC P_RecruitTurnOutDivisionAnalysis02_조회 '0000000229','','2016','1','1'
-- select * from OG_STORECLASS_EVAL where 과거조직코드='A601000'
-- select 직상점포코드 from 점포마스터 where 점포코드='0000000229'
/*========================================================*/
 @점포코드			AS	NVARCHAR(10)
-- @본부코드			AS	NVARCHAR(10)
--,@지사코드		AS	NVARCHAR(10)
,@도입지사코드	AS	NVARCHAR(10)

,@업적년도			AS	NVARCHAR(4)
,@분기			AS	NVARCHAR(1)

,@탭			AS	NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
Set NOCOUNT on

		DECLARE @본부코드 NVARCHAR(10)	=	''
		DECLARE @지사코드 NVARCHAR(10)	=	''

		DECLARE @점포레벨 NVARCHAR(1)	=	''


		SELECT @점포레벨 = 점포레벨 FROM 점포마스터 WHERE 점포코드 = @점포코드

		IF @점포레벨 = '2'
			BEGIN
				SET @본부코드 = @점포코드
				SET @지사코드 = ''
			END
		ELSE IF @점포레벨 = '4'
			BEGIN
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SET @지사코드 = @점포코드
			END
		ELSE IF @점포레벨 = '5'
			BEGIN
				SELECT @지사코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @점포코드
				SELECT @본부코드 = 직상점포코드 FROM 점포마스터 WHERE 점포코드 = @지사코드
			END


	IF @탭 = '1'
	BEGIN
		--분기별 점포평가
		SELECT	SE.년도
		,		SE.분기
		,		RG.점포코드							AS CD_REGION
		,		REPLACE(RG.점포명, '지역본부', '')	AS NM_REGION
		,		SE.점포코드
		,		SE.점포명
		,		AC.DT_BIRTH
		,		AC.BR_GUBUN
		,		SE.영업차월
		,		SE.평가차월
		
		,		SE.재적1
		,		SE.재적2
		,		SE.재적3
		,		SE.재적평균
		,		SE.유실적1
		,		SE.유실적2
		,		SE.유실적3
		,		SE.유실적평균
		,		SE.월납P1
		,		SE.월납P2
		,		SE.월납P3
		,		SE.월납P평균
		,		SE.장기계약수수료1
		,		SE.장기계약수수료2
		,		SE.장기계약수수료3
		,		SE.장기계약수수료평균
		,		SE.자동차수수료1
		,		SE.자동차수수료2
		,		SE.자동차수수료3
		,		SE.자동차수수료평균
		,		SE.유지율13회차1
		,		SE.유지율13회차2
		,		SE.유지율13회차3
		,		SE.합산유지율13회차3개월

		,		SE.신계약건수1
		,		SE.신계약건수2
		,		SE.신계약건수3
		,		SE.신계약건수계
		,		SE.불판건수1
		,		SE.불판건수2
		,		SE.불판건수3
		,		SE.불판건수계
		,		SE.불완전판매율
		
		,		SE.현지사등급
		,		SE.평가기준유실적
		,		SE.평가기준월P
		,		SE.평가기준수수료
		,		SE.평가기준유지율	
		,		SE.평가점수
		,		SE.목표달성여부
		,		SE.평가등급

		,		SE.업적등급
		,		SE.차월적용등급
		,		SE.업적차월적용등급

		FROM	OG_STORECLASS_EVAL				SE
				LEFT OUTER JOIN 점포마스터		DV	ON	SE.점포코드 = DV.점포코드			--지사
				LEFT OUTER JOIN 점포마스터		RG	ON	DV.직상점포코드 = RG.점포코드		--본부
				LEFT OUTER JOIN	(
								SELECT	DV.점포코드
								,		MAX(CASE WHEN AC.직할여부 = 'T' THEN AC.설립승인일 ELSE '' END)	AS DT_BIRTH
								,		MAX(AC.점포영업유무)											AS 점포영업유무
								,		MAX(SY.NM_CODE)													AS BR_GUBUN
								FROM	점포마스터						AC
										--LEFT OUTER JOIN 점포마스터		BR	ON	AC.CD_DEPT = BR.CD_DEPT
										LEFT OUTER JOIN 점포마스터		DV	ON	AC.직상점포코드 = DV.점포코드
										LEFT OUTER JOIN SY_HRCODE	SY	ON	SY.CL_CODE = 'IS21' AND AC.점포구분 = SY.CD_CODE
								WHERE	1=1
								--and DV.점포코드 = '0000000221'
								GROUP BY DV.점포코드
								)			AC	ON	DV.점포코드 = AC.점포코드
				--피도입지사
				INNER JOIN DBO.[UFN_GET_TURN_OUT_DIVISION](@본부코드, @지사코드)	SS	ON	DV.점포코드 = SS.점포코드	--@본부코드 @지사코드

		WHERE	SE.년도 = @업적년도
		AND		SE.분기 = @분기
		AND		AC.점포영업유무 = 'T'

		--AND		(len(@도입지사코드)=0 OR DV.점포코드 = @도입지사코드)	select * from DBO.[UFN_GET_TURN_OUT_DIVISION]('0000000011', '0000000229')

		ORDER BY DV.순서1
		;
	END
	ELSE IF @탭 = '2'
	BEGIN
		--년간 점포평가
		SELECT	AA.년도
		,		AA.CD_REGION
		,		REPLACE(AA.NM_REGION, '지역본부', '')	AS NM_REGION
		,		AA.점포코드
		,		AA.점포명

		,		SUM(AA.B_QUARTER1)	AS B_QUARTER1
		,		SUM(AA.B_QUARTER2)	AS B_QUARTER2
		,		SUM(AA.B_QUARTER3)	AS B_QUARTER3
		,		SUM(AA.B_QUARTER4)	AS B_QUARTER4

		,		SUM(AA.U_QUARTER1)	AS U_QUARTER1
		,		SUM(AA.U_QUARTER2)	AS U_QUARTER2
		,		SUM(AA.U_QUARTER3)	AS U_QUARTER3
		,		SUM(AA.U_QUARTER4)	AS U_QUARTER4

		,		SUM(AA.M_QUARTER1)	AS M_QUARTER1
		,		SUM(AA.M_QUARTER2)	AS M_QUARTER2
		,		SUM(AA.M_QUARTER3)	AS M_QUARTER3
		,		SUM(AA.M_QUARTER4)	AS M_QUARTER4

		,		SUM(AA.S_QUARTER1)	AS S_QUARTER1
		,		SUM(AA.S_QUARTER2)	AS S_QUARTER2
		,		SUM(AA.S_QUARTER3)	AS S_QUARTER3
		,		SUM(AA.S_QUARTER4)	AS S_QUARTER4

		,		SUM(AA.C_QUARTER1)	AS C_QUARTER1
		,		SUM(AA.C_QUARTER2)	AS C_QUARTER2
		,		SUM(AA.C_QUARTER3)	AS C_QUARTER3
		,		SUM(AA.C_QUARTER4)	AS C_QUARTER4

		,		SUM(AA.R_QUARTER1)	AS R_QUARTER1
		,		SUM(AA.R_QUARTER2)	AS R_QUARTER2
		,		SUM(AA.R_QUARTER3)	AS R_QUARTER3
		,		SUM(AA.R_QUARTER4)	AS R_QUARTER4

		,		MAX(AA.Y_QUARTER1)	AS Y_QUARTER1
		,		MAX(AA.Y_QUARTER2)	AS Y_QUARTER2
		,		MAX(AA.Y_QUARTER3)	AS Y_QUARTER3
		,		MAX(AA.Y_QUARTER4)	AS Y_QUARTER4

		,		MAX(AA.GRADE1)		AS GRADE1
		,		MAX(AA.GRADE2)		AS GRADE2
		,		MAX(AA.GRADE3)		AS GRADE3
		,		MAX(AA.GRADE4)		AS GRADE4

		FROM	(
				SELECT	SE.년도
				,		RG.점포코드							AS CD_REGION
				,		RG.점포명							AS NM_REGION
				,		SE.점포코드
				,		SE.점포명

				,		CASE WHEN SE.분기 = '1' THEN SE.재적평균 ELSE 0 END B_QUARTER1
				,		CASE WHEN SE.분기 = '2' THEN SE.재적평균 ELSE 0 END B_QUARTER2
				,		CASE WHEN SE.분기 = '3' THEN SE.재적평균 ELSE 0 END B_QUARTER3
				,		CASE WHEN SE.분기 = '4' THEN SE.재적평균 ELSE 0 END B_QUARTER4

				,		CASE WHEN SE.분기 = '1' THEN SE.유실적평균 ELSE 0 END U_QUARTER1
				,		CASE WHEN SE.분기 = '2' THEN SE.유실적평균 ELSE 0 END U_QUARTER2
				,		CASE WHEN SE.분기 = '3' THEN SE.유실적평균 ELSE 0 END U_QUARTER3
				,		CASE WHEN SE.분기 = '4' THEN SE.유실적평균 ELSE 0 END U_QUARTER4

				,		CASE WHEN SE.분기 = '1' THEN SE.월납P평균 ELSE 0 END M_QUARTER1
				,		CASE WHEN SE.분기 = '2' THEN SE.월납P평균 ELSE 0 END M_QUARTER2
				,		CASE WHEN SE.분기 = '3' THEN SE.월납P평균 ELSE 0 END M_QUARTER3
				,		CASE WHEN SE.분기 = '4' THEN SE.월납P평균 ELSE 0 END M_QUARTER4

				,		CASE WHEN SE.분기 = '1' THEN SE.장기계약수수료평균 ELSE 0 END S_QUARTER1
				,		CASE WHEN SE.분기 = '2' THEN SE.장기계약수수료평균 ELSE 0 END S_QUARTER2
				,		CASE WHEN SE.분기 = '3' THEN SE.장기계약수수료평균 ELSE 0 END S_QUARTER3
				,		CASE WHEN SE.분기 = '4' THEN SE.장기계약수수료평균 ELSE 0 END S_QUARTER4

				,		CASE WHEN SE.분기 = '1' THEN SE.자동차수수료평균 ELSE 0 END C_QUARTER1
				,		CASE WHEN SE.분기 = '2' THEN SE.자동차수수료평균 ELSE 0 END C_QUARTER2
				,		CASE WHEN SE.분기 = '3' THEN SE.자동차수수료평균 ELSE 0 END C_QUARTER3
				,		CASE WHEN SE.분기 = '4' THEN SE.자동차수수료평균 ELSE 0 END C_QUARTER4

				,		CASE WHEN SE.분기 = '1' THEN SE.합산유지율13회차3개월 ELSE 0 END R_QUARTER1
				,		CASE WHEN SE.분기 = '2' THEN SE.합산유지율13회차3개월 ELSE 0 END R_QUARTER2
				,		CASE WHEN SE.분기 = '3' THEN SE.합산유지율13회차3개월 ELSE 0 END R_QUARTER3
				,		CASE WHEN SE.분기 = '4' THEN SE.합산유지율13회차3개월 ELSE 0 END R_QUARTER4

				,		CASE WHEN SE.분기 = '1' THEN SE.목표달성여부 ELSE '' END Y_QUARTER1
				,		CASE WHEN SE.분기 = '2' THEN SE.목표달성여부 ELSE '' END Y_QUARTER2
				,		CASE WHEN SE.분기 = '3' THEN SE.목표달성여부 ELSE '' END Y_QUARTER3
				,		CASE WHEN SE.분기 = '4' THEN SE.목표달성여부 ELSE '' END Y_QUARTER4

				,		CASE WHEN SE.분기 = '1' THEN SE.현지사등급 ELSE '' END GRADE1
				,		CASE WHEN SE.분기 = '2' THEN SE.현지사등급 ELSE '' END GRADE2
				,		CASE WHEN SE.분기 = '3' THEN SE.현지사등급 ELSE '' END GRADE3
				,		CASE WHEN SE.분기 = '4' THEN SE.현지사등급 ELSE '' END GRADE4

				FROM	OG_STORECLASS_EVAL				SE
						LEFT OUTER JOIN 점포마스터		DV	ON	SE.점포코드 = DV.점포코드			--지사
						LEFT OUTER JOIN 점포마스터		RG	ON	DV.직상점포코드 = RG.점포코드		--본부
						LEFT OUTER JOIN	(
										SELECT	DV.점포코드
										,		MAX(AC.점포영업유무)		AS 점포영업유무
										FROM	점포마스터				AC
												--LEFT OUTER JOIN 점포마스터		BR	ON	AC.CD_DEPT = BR.CD_DEPT
												LEFT OUTER JOIN 점포마스터		DV	ON	AC.직상점포코드 = DV.점포코드
										WHERE	1=1
										GROUP BY DV.점포코드
										)			AC	ON	DV.점포코드 = AC.점포코드
						--피도입지사
						INNER JOIN DBO.[UFN_GET_TURN_OUT_DIVISION](@본부코드, @지사코드)	SS	ON	DV.점포코드 = SS.점포코드

				WHERE	SE.년도 = @업적년도
				AND		AC.점포영업유무 = 'T'

				AND		(len(@도입지사코드)=0 OR DV.점포코드 = @도입지사코드)
				) AA
				LEFT OUTER JOIN 점포마스터	BB	ON	AA.점포코드 = BB.점포코드
		GROUP BY AA.년도, AA.CD_REGION, AA.NM_REGION, AA.점포코드, AA.점포명, BB.순서1
		ORDER BY BB.순서1
		;
	END

END

