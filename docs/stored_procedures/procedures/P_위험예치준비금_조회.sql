-- =============================================
-- Author:		손혜진
-- Create date: 2021.06.17
-- Description:	위험예치준비금 조회
-- EXEC P_위험예치준비금_조회 'E','0000000003','','','','','202104',''
-- EXEC P_위험예치준비금_조회 'DT','0000000003','','','','','','M010225'
-- EXEC P_위험예치준비금_조회 'A','0000000003','','','','','202104',''
-- =============================================
CREATE PROCEDURE [dbo].[P_위험예치준비금_조회]
@조회구분		VARCHAR(10) = '' -- E(TAB1: 사원별 적립내역),DT(TAB1: 상세내역),A(TAB2: 전체내역)
,@사업단코드	VARCHAR(10) = ''
,@본부코드		VARCHAR(10) = ''
,@지점코드		VARCHAR(10) = ''
,@센터코드		VARCHAR(10) = ''
,@팀코드		VARCHAR(10) = ''
,@시작년월		VARCHAR(10) = ''
,@종료년월		VARCHAR(10) = ''
,@사원코드		VARCHAR(10) = ''

AS
BEGIN

	SET NOCOUNT ON;

	-- TAB1: 사원별 적립내역
	IF @조회구분 = 'E'
	BEGIN
		SELECT	A.사원코드,B.사원명,B.재직구분명,B.사업단명,B.본부명,B.지점명,B.센터명,B.팀명,A.누적적립액,A.누적이자액
		FROM	위험예치준비금 A (NOLOCK)
		INNER JOIN
				사원마스터V B (NOLOCK)
		ON		A.사원코드 = B.사원코드
		WHERE	A.본부코드 = @사업단코드
		AND		A.업적년월 = @종료년월
		AND		A.사원코드 LIKE @사원코드 +'%'
		AND		B.본부 LIKE @본부코드 +'%'
		AND		B.지점 LIKE @지점코드 +'%'
		AND		B.센터 LIKE @센터코드 +'%'
		AND		B.팀 LIKE @팀코드 +'%'
		
		ORDER BY A.사원코드
		
		RETURN;
	END

	-- TAB1: 상세내역
	IF @조회구분 = 'DT'
	BEGIN
		SELECT	  업적년월
				, 본부코드
				, 사원코드
				, 회차
				, 지급구분
				, 세전지급총액
				, 적립율
				, 당월적립액
				, 누적적립액
				, 이자액
				, 누적이자액
				, 이자과세
				, 예상세후수령액
				, 지급율
				, 지급액
				, CONVERT(VARCHAR(10),등록일자,112) AS 등록일자
				, 비고
		FROM	위험예치준비금 A (NOLOCK)
		WHERE	A.사원코드 = @사원코드
		ORDER BY A.회차
		RETURN;
	END

	-- TAB2: 전체내역
	IF @조회구분 = 'A'
	BEGIN
		SELECT	  A.사원코드,B.사원명,B.재직구분명,B.사업단명,B.본부명,B.지점명,B.센터명,B.팀명
				, A.회차
				, A.지급구분
				, A.세전지급총액
				, A.적립율
				, A.당월적립액
				, A.누적적립액
				, A.이자액
				, A.누적이자액
				, A.이자과세
				, A.예상세후수령액
				, A.지급액
				, A.지급율
				, A.비고
				, CONVERT(VARCHAR(10),A.등록일자,112) AS 등록일자
				, A.업적년월
				, A.본부코드
		FROM	위험예치준비금 A (NOLOCK)
		INNER JOIN
				사원마스터V B (NOLOCK)
		ON		A.사원코드 = B.사원코드
		WHERE	A.본부코드 = @사업단코드
		AND		A.업적년월 BETWEEN @시작년월 AND @종료년월
		AND		A.사원코드 LIKE @사원코드 +'%'
		AND		B.본부 LIKE @본부코드 +'%'
		AND		B.지점 LIKE @지점코드 +'%'
		AND		B.센터 LIKE @센터코드 +'%'
		AND		B.팀 LIKE @팀코드 +'%'
		ORDER BY A.사원코드,A.회차
		
		RETURN;
	END


END
