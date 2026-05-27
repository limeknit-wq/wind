-- =============================================
-- Author:		김정기
-- Create date: 2019.07.16
-- Description:	특별신청 조회
-- =============================================
CREATE PROCEDURE [dbo].[P_지급수수료_특별신청_조회]
	 @점포코드		VARCHAR(10)	= ''
	, @시작지급년월	VARCHAR(10)	= ''
	, @종료지급년월	VARCHAR(10)	= ''
	, @시작신청일자	VARCHAR(10)	= ''
	, @종료신청일자	VARCHAR(10)	= ''
	, @사원코드		VARCHAR(10) = ''
AS
BEGIN
	
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    SELECT	A.일련번호
			, A.지급년월
			, A.사원코드
			, B.본부명
			, B.지점명
			, B.사원명
			, B.위촉일자
			, B.해촉일자
			, B.직책명_new AS 직책명
			, A.수수료코드
			, A.수수료명
			, A.신청구분
			, A.신청금액
			, A.작업구분
			, A.마감여부
			, A.관리자코드
			, C.사원명 AS 관리자명
			, A.관리자승인일자
			, A.취소관리자코드
			, D.사원명 AS 취소관리자명
			, A.관리자취소일자
			, A.비고
			, CONVERT(VARCHAR(8),A.등록일자,112) AS 신청일자
	FROM	PAY_지급수수료_특별신청 AS A
	INNER JOIN 
			사원마스터V AS B
	ON		A.사원코드 = B.사원코드 
	INNER JOIN 
			F_ORG_TOPDOWN(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	LEFT OUTER JOIN
			사원마스터V AS C
	ON		A.관리자코드 = C.사원코드
	LEFT OUTER JOIN
			사원마스터V AS D
	ON		A.취소관리자코드 = D.사원코드
	WHERE	지급년월 BETWEEN @시작지급년월 AND @종료지급년월
	AND		CONVERT(VARCHAR(8),A.등록일자,112) BETWEEN @시작신청일자 AND @종료신청일자
	AND		A.사원코드 LIKE @사원코드 + '%'

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
