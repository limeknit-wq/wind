-- =============================================
-- Author:		손혜진
-- Create date: 2020.12.03
-- Description:	계약데이터업로드현황
-- EXEC P_계약데이터업로드현황_조회
-- =============================================
CREATE PROCEDURE [dbo].[P_계약데이터업로드현황_조회_백업_20210406]


AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	-- DROP TABLE #보험사목록
	SELECT	CD_CODE AS 보험사코드, NM_CODE AS 보험사명,STR_RELATION2 AS 보험사구분
	INTO	#보험사목록
	FROM	SY_HRCODE (NOLOCK)
	WHERE	CL_CODE = 'IS01'
	AND		CD_CODE NOT IN ('*','ISR125')
	AND		YN_USE = 'T'

	-- 메가넷업로드현황 리스트
	SELECT	 A.보험사코드
			,A.보험사명
			,case when A.보험사구분 = 'L' then '생보' else '손보' end AS 보험사구분
			,ISNULL(MAX(B.신계약업로드일자),'') AS 신계약업로드일자
			,ISNULL(MAX(B.수금반영일자),'')	 AS 수금반영일자
			,ISNULL(MAX(B.수금업로드일자),'')   AS 수금업로드일자
			,ISNULL(MAX(B.보유반영기준월),'')   AS 보유반영기준월
			,ISNULL(MAX(B.보유업로드일자),'')   AS 보유업로드일자
			,ISNULL(MAX(B.비고),'')			 AS 비고
			,ISNULL(MAX(최종작업일),'')		 AS 최종작업일
			,case when A.보험사구분 = 'L' then '#dce6f1' else '#d8e4bc' end AS 색상
	FROM	#보험사목록 A (NOLOCK)
	LEFT OUTER JOIN
	(
				SELECT	  보험사코드
						, CONVERT(VARCHAR(20),MAX(등록일자),120)	AS 신계약업로드일자
						, CONVERT(VARCHAR(10),'')					AS 수금반영일자
						, CONVERT(VARCHAR(20),'')					AS 수금업로드일자
						, CONVERT(VARCHAR(10),'')					AS 보유반영기준월
						, CONVERT(VARCHAR(10),'')					AS 보유업로드일자
						, CONVERT(VARCHAR(200),'')					AS 비고
						, CONVERT(VARCHAR(10),MAX(등록일자),112)	AS 최종작업일
				FROM	신계약마스터_업로드 (NOLOCK)
				WHERE	접수상태 = '접수'
				GROUP BY 보험사코드
				UNION ALL
				SELECT	  보험사코드
						, CONVERT(VARCHAR(20),'')					AS 신계약업로드일자
						, CONVERT(VARCHAR(10),'')					AS 수금반영일자
						, CONVERT(VARCHAR(20),MAX(등록일자),120)	AS 수금업로드일자
						, CONVERT(VARCHAR(10),'')					AS 보유반영기준월
						, CONVERT(VARCHAR(10),'')					AS 보유업로드일자
						, CONVERT(VARCHAR(200),'')					AS 비고
						, CONVERT(VARCHAR(10),MAX(등록일자),112)	AS 최종작업일
				FROM	 계약_수금업로드 (NOLOCK)
				GROUP BY 보험사코드
				UNION ALL
				SELECT	  보험사코드
						, CONVERT(VARCHAR(20),'')	AS 신계약업로드일자
						, 수금반영일자
						, CONVERT(VARCHAR(20),'')	AS 수금업로드일자
						, 보유반영기준월
						, 보유업로드일자
						, 비고
						, 보유업로드일자	AS 최종작업일
				FROM	계약데이터업로드현황 (NOLOCK)
			) AS B
	ON		A.보험사코드 = B.보험사코드
	GROUP BY A.보험사코드,A.보험사명,A.보험사구분
	ORDER BY A.보험사구분,A.보험사명

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END


