-- =============================================
-- Author:		김정기
-- Create date: 2019.01.25
-- Description:	계약해지통보관리

-- exec P_ContCancelNoticeMag_조회 '0000000001','','','최저업적대상자','201902','','01'
-- exec P_ContCancelNoticeMag_조회 '0000000001','','','최저업적대상자','201902','','02'
-- exec P_ContCancelNoticeMag_조회 '0000000001','','15','','수기등록','201902','01'
-- =============================================
CREATE PROCEDURE [dbo].[P_ContCancelNoticeMag_조회]
	 @점포코드		VARCHAR(10)	= ''
	, @승인상태구분 VARCHAR(10)	= ''
	, @사원코드		VARCHAR(10) = ''
	, @등록구분		VARCHAR(20) = ''
	, @기준년월		VARCHAR(6) = ''
	, @발행여부		VARCHAR(1) = ''

	, @차월			VARCHAR(2)	= ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	SET @차월 = CASE WHEN @차월 = '01' THEN 13 
					 WHEN @차월 = '02' THEN 14				
		        ELSE '' END


	SELECT	'' AS No
			,'' AS 선택
			--대상자 정보
			, A.사원코드							
			, B.사원명
			, B.본부명
			, B.지점명
			, B.주민번호
			, B.위촉일자
			, B.권한명 AS 직책명
			--멘토정보
			, B.Mentor사번
			, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = B.Mentor사번) AS Mentor성명
			--MP정보
			, B.MP사번
			, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = B.MP사번) AS MP성명
			, A.기준년월
			, A.해촉예정일
			, A.소명일
			, A.해지통보사유
			, A.상태
			, A.등록구분
			, A.승인사원코드
			, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = A.승인사원코드) AS 승인사원명
			, A.해지승인일자
			, A.발행여부
			, A.발행일자
			, A.발행자_사원코드
			, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = A.발행자_사원코드) AS 발행자_사원명
			, A.인사반영여부
			, '' AS 발신자_우편번호
			, '' AS 발신자_주소
			, B.현주소우편번호 AS 수신자_우편번호
			, B.현주소1+ ' ' +B.현주소2 AS 수신자_주소
			, B.위촉차월수
	INTO	#사원_계약해지통보
	FROM	사원_계약해지통보 AS A (NOLOCK)
	INNER JOIN 
			사원마스터v AS B (NOLOCK) 
	ON		A.사원코드 = B.사원코드 
	INNER JOIN 
			F_ORG_TopDown(@점포코드) AS DT
	ON		B.직상점포코드  = DT.점포코드 
	WHERE	A.기준년월		= @기준년월
	AND		A.사원코드		LIKE @사원코드	+ '%'
	AND		A.상태			LIKE @승인상태구분 + '%'
	AND		A.등록구분		= @등록구분
	AND		A.발행여부		LIKE @발행여부 + '%'
	ORDER BY 순서3
	
	
	IF @차월 = 13 --위촉차월 13개월 이하
	BEGIN
		SELECT	*
		FROM	#사원_계약해지통보
		WHERE	위촉차월수 <= @차월

	END ELSE IF @차월 = 14 --위촉차월 13개월 초과
	BEGIN

		SELECT	*
		FROM	#사원_계약해지통보
		WHERE		위촉차월수	>= @차월

	END ELSE -- 위촉차월 전체
	BEGIN

		SELECT	*
		FROM	#사원_계약해지통보

	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END