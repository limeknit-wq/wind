-- =============================================
-- Author:		김진영
-- Create date: 2020 / 04 / 03
-- Description:	<Description,,>
/*
SELECT * FROM 사원_재정보증
exec P_FPSuretyInsurance_fp입보조회 '1', '' ,'0000000000','','20200401','20200408','','201902'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_FPSuretyInsurance_재정보증조회]
	@구분					VARCHAR(2)
,	@사원코드				VARCHAR(10)
,	@점포코드				VARCHAR(10)
,	@심사상태				VARCHAR(2)
,	@신청시작일자			VARCHAR(8)
,	@신청종료일자			VARCHAR(8)
,	@보험상태				VARCHAR(10)
,	@청구기준년월			VARCHAR(6)
,	@가입방식				VARCHAR(2)
,	@갱신대상				VARCHAR(6)
,	@갱신대상사용여부		VARCHAR(2)
AS
BEGIN
	SET NOCOUNT ON;

	IF CONVERT(VARCHAR(1),@구분) = '0'
	BEGIN

--
		SELECT	A.일련번호
		,		A.사원코드
		,		A.보험계약상태 AS 계약상태
		,		A.신청일자
		,		B.사원명
		,		B.사업단명
		,		B.본부명
		,		B.지점명
		,		B.센터명, B.팀명
		,		B.직급명_new AS 직책
		,		B.재직구분명
		,		LEFT(B.주민번호,6) AS 생년월일
		,		B.휴대폰 AS 전화번호
	
		,		A.보험계약상태
		,		A.가입방식
		,		A.가입금액
		,		A.증권번호
		,		A.보험시작일, A.보험종료일
		,		A.계약시작일, A.계약종료일
		,		ISNULL(A.갱신일자,'') AS 갱신일자
		,		A.적립율
		,		A.인정금액
		,		A.가입구분
		,		A.가입가능여부
		,		A.청약일
		,		A.신용조회동의여부
		,		A.사유
		,		A.한도금액
		,		A.유효보증금액
		,		A.가능금액
		,		A.보험료
		,		A.심사상태
		,		A.연대보증인1, A.연대보증인1_관계, A.연대보증인1_내용
		,		A.연대보증인2, A.연대보증인2_관계, A.연대보증인2_내용
		,		A.연대보증인3, A.연대보증인3_관계, A.연대보증인3_내용
		,		A.첨부파일경로
		,		A.첨부파일명
		,		A.비고
		,		A.보증보험_청구여부
		,		A.보증보험_청구일자
		,		A.보증보험_발생년월
		,		A.보증보험_미환수금액
		,		A.보증보험_보상완료일
		,		A.보증보험_청구금액
--		,		LEFT(D.최초일자,6) AS 보증보험_발생년월
--		,		LEFT(D.최종일자,6) AS 최종년월
--		,		ISNULL(D.최종금액,0) AS 보증보험_미환수금액
		FROM	사원_재정보증 AS A WITH (NOLOCK)
		INNER JOIN 
				사원마스터V B (nolock)
		ON		B.사원코드 = A.사원코드
		INNER JOIN 
				F_ORG_TOPDOWN(@점포코드) OG 
		ON		B.직상점포코드 = OG.점포코드  
		left outer JOIN 
				SY_HRCODE C (nolock)
		ON		C.CL_CODE = 'IS85' 
		AND		C.CD_CODE = A.가입방식
		WHERE A.사원코드 LIKE @사원코드 + '%'
		--AND	A.신청일자 BETWEEN @신청시작일자 AND @신청종료일자
		AND A.가입방식 LIKE @가입방식 + '%'
		AND isnull(C.STR_RELATION4,'') <> '서울보증'
		AND ISNULL(A.보험계약상태,'') LIKE ISNULL(@보험상태,'') + '%'
		AND CASE WHEN @갱신대상사용여부 = 'T' THEN LEFT(a.계약종료일,6) ELSE '1' END 
		= CASE WHEN @갱신대상사용여부 = 'T' THEN @갱신대상 ELSE '1' END
	END -- 탭1

	

	IF CONVERT(VARCHAR(1),@구분) = '1' -- 보증청구
	BEGIN
		SELECT	A.사원코드
		,		A.일련번호
		,		B.사업단명, B.본부명, B.지점명, B.사원명
		,		B.휴대폰1 + '-' + B.휴대폰2+'-'+B.휴대폰3 as 전화번호
		,		B.재직구분명 AS 재직상태
		,		B.직급명_new AS 직책
		,		LEFT(B.주민번호,6) AS 생년월일

		,		A.가입방식
		,		A.가입금액
		,		A.증권번호
		,		A.보험시작일
		,		A.보험종료일
		,		A.계약시작일
		,		A.계약종료일
		,		A.보증보험_청구여부
		,		A.보증보험_청구일자
		,		A.보증보험_발생년월
		,		A.보증보험_미환수금액
		,		A.보증보험_보상완료일
		,		A.보증보험_청구금액
		,		A.보증보험_지급금액
		,		A.비고
		
		FROM 사원_재정보증 AS A WITH (NOLOCK)
		INNER JOIN SY_HRCODE C (nolock) ON C.CL_CODE = 'IS85' AND C.CD_CODE = A.가입방식
		INNER JOIN 사원마스터V B WITH (NOLOCK) ON B.사원코드 = A.사원코드
		INNER JOIN F_ORG_TOPDOWN(@점포코드) OG ON B.직상점포코드 = OG.점포코드  
		WHERE A.보증보험_청구여부 = '1'
		AND isnull(C.STR_RELATION4,'') <> '서울보증'
		AND CASE WHEN @갱신대상사용여부 = 'T' THEN LEFT(a.계약종료일,6) ELSE '1' END 
		= CASE WHEN @갱신대상사용여부 = 'T' THEN @갱신대상 ELSE '1' END
	END -- 탭2
END
