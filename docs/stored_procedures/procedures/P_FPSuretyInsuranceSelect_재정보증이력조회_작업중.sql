-- =============================================
-- Author:		손혜진
-- Create date: 2021.03.15
-- Description:	<Description,,>
-- EXEC P_FPSuretyInsuranceSelect_재정보증이력조회_작업중 '0000000016','202103','F','','','T',''
-- EXEC P_FPSuretyInsuranceSelect_재정보증이력조회_작업중 '0000000016','202103','T','','','F',''
-- =============================================
CREATE PROCEDURE [dbo].[P_FPSuretyInsuranceSelect_재정보증이력조회_작업중]
  @점포코드				VARCHAR(10) = ''
, @갱신대상				VARCHAR(6)  = ''
, @갱신대상사용여부		VARCHAR(2)  = ''
, @보험상태				VARCHAR(10) = '' -- 계약상태: 01(유효)/02(만료)/03(해지)
, @사원코드				VARCHAR(10) = ''
, @보증이력미존재여부	VARCHAR(2)  = ''
, @가입방식				VARCHAR(2)  = '' -- A(보증보험)/K(보험지원(정착)/B(약속어음)/C(근저당)/D(기타보증)/E(분급)/F(예치)/G(질권)/H(금전소비대차)

AS
BEGIN
	SET NOCOUNT ON;


	CREATE TABLE #재정보증이력조회(
		  일련번호				BIGINT
		, 보험계약상태			VARCHAR(20)  -- 계약상태: 01(유효)/02(만료)/03(해지)
		, 사원코드				VARCHAR(15)
		, 신청일자				VARCHAR(10)
		, 사원명				VARCHAR(100)
		, 사업단명				VARCHAR(100)
		, 본부명				VARCHAR(100)
		, 지점명				VARCHAR(100)
		, 센터명				VARCHAR(100)
		, 팀명					VARCHAR(100)
		, 직책					VARCHAR(20)
		, 생년월일				VARCHAR(10)
		, 전화번호				VARCHAR(20)
		, 재직구분명			VARCHAR(20)
		, 가입방식				VARCHAR(50)
		, 가입금액				NUMERIC(18, 0)
		, 인정금액				NUMERIC(18, 0)
		, 한도금액				NUMERIC(18, 0)
		, 증권번호				VARCHAR(50)
		, 보험시작일			VARCHAR(10)
		, 보험종료일			VARCHAR(10)
		, 계약시작일			VARCHAR(10)
		, 계약종료일			VARCHAR(10)
		, 갱신일자				VARCHAR(10)
		, 증액일자				VARCHAR(10)
		, 증액금액				NUMERIC(18, 0)
		, 감액일자				VARCHAR(10)
		, 감액금액				NUMERIC(18, 0)
		, 첨부파일경로			VARCHAR(200)
		, 첨부파일명			VARCHAR(100)
		, 연대보증인1			VARCHAR(50)
		, 연대보증인1_관계		VARCHAR(10)
		, 연대보증인1_내용		VARCHAR(10)	
		, 연대보증인2			VARCHAR(50)
		, 연대보증인2_관계		VARCHAR(10)
		, 연대보증인2_내용		VARCHAR(10)				
		, 연대보증인3			VARCHAR(50)
		, 연대보증인3_관계		VARCHAR(10)
		, 연대보증인3_내용		VARCHAR(10)
		, 적립율				NUMERIC(5, 1)
		, 보증보험_청구여부		VARCHAR(10)
		, 보증보험_청구일자		VARCHAR(10)
		, 보증보험_보상완료일	VARCHAR(10)
		, 보증보험_발생년월		VARCHAR(10)
		, 보증보험_미환수금액	NUMERIC(18, 0)
		, 비고					VARCHAR(200)
	)

	
	INSERT INTO #재정보증이력조회(
		    일련번호, 보험계약상태, 사원코드, 신청일자, 사원명, 사업단명, 본부명, 지점명, 센터명, 팀명					
		  , 직책, 생년월일, 전화번호, 재직구분명, 가입방식, 가입금액, 인정금액, 한도금액
		  , 증권번호, 보험시작일, 보험종료일, 계약시작일, 계약종료일, 갱신일자	
		  , 증액일자, 증액금액, 감액일자, 감액금액	
		  , 첨부파일경로, 첨부파일명
		  , 연대보증인1, 연대보증인1_관계, 연대보증인1_내용
		  , 연대보증인2, 연대보증인2_관계, 연대보증인2_내용
		  , 연대보증인3, 연대보증인3_관계, 연대보증인3_내용
		  , 적립율
		  , 보증보험_청구여부, 보증보험_청구일자, 보증보험_보상완료일, 보증보험_발생년월, 보증보험_미환수금액
		  , 비고	
	)
	SELECT	  A.일련번호
			, DBO.UFN_GET_NMCODE('IS87',A.보험계약상태) AS 보험계약상태
			, A.사원코드
			, A.신청일자
			, B.사원명
			, B.사업단명
			, B.본부명
			, B.지점명, B.센터명, B.팀명
			, B.직급명_new AS 직책
			, CONVERT(VARCHAR(6),LEFT(B.주민번호,6)) AS 생년월일
			, CONVERT(VARCHAR(20),B.휴대폰) AS 전화번호
			, B.재직구분명
			, DBO.UFN_GET_NMCODE('IS85',A.가입방식) AS 가입방식
			, A.가입금액
			, A.인정금액
			, A.한도금액
			, A.증권번호
			, A.보험시작일
			, A.보험종료일
			, A.계약시작일
			, A.계약종료일
			, ISNULL(A.갱신일자,'') AS 갱신일자
			, A.증액일자, A.증액금액
			, A.감액일자, A.감액금액
			, A.첨부파일경로
			, A.첨부파일명
			, A.연대보증인1
			, DBO.UFN_GET_NMCODE('IS89',A.연대보증인1_관계) AS 연대보증인1_관계
			, DBO.UFN_GET_NMCODE('IS90',A.연대보증인1_내용) AS 연대보증인1_내용

			, A.연대보증인2
			, DBO.UFN_GET_NMCODE('IS89',A.연대보증인2_관계) AS 연대보증인2_관계
			, DBO.UFN_GET_NMCODE('IS90',A.연대보증인2_내용) AS 연대보증인2_내용

			, A.연대보증인3
			, DBO.UFN_GET_NMCODE('IS89',A.연대보증인3_관계) AS 연대보증인3_관계
			, DBO.UFN_GET_NMCODE('IS90',A.연대보증인3_내용) AS 연대보증인3_내용

			, A.적립율
			, A.보증보험_청구여부
			, A.보증보험_청구일자
			, A.보증보험_보상완료일
			, A.보증보험_발생년월
			, A.보증보험_미환수금액
			, A.비고
	FROM	사원_재정보증 AS A WITH (NOLOCK)
	INNER JOIN 
			사원마스터V B (NOLOCK)
	ON		B.사원코드 = A.사원코드
	INNER JOIN 
			F_ORG_TopDown(@점포코드) OG 
	ON		B.직상점포코드 = OG.점포코드  
	WHERE	A.사원코드 LIKE @사원코드 + '%'
	AND		A.가입방식 LIKE @가입방식 + '%'
	AND		ISNULL(A.보험계약상태,'') LIKE ISNULL(@보험상태,'') + '%'
	AND		(case when  a.가입방식 in ('A','K') then a.심사상태 else 'S03' end) in ('S03','S05')
	AND		CASE WHEN @갱신대상사용여부 = 'T' THEN LEFT(a.계약종료일,6) ELSE '1' END 
	=		CASE WHEN @갱신대상사용여부 = 'T' THEN @갱신대상 ELSE '1' END	
	AND		ISNULL(A.가입구분,'') NOT IN ('S05','S06') -- 증액감액 안보이게

	IF @보증이력미존재여부 = 'T'
	BEGIN
		INSERT INTO #재정보증이력조회(
		    일련번호, 보험계약상태, 사원코드, 신청일자, 사원명, 사업단명, 본부명, 지점명, 센터명, 팀명					
		  , 직책, 생년월일, 전화번호, 재직구분명, 가입방식, 가입금액, 인정금액, 한도금액
		  , 증권번호, 보험시작일, 보험종료일, 계약시작일, 계약종료일, 갱신일자	
		  , 증액일자, 증액금액, 감액일자, 감액금액	
		  , 첨부파일경로, 첨부파일명
		  , 연대보증인1, 연대보증인1_관계, 연대보증인1_내용
		  , 연대보증인2, 연대보증인2_관계, 연대보증인2_내용
		  , 연대보증인3, 연대보증인3_관계, 연대보증인3_내용
		  , 적립율
		  , 보증보험_청구여부, 보증보험_청구일자, 보증보험_보상완료일, 보증보험_발생년월, 보증보험_미환수금액
		  , 비고	
		)
		SELECT	0 AS 일련번호
			  , '' AS 보험계약상태
			  , A.사원코드
			  , '' AS 신청일자
			  , A.사원명
			  , A.사업단명, A.본부명, A.지점명, A.센터명, A.팀명					
			  , A.직책
			  , LEFT(A.주민번호,6) AS 생년월일
			  , A.휴대폰 AS 전화번호
			  , A.재직구분명
			  , '' AS 가입방식
			  , 0 AS 가입금액
			  , 0 AS 인정금액
			  , 0 AS 한도금액
			  , '' AS 증권번호
			  , '' AS 보험시작일
			  , '' AS 보험종료일
			  , '' AS 계약시작일
			  , '' AS 계약종료일
			  , '' AS 갱신일자	
			  , '' AS 증액일자
			  , 0 AS 증액금액
			  , '' AS 감액일자
			  , 0 AS 감액금액	
			  , '' AS 첨부파일경로
			  , '' AS 첨부파일명
			  , '' AS 연대보증인1
			  , '' AS 연대보증인1_관계
			  , '' AS 연대보증인1_내용
			  , '' AS 연대보증인2
			  , '' AS 연대보증인2_관계
			  , '' AS 연대보증인2_내용
			  , '' AS 연대보증인3
			  , '' AS 연대보증인3_관계
			  , '' AS 연대보증인3_내용
			  , 0 AS 적립율
			  , '' AS 보증보험_청구여부
			  , '' AS 보증보험_청구일자
			  , '' AS 보증보험_보상완료일
			  , '' AS 보증보험_발생년월
			  , 0 AS 보증보험_미환수금액
			  , '보증이력없음' AS 비고	
		FROM	사원마스터V A
		INNER JOIN 
				F_ORG_TopDown(@점포코드) OG 
		ON		A.직상점포코드 = OG.점포코드  
		WHERE	NOT EXISTS (SELECT 'X' FROM #재정보증이력조회 WHERE 사원코드 = A.사원코드)
		AND		A.사원코드 LIKE @사원코드+'%'
		AND		A.재직구분명 IN ('재직','위촉')
	END

	SELECT	*
	FROM	#재정보증이력조회
	ORDER BY 사원명

END

