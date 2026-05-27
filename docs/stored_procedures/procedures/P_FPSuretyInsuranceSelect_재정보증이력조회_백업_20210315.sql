-- =============================================
-- Author:		김진영
-- Create date: 2020 / 04 / 03
-- Description:	<Description,,>
/*
SELECT * FROM 사원_재정보증
--TRUNCATE TABLE 사원_재정보증
exec P_FPSuretyInsuranceSelect_재정보증이력조회 '' ,'0000000000','','20200401','20200408','','201902','','','F','F','T'
exec P_FPSuretyInsuranceSelect_재정보증이력조회 '' ,'0000000000','','20200401','20200408','','201902','','','F','F','F'
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_FPSuretyInsuranceSelect_재정보증이력조회_백업_20210315]
	@사원코드				VARCHAR(10)
,	@점포코드				VARCHAR(10)
,	@심사상태				VARCHAR(2)
,	@신청시작일자			VARCHAR(8)
,	@신청종료일자			VARCHAR(8)
,	@보험상태				VARCHAR(10)
,	@청구기준년월			VARCHAR(6)
,	@갱신대상				VARCHAR(6)
,	@가입방식				VARCHAR(2)
,	@갱신대상사용여부		VARCHAR(2)
,	@보증이력미존재여부		VARCHAR(2)
,	@CSV구분				VARCHAR(2)
,	@보증인					VARCHAR(100)
,	@보증인검색사용			VARCHAR(2)
AS
BEGIN
	SET NOCOUNT ON;

	IF @CSV구분 = 'F'
	BEGIN
		IF ISNULL(@보증이력미존재여부,'') <> 'T'
		BEGIN
			SELECT	A.일련번호
			,		A.사원코드
			,		A.신청일자
			,		B.사원명
			,		B.사업단명
			,		B.본부명
			,		B.지점명, B.센터명, B.팀명
			,		B.직급명_new AS 직책
			,		LEFT(B.주민번호,6) AS 생년월일
			,		B.휴대폰 AS 전화번호
			,		B.재직구분명

			,		A.가입방식
			,		A.가입금액
			,		A.인정금액
			,		A.한도금액
			,		A.증권번호
			,		A.보험시작일
			,		A.보험종료일
			,		A.계약시작일
			,		A.계약종료일
			,		ISNULL(A.갱신일자,'') AS 갱신일자
			,		A.증액일자, A.증액금액
			,		A.감액일자, A.감액금액
			,		A.첨부파일경로
			,		A.첨부파일명
			,		A.연대보증인1
			,		A.연대보증인1_관계
			,		A.연대보증인1_내용
			,		A.연대보증인2
			,		A.연대보증인2_관계
			,		A.연대보증인2_내용
			,		A.연대보증인3
			,		A.연대보증인3_관계
			,		A.연대보증인3_내용
			,		A.적립율
			,		A.보증보험_청구여부
			,		A.보증보험_청구일자
			,		A.보증보험_보상완료일
			,		A.보증보험_발생년월
			,		A.보증보험_미환수금액
			,		A.비고
			,		A.보험계약상태
			FROM 사원_재정보증 AS A WITH (NOLOCK)

			INNER JOIN 사원마스터V B ON B.사원코드 = A.사원코드
			INNER JOIN F_ORG_TOPDOWN(@점포코드) OG ON B.직상점포코드 = OG.점포코드  
			

			WHERE A.사원코드 LIKE @사원코드 + '%'
			AND A.가입방식 LIKE @가입방식 + '%'
			AND ISNULL(A.보험계약상태,'') LIKE ISNULL(@보험상태,'') + '%'
			AND (case when  a.가입방식 in ('A','K') then a.심사상태 else 'S03' end) in ('S03' , 'S05')
			AND CASE WHEN @갱신대상사용여부 = 'T' THEN LEFT(a.계약종료일,6) ELSE '1' END 
			= CASE WHEN @갱신대상사용여부 = 'T' THEN @갱신대상 ELSE '1' END	
	
			AND ISNULL(A.가입구분,'') <> 'S05' AND ISNULL(A.가입구분,'')  <> 'S06' --증액감액 안보이게
		--	AND (
		--	(CASE WHEN @보증인검색사용 = 'T' THEN 연대보증인1 ELSE '1' END 
		--	LIKE CASE WHEN @보증인검색사용 = 'T' THEN @보증인 + '%' ELSE '1' END)
		--	OR (CASE WHEN @보증인검색사용 = 'T' THEN 연대보증인2 ELSE '1' END 
		--	LIKE CASE WHEN @보증인검색사용 = 'T' THEN @보증인 + '%' ELSE '1' END)
		--	OR (CASE WHEN @보증인검색사용 = 'T' THEN 연대보증인3 ELSE '1' END 
		--	LIKE CASE WHEN @보증인검색사용 = 'T' THEN @보증인 + '%' ELSE '1' END)
		--	OR (CASE WHEN @보증인검색사용 = 'T' THEN 연대보증인1_관계 ELSE '1' END 
		--	LIKE CASE WHEN @보증인검색사용 = 'T' THEN @보증인 + '%' ELSE '1' END)
		--	OR (CASE WHEN @보증인검색사용 = 'T' THEN 연대보증인2_관계 ELSE '1' END 
		--	LIKE CASE WHEN @보증인검색사용 = 'T' THEN @보증인 + '%' ELSE '1' END)
		--	OR (CASE WHEN @보증인검색사용 = 'T' THEN 연대보증인3_관계 ELSE '1' END 
		--	LIKE CASE WHEN @보증인검색사용 = 'T' THEN @보증인 + '%' ELSE '1' END)
		--	OR (CASE WHEN @보증인검색사용 = 'T' THEN 연대보증인1_내용 ELSE '1' END 
		--	LIKE CASE WHEN @보증인검색사용 = 'T' THEN @보증인 + '%' ELSE '1' END)
		--	OR (CASE WHEN @보증인검색사용 = 'T' THEN 연대보증인2_내용 ELSE '1' END 
		--	LIKE CASE WHEN @보증인검색사용 = 'T' THEN @보증인 + '%' ELSE '1' END)
		--	OR (CASE WHEN @보증인검색사용 = 'T' THEN 연대보증인3_내용 ELSE '1' END 
		--	LIKE CASE WHEN @보증인검색사용 = 'T' THEN @보증인 + '%' ELSE '1' END)
		--	)
		END


		IF @보증이력미존재여부 = 'T'
		BEGIN
			SELECT	A.일련번호
			,		B.사원코드
			,		A.신청일자
			,		B.사원명
			,		B.사업단명
			,		B.본부명
			,		B.지점명, B.센터명, B.팀명
			,		B.직급명_new AS 직책
			,		LEFT(B.주민번호,6) AS 생년월일
			,		B.휴대폰 AS 전화번호
			,		B.재직구분명

			,		A.가입방식
			,		A.가입금액
			,		A.인정금액
			,		A.한도금액
			,		A.증권번호
			,		A.보험시작일
			,		A.보험종료일
			,		A.계약시작일
			,		A.계약종료일
			,		ISNULL(A.갱신일자,'') AS 갱신일자
			,		A.증액일자, A.증액금액
			,		A.감액일자, A.감액금액
			,		A.첨부파일경로
			,		A.첨부파일명
			,		A.연대보증인1
			,		A.연대보증인1_관계
			,		A.연대보증인1_내용
			,		A.연대보증인2
			,		A.연대보증인2_관계
			,		A.연대보증인2_내용
			,		A.연대보증인3
			,		A.연대보증인3_관계
			,		A.연대보증인3_내용
			,		A.적립율
			,		A.보증보험_청구여부
			,		A.보증보험_청구일자
			,		A.보증보험_보상완료일
			,		A.보증보험_발생년월
			,		A.보증보험_미환수금액
			,		A.비고
			,		A.보험계약상태
			FROM 사원마스터V AS B WITH (NOLOCK)

			LEFT OUTER JOIN 사원_재정보증 A ON B.사원코드 = A.사원코드
			INNER JOIN F_ORG_TOPDOWN(@점포코드) OG ON B.직상점포코드 = OG.점포코드  

			WHERE B.사원코드 LIKE @사원코드 + '%'
			--AND	A.계약시작일 BETWEEN @신청시작일자 AND @신청종료일자
			AND ISNULL(A.가입방식,'') LIKE @가입방식 + '%'
			AND ISNULL(A.보험계약상태,'') LIKE ISNULL(@보험상태,'') + '%'
			AND (case when  a.가입방식 in ('A','K') then a.심사상태 else 'S03' end) in ('S03' , 'S05')
		--	AND a.심사상태 <> 'S01'
		--	AND (case when isdate(a.계약종료일) = 1 then datediff(mm,convert(varchar(8),getdate(),112),a.계약종료일) else -9999 end) = @갱신대상 --만기차월
			AND CASE WHEN @갱신대상사용여부 = 'T' THEN LEFT(a.계약종료일,6) ELSE '1' END 
			= CASE WHEN @갱신대상사용여부 = 'T' THEN @갱신대상 ELSE '1' END	
	
			AND ISNULL(A.가입구분,'') <> 'S05' AND ISNULL(A.가입구분,'')  <> 'S06' --증액감액 안보이게
		END

	END -- 일반조회
	
	IF @CSV구분 = 'T'
	BEGIN
		IF ISNULL(@보증이력미존재여부,'') <> 'T'
		BEGIN
			SELECT	A.일련번호
			,		CD_상태.NM_CODE AS 보험계약상태
			,		A.사원코드
			,		A.신청일자
			,		B.사원명
			,		B.사업단명
			,		B.본부명
			,		B.지점명, B.센터명, B.팀명
			,		B.직급명_new AS 직책
			,		CONVERT(VARCHAR(6),LEFT(B.주민번호,6)) AS 생년월일
			,		CONVERT(VARCHAR(20),B.휴대폰) AS 전화번호
			,		B.재직구분명

			,		CD.NM_CODE AS 가입방식
			,		A.가입금액
			,		A.인정금액
			,		A.한도금액
			,		A.증권번호
			,		A.보험시작일
			,		A.보험종료일
			,		A.계약시작일
			,		A.계약종료일
			,		ISNULL(A.갱신일자,'') AS 갱신일자
			,		A.증액일자, A.증액금액
			,		A.감액일자, A.감액금액
			,		A.첨부파일경로
			,		A.첨부파일명
			,		A.연대보증인1
		--	,		A.연대보증인1_관계
			,		CD_관계1.NM_CODE AS 연대보증인1_관계
			,		CD_내용1.NM_CODE AS 연대보증인1_내용
		--	,		A.연대보증인1_내용
			,		A.연대보증인2
		--	,		A.연대보증인2_관계
			,		CD_관계2.NM_CODE AS 연대보증인2_관계
			,		CD_내용2.NM_CODE AS 연대보증인2_내용
		--	,		A.연대보증인2_내용
			,		A.연대보증인3
	--		,		A.연대보증인3_관계
			,		CD_관계3.NM_CODE AS 연대보증인3_관계
			,		CD_내용3.NM_CODE AS 연대보증인3_내용
		--	,		A.연대보증인3_내용
			,		A.적립율
			,		A.보증보험_청구여부
			,		A.보증보험_청구일자
			,		A.보증보험_보상완료일
			,		A.보증보험_발생년월
			,		A.보증보험_미환수금액
			,		A.비고
			FROM 사원_재정보증 AS A WITH (NOLOCK)

			INNER JOIN 사원마스터V B ON B.사원코드 = A.사원코드
			INNER JOIN F_ORG_TOPDOWN(@점포코드) OG ON B.직상점포코드 = OG.점포코드  
			LEFT OUTER JOIN 
				SY_HRCODE CD (NOLOCK)
			ON	CD.CL_CODE = 'IS85'
			AND CD.CD_CODE = A.가입방식
			
			LEFT OUTER JOIN 
				SY_HRCODE CD_관계1 (NOLOCK)
			ON	CD_관계1.CL_CODE = 'IS89' -- 관계
			AND CD_관계1.CD_CODE = A.연대보증인1_관계

			LEFT OUTER JOIN 
				SY_HRCODE CD_관계2 (NOLOCK)
			ON	CD_관계2.CL_CODE = 'IS89' -- 관계
			AND CD_관계2.CD_CODE = A.연대보증인2_관계

			LEFT OUTER JOIN 
				SY_HRCODE CD_관계3 (NOLOCK)
			ON	CD_관계3.CL_CODE = 'IS89' -- 관계
			AND CD_관계3.CD_CODE = A.연대보증인3_관계

			LEFT OUTER JOIN 
				SY_HRCODE CD_내용1 (NOLOCK)
			ON	CD_내용1.CL_CODE = 'IS90' -- 내용
			AND CD_내용1.CD_CODE = A.연대보증인1_내용

			LEFT OUTER JOIN 
				SY_HRCODE CD_내용2 (NOLOCK)
			ON	CD_내용2.CL_CODE = 'IS90' -- 내용
			AND CD_내용2.CD_CODE = A.연대보증인2_내용

			LEFT OUTER JOIN 
				SY_HRCODE CD_내용3 (NOLOCK)
			ON	CD_내용3.CL_CODE = 'IS90' -- 내용
			AND CD_내용3.CD_CODE = A.연대보증인3_내용

			LEFT OUTER JOIN 
				SY_HRCODE CD_상태 (NOLOCK)
			ON	CD_상태.CL_CODE = 'IS87' -- 내용
			AND CD_상태.CD_CODE = A.보험계약상태
			
			WHERE A.사원코드 LIKE @사원코드 + '%'
			AND A.가입방식 LIKE @가입방식 + '%'
			AND ISNULL(A.보험계약상태,'') LIKE ISNULL(@보험상태,'') + '%'
			AND (case when  a.가입방식 in ('A','K') then a.심사상태 else 'S03' end) in ('S03' , 'S05')
			AND CASE WHEN @갱신대상사용여부 = 'T' THEN LEFT(a.계약종료일,6) ELSE '1' END 
			= CASE WHEN @갱신대상사용여부 = 'T' THEN @갱신대상 ELSE '1' END	
	
			AND ISNULL(A.가입구분,'') <> 'S05' AND ISNULL(A.가입구분,'')  <> 'S06' --증액감액 안보이게
		END


		IF @보증이력미존재여부 = 'T'
		BEGIN
			SELECT	A.일련번호
			,		CD_상태.NM_CODE AS 보험계약상태
			,		A.사원코드
			,		A.신청일자
			,		B.사원명
			,		B.사업단명
			,		B.본부명
			,		B.지점명, B.센터명, B.팀명
			,		B.직급명_new AS 직책
			,		CONVERT(VARCHAR(6),LEFT(B.주민번호,6)) AS 생년월일
			,		CONVERT(VARCHAR(20),B.휴대폰) AS 전화번호
			,		B.재직구분명

			,		CD.NM_CODE AS 가입방식
			,		A.가입금액
			,		A.인정금액
			,		A.한도금액
			,		A.증권번호
			,		A.보험시작일
			,		A.보험종료일
			,		A.계약시작일
			,		A.계약종료일
			,		ISNULL(A.갱신일자,'') AS 갱신일자
			,		A.증액일자, A.증액금액
			,		A.감액일자, A.감액금액
			,		A.첨부파일경로
			,		A.첨부파일명
			,		A.연대보증인1
		--	,		A.연대보증인1_관계
			,		CD_관계1.NM_CODE AS 연대보증인1_관계
			,		CD_내용1.NM_CODE AS 연대보증인1_내용
		--	,		A.연대보증인1_내용
			,		A.연대보증인2
		--	,		A.연대보증인2_관계
			,		CD_관계2.NM_CODE AS 연대보증인2_관계
			,		CD_내용2.NM_CODE AS 연대보증인2_내용
		--	,		A.연대보증인2_내용
			,		A.연대보증인3
	--		,		A.연대보증인3_관계
			,		CD_관계3.NM_CODE AS 연대보증인3_관계
			,		CD_내용3.NM_CODE AS 연대보증인3_내용
		--	,		A.연대보증인3_내용
			,		A.적립율
			,		A.보증보험_청구여부
			,		A.보증보험_청구일자
			,		A.보증보험_보상완료일
			,		A.보증보험_발생년월
			,		A.보증보험_미환수금액
			,		A.비고
			FROM 사원마스터V AS B WITH (NOLOCK)

			LEFT OUTER JOIN 사원_재정보증 A ON B.사원코드 = A.사원코드
			INNER JOIN F_ORG_TOPDOWN(@점포코드) OG ON B.직상점포코드 = OG.점포코드  
			INNER JOIN 
				SY_HRCODE CD (NOLOCK)
			ON	CD.CL_CODE = 'IS85'
			AND CD.CD_CODE = A.가입방식
			
			LEFT OUTER JOIN 
				SY_HRCODE CD_관계1 (NOLOCK)
			ON	CD_관계1.CL_CODE = 'IS89' -- 관계
			AND CD_관계1.CD_CODE = A.연대보증인1_관계

			LEFT OUTER JOIN 
				SY_HRCODE CD_관계2 (NOLOCK)
			ON	CD_관계2.CL_CODE = 'IS89' -- 관계
			AND CD_관계2.CD_CODE = A.연대보증인2_관계

			LEFT OUTER JOIN 
				SY_HRCODE CD_관계3 (NOLOCK)
			ON	CD_관계3.CL_CODE = 'IS89' -- 관계
			AND CD_관계3.CD_CODE = A.연대보증인3_관계

			LEFT OUTER JOIN 
				SY_HRCODE CD_내용1 (NOLOCK)
			ON	CD_내용1.CL_CODE = 'IS90' -- 내용
			AND CD_내용1.CD_CODE = A.연대보증인1_내용

			LEFT OUTER JOIN 
				SY_HRCODE CD_내용2 (NOLOCK)
			ON	CD_내용2.CL_CODE = 'IS90' -- 내용
			AND CD_내용2.CD_CODE = A.연대보증인2_내용

			LEFT OUTER JOIN 
				SY_HRCODE CD_내용3 (NOLOCK)
			ON	CD_내용3.CL_CODE = 'IS90' -- 내용
			AND CD_내용3.CD_CODE = A.연대보증인3_내용

			
			LEFT OUTER JOIN 
				SY_HRCODE CD_상태 (NOLOCK)
			ON	CD_상태.CL_CODE = 'IS87' -- 내용
			AND CD_상태.CD_CODE = A.보험계약상태

			WHERE B.사원코드 LIKE @사원코드 + '%'
			--AND	A.계약시작일 BETWEEN @신청시작일자 AND @신청종료일자
			AND ISNULL(A.가입방식,'') LIKE @가입방식 + '%'
			AND ISNULL(A.보험계약상태,'') LIKE ISNULL(@보험상태,'') + '%'
			AND (case when  a.가입방식 in ('A','K') then a.심사상태 else 'S03' end) in ('S03' , 'S05')
		--	AND a.심사상태 <> 'S01'
		--	AND (case when isdate(a.계약종료일) = 1 then datediff(mm,convert(varchar(8),getdate(),112),a.계약종료일) else -9999 end) = @갱신대상 --만기차월
			AND CASE WHEN @갱신대상사용여부 = 'T' THEN LEFT(a.계약종료일,6) ELSE '1' END 
			= CASE WHEN @갱신대상사용여부 = 'T' THEN @갱신대상 ELSE '1' END	
	
			AND ISNULL(A.가입구분,'') not in ('S05','S06') --증액감액 안보이게
			
			
		END

	END --CSV용

END

