-- =============================================
-- Author:		김진영
-- Create date: 2020.05.12
-- Description:	교육과정이수현황 - 교육일정 리스트
-- EXEC P_리스크_완전판매교육대상자_조회 '0000000000','20200101','99991231',''
-- TRUNCATE TABLE 리스크_완전판매교육대상자
-- TRUNCATE TABLE 리스크_완전판매교육대상자_비매칭
-- =============================================
CREATE PROCEDURE [dbo].[P_리스크_완전판매교육대상자_백업_20210121]
@점포코드		VARCHAR(10) ='0000000000'
,@시작일자		VARCHAR(10) = ''
,@종료일자		VARCHAR(10) = ''
,@사원코드		VARCHAR(10) = ''
,@대상년도		VARCHAR(4) = ''
,@tabindex		VARCHAR(2) = ''

AS
BEGIN
	
	SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @tabindex = '0' BEGIN
		SELECT	대상년도
				, A.사원코드
				, SM.사업단명
				, SM.본부명
				, SM.지점명
				, SM.센터명
				, SM.팀명
				, SM.사원명
				, SM.재직구분명 AS 재직구분
				, A.협회고유번호
				, A.생보대상건수
				, A.손보대상건수
				, A.생보대상건수 + A.손보대상건수 AS 대상건수합계
				, A.생보불판건수
				, A.손보불판건수
				, A.생보불판건수 + A.손보불판건수 AS 불판건수합계
				, CASE WHEN A.생보대상건수 = 0 THEN 0
				  ELSE CAST(CAST(A.생보불판건수 AS FLOAT)/CAST(A.생보대상건수 AS FLOAT)*100 AS numeric(18,2))
				  END AS 생보불판율 
				, CASE WHEN A.손보대상건수 = 0 THEN 0
				  ELSE CAST(CAST(A.손보불판건수 AS FLOAT)/CAST(A.손보대상건수 AS FLOAT)*100 AS numeric(18,2))
				  END AS 손보불판율 
				, CASE WHEN A.생보대상건수+A.손보대상건수 = 0 THEN 0
				  ELSE CAST(CAST(A.생보불판건수+ A.손보불판건수 AS FLOAT)/CAST(A.생보대상건수+A.손보대상건수 AS FLOAT)*100 AS numeric(18,2))
				  END AS 불판율합계
				, A.등록사원코드
				, A.등록일자
				, A.수정사원코드
				, A.수정일자
				, 교육이수기간
				, A.교육이수일자
				, 0 AS CHK
				, A.교육이수시작일
				, A.교육이수종료일
		FROM	리스크_완전판매교육대상자 A
		INNER JOIN
				사원마스터V (nolock) SM
		ON		A.사원코드 = SM.사원코드
		INNER JOIN
				F_ORG_TopDown(@점포코드) B
		ON		SM.직상점포코드 = B.점포코드

		WHERE	CASE WHEN ISNULL(A.교육이수일자,'') ='' THEN 1 
				ELSE	A.교육이수일자
				END
				BETWEEN 
				CASE WHEN ISNULL(A.교육이수일자,'') ='' THEN 1 
				ELSE	@시작일자 
				END
				AND 
				CASE WHEN ISNULL(A.교육이수일자,'') ='' THEN 1 
				ELSE	@종료일자 
				END
		AND		A.사원코드 LIKE @사원코드 + '%'
		AND		A.대상년도 = @대상년도

		
	END --tabindex0

	IF @tabindex = '1' BEGIN
		SELECT	대상년도
				, 0 AS CHK
				, A.사원코드
				, SM.사업단명
				, SM.본부명
				, SM.지점명
				, SM.센터명
				, SM.팀명
				, SM.사원명
				, SM.재직구분명 AS 재직구분
				, A.협회고유번호
				, A.협회고유번호 AS 최초협회고유번호
				, A.생보대상건수
				, A.손보대상건수
				, A.생보대상건수 + A.손보대상건수 AS 대상건수합계
				, A.생보불판건수
				, A.손보불판건수
				, A.생보불판건수 + A.손보불판건수 AS 불판건수합계
				, CASE WHEN A.생보대상건수 = 0 THEN 0
				  ELSE CAST(CAST(A.생보불판건수 AS FLOAT)/CAST(A.생보대상건수 AS FLOAT)*100 AS numeric(18,2))
				  END AS 생보불판율 
				, CASE WHEN A.손보대상건수 = 0 THEN 0
				  ELSE CAST(CAST(A.손보불판건수 AS FLOAT)/CAST(A.손보대상건수 AS FLOAT)*100 AS numeric(18,2))
				  END AS 손보불판율 
				, CASE WHEN A.생보대상건수+A.손보대상건수 = 0 THEN 0
				  ELSE CAST(CAST(A.생보불판건수+ A.손보불판건수 AS FLOAT)/CAST(A.생보대상건수+A.손보대상건수 AS FLOAT)*100 AS numeric(18,2))
				  END AS 불판율합계
				, A.등록사원코드
				, A.등록일자
				, A.수정사원코드
				, A.수정일자
				, A.교육이수시작일
				, A.교육이수종료일
				, A.교육이수일자
				, A.교육이수기간
		FROM	리스크_완전판매교육대상자_비매칭 A

		LEFT OUTER JOIN
				사원마스터V SM
		ON		A.사원코드 = SM.사원코드
		LEFT OUTER JOIN
				F_ORG_TopDown(@점포코드) B
		ON		SM.직상점포코드 = B.점포코드
		
		WHERE	CASE WHEN ISNULL(A.교육이수일자,'') ='' THEN 1 
				ELSE	A.교육이수일자
				END
				BETWEEN 
				CASE WHEN ISNULL(A.교육이수일자,'') ='' THEN 1 
				ELSE	@시작일자 
				END
				AND 
				CASE WHEN ISNULL(A.교육이수일자,'') ='' THEN 1 
				ELSE	@종료일자 
				END
		AND		A.매칭여부 = 'N'
		AND		A.대상년도 = @대상년도


	END --tabindex1

	IF @tabindex = '2' BEGIN
		SELECT COUNT(A.사원코드) AS 대상인원
		, COUNT(CASE WHEN ISNULL(A.교육이수일자,'')<>'' THEN 1 END) AS 이수인원
		, B.점포코드
		, A.대상년도
		INTO #지점별사원집계
		FROM 리스크_완전판매교육대상자 as a
		INNER JOIN 
			사원마스터v b
		ON	a.사원코드 = b.사원코드
		WHERE 대상년도 = @대상년도
		GROUP BY b.점포코드
		,		 a.대상년도

		SELECT	대상인원
		,		이수인원
		,		대상인원 + 이수인원 AS 인원총계
		,		CASE WHEN 대상인원 = 0 THEN 0
				ELSE CAST(CAST(A.이수인원 AS FLOAT)/CAST(A.대상인원 AS FLOAT)*100 AS numeric(18,2))
				END AS 이수율 

		,		대상년도
		,		b.사업단명
		,		b.본부명
		,		b.지점명

		FROM #지점별사원집계 A
		LEFT OUTER JOIN 
			점포마스터V b
		ON	a.점포코드 = b.점포코드


	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;

END
