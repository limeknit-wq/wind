-- =============================================
-- Author:		박지영
-- Create date: 2019.12.12
-- Description:	법무관리 조회

-- SELECT * FROM 사원_법무관리
-- exec P_JudicialAffairsManagementPgm_법무관리_조회 '0000000000','20000101','99991231','','0', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_JudicialAffairsManagementPgm_법무관리_조회]
	@점포코드		VARCHAR(10)		= ''
	, @시작일자		VARCHAR(8)		= ''
	, @종료일자		VARCHAR(8)		= ''
	, @사원코드		VARCHAR(10)		= ''
	, @조건			VARCHAR(10)		= ''
	, @입력조건		VARCHAR(100)	= ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	set @점포코드 = isnull(@점포코드,'0000000000')

	SELECT	A.일련번호
			, A.접수일
			, B.사업단 AS 사업단코드
			, B.사업단명 AS 사업단명
			, A.수신자
			, B.사원명 AS 수신자명
			, B.전화번호 AS 내선
			, B.휴대폰 AS 휴대폰
			, isnull(A.사건번호,'') AS 사건번호
			, isnull(A.채권자,'') AS 채권자
			, isnull(A.채무자,'') AS 채무자
			, A.내용
			, A.압류일
			, A.압류해제일
			, A.구분
			, A.발신처
			, A.금액
			, A.첨부파일
			, A.파일경로
			, A.비고
	INTO	#TMP_결과

	FROM	사원_법무관리 AS A 
	LEFT OUTER JOIN 
			사원마스터v AS B 
	ON		A.수신자 = B.사원코드 
	inner JOIN 
			F_ORG_TopDown(@점포코드) AS DT
	ON		ISNULL(B.직상점포코드,'0000000000') = DT.점포코드

	WHERE	A.접수일 BETWEEN @시작일자 AND @종료일자

	AND (	CASE WHEN ISNULL(@사원코드,'')='' THEN 'A'
			ELSE A.수신자
			END
	) LIKE (CASE WHEN ISNULL(@사원코드,'')='' THEN 'A'
			ELSE @사원코드+'%'
			END
	)
	IF		@조건 = '1'
	BEGIN
			DELETE FROM #TMP_결과 WHERE 사건번호 NOT LIKE '%'+@입력조건+'%'  
	END

	ELSE IF	@조건 = '2'
	BEGIN
			DELETE FROM #TMP_결과 WHERE 채권자 NOT LIKE '%'+@입력조건+'%'
	END

	ELSE IF	@조건 = '3'
	BEGIN
			DELETE FROM #TMP_결과 WHERE 채무자 NOT LIKE '%'+@입력조건+'%'
	END

	SELECT	  일련번호
			, 접수일
			, 사업단코드
			, 사업단명
			, 수신자
			, 수신자명
			, 내선
			, 휴대폰
			, 사건번호
			, 채권자
			, 채무자
			, 내용
			, 압류일
			, 압류해제일
			, 구분
			, 발신처
			, 금액
			, 첨부파일
			, 파일경로
			, 비고
	FROM #TMP_결과
	order by 일련번호 desc
/*
--방법2
	AND		case @조건
				WHEN '1' THEN 사건번호
				WHEN '2' THEN 채권자
				WHEN '3' THEN 채무자
				else ''
			end LIKE '%'+@입력조건+'%'
*/

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
