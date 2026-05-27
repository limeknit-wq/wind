-- =============================================
-- Author:		김진영
-- Create date: 2020 / 04 / 03
-- Description:	<Description,,>
/*
서울보증보험조회
SELECT * FROM 사원_재정보증
exec P_FPSuretyInsurance_fp입보조회 '0', '' ,'0000000000','S01','20200401','20200431','','201903',''
*/
-- =============================================
CREATE PROCEDURE [dbo].[P_FPSuretyInsurance_fp입보조회_백업_20210428]
	@구분					VARCHAR(2)
,	@사원코드				VARCHAR(10)
,	@점포코드				VARCHAR(10)
,	@심사상태				VARCHAR(3)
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
	DECLARE @사업단코드 VARCHAR(1) = ''
			,@청구기준일자 VARCHAR(10) = '';
		
	SET @청구기준일자 =  CONVERT(VARCHAR(8),DATEADD(D,-1,DATEADD(M,1,@청구기준년월+'01')),112) 
	--심사신청
	IF CONVERT(VARCHAR(2),@구분) = '0'
	BEGIN
		SELECT	A.일련번호
		,		A.사원코드
		,		A.신청일자
		,		B.사원명
		,		B.사업단명
		,		B.본부명
		,		B.지점명
		,		B.직급명_new AS 직책
		,		LEFT(B.주민번호,6) AS 생년월일
		,		B.휴대폰 AS 전화번호
		,		B.재직구분명

		,		A.가입방식
		,		A.가입금액
		,		A.가입구분
		,		A.가입가능여부
		,		A.청약일
		,		A.신용조회동의여부
		,		A.사유
		,		A.가입한도금액
		,		A.유효보증금액
		,		A.가능금액
		,		A.보험료
		,		A.심사상태
		,		A.첨부파일경로
		,		A.첨부파일명
		,		A.비고
	--	,		A.증권번호
		FROM 사원_재정보증 AS A WITH (NOLOCK)

		INNER JOIN 사원마스터V B ON B.사원코드 = A.사원코드
		INNER JOIN SY_HRCODE C ON C.CL_CODE = 'IS85' AND C.CD_CODE = A.가입방식
		INNER JOIN F_ORG_TOPDOWN(@점포코드) OG ON B.직상점포코드 = OG.점포코드  
		WHERE A.사원코드 LIKE @사원코드 + '%'
--		AND A.가입방식 LIKE @가입방식 + '%'
		AND (A.심사상태 LIKE @심사상태 + '%'
		AND A.심사상태 <> 'S05')
		AND	A.신청일자 BETWEEN @신청시작일자 AND @신청종료일자
--		AND C.STR_RELATION4 = '서울보증' 
		AND (A.가입방식 = (CASE WHEN ISNULL(@가입방식,'') <> '' THEN @가입방식
							WHEN ISNULL(@가입방식,'') = '' THEN 'A'
							END) 
		OR (A.가입방식 = (CASE WHEN ISNULL(@가입방식,'') <> '' THEN @가입방식
							WHEN ISNULL(@가입방식,'') = '' THEN 'K'
							END)
		))

	END -- 탭1

	IF CONVERT(VARCHAR(2),@구분) = '1' -- 가입현황
	BEGIN
		

		SELECT	A.일련번호
		,		A.사원코드
		,		A.신청일자
		,		B.사원명
		,		B.직상점포코드 
		,		B.사업단명,		B.본부명,		B.지점명,		B.센터명,		B.팀명
		,		B.직급명_new AS 직책
		,		LEFT(B.주민번호,6) AS 생년월일
		,		B.재직구분명 AS 재직상태

		,		A.보험계약상태
		,		A.가입방식
		,		A.가입금액
		,		A.증권번호
		,		A.보험시작일
		,		A.보험종료일
		,		A.계약시작일
		,		A.계약종료일
		,		ISNULL(A.갱신일자,'') AS 갱신일자
		,		A.증액일자
		,		A.증액금액
		,		A.감액일자
		,		A.감액금액
		,		A.심사상태
		,		A.인정금액
		,		A.한도금액
		,		A.첨부파일경로
		,		A.첨부파일명
		,		A.보증보험_청구여부
		,		A.보증보험_청구일자
		,		A.보증보험_발생년월
		,		A.보증보험_최종년월
		,		A.보증보험_미환수금액
		,		A.비고
--		,		LEFT(C.최초일자,6) AS 보증보험_발생년월
--		,		LEFT(C.최종일자,6) AS 최종년월
--		,		C.최종금액 AS 보증보험_미환수금액
		FROM 사원_재정보증 AS A WITH (NOLOCK)

		INNER JOIN 사원마스터V B WITH (NOLOCK) ON B.사원코드 = A.사원코드
		INNER JOIN F_ORG_TOPDOWN(@점포코드) OG ON B.직상점포코드 = OG.점포코드  
--		INNER JOIN SY_HRCODE C ON C.CL_CODE = 'IS85' AND C.CD_CODE = A.가입방식
--		LEFT OUTER JOIN #미환수결과 C ON A.사원코드 = C.사원코드
		WHERE (A.심사상태 = 'S03' OR A.심사상태 = 'S05')
		--and A.계약시작일 BETWEEN @신청시작일자 AND @신청종료일자
		AND A.사원코드 LIKE @사원코드+'%'
		AND ISNULL(A.보험계약상태,'') LIKE @보험상태+'%'
--		AND C.STR_RELATION4 = '서울보증' 
		AND (A.가입방식 = (CASE WHEN ISNULL(@가입방식,'') <> '' THEN @가입방식
							WHEN ISNULL(@가입방식,'') = '' THEN 'A'
							END) 
		OR (A.가입방식 = (CASE WHEN ISNULL(@가입방식,'') <> '' THEN @가입방식
							WHEN ISNULL(@가입방식,'') = '' THEN 'K'
							END)
		))
		AND CASE WHEN @갱신대상사용여부 = 'T' THEN LEFT(a.계약종료일,6) ELSE '1' END 
		= CASE WHEN @갱신대상사용여부 = 'T' THEN @갱신대상 ELSE '1' END
		AND ISNULL(A.가입구분,'') <> 'S05' AND ISNULL(A.가입구분,'') <> 'S06' --증액감액 안보이게
		
		AND A.보험종료일 = (SELECT MAX(보험종료일) FROM 사원_재정보증 WHERE 사원코드 = A.사원코드 AND isnull(증권번호,'') = isnull(A.증권번호,''))
	END -- 탭2

	IF CONVERT(VARCHAR(2),@구분) = '2' -- 보증청구
	BEGIN

		
		SELECT	A.사원코드
		,		A.일련번호
		,		A.신청일자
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
		,		A.보증보험_청구일자
		,		A.보증보험_미환수금액
		,		A.보증보험_청구금액
		,		A.보증보험_지급금액
		,		A.보증보험_보상완료일
		,		A.보증보험_발생년월
		,		A.보증보험_최종년월
		,		A.비고

		FROM 사원_재정보증 AS A WITH (NOLOCK)
		INNER JOIN 사원마스터V B WITH (NOLOCK) ON B.사원코드 = A.사원코드
		INNER JOIN F_ORG_TOPDOWN(@점포코드) OG ON B.직상점포코드 = OG.점포코드
	--	INNER JOIN SY_HRCODE C ON C.CL_CODE = 'IS85' AND C.CD_CODE = A.가입방식 
		WHERE A.보증보험_청구여부 = '1'
		AND A.사원코드 LIKE @사원코드 + '%' 
		AND A.보증보험_청구일자 LIKE @청구기준년월 + '%'
	--	AND C.STR_RELATION4 = '서울보증' 
		AND (A.가입방식 = (CASE WHEN ISNULL(@가입방식,'') <> '' THEN @가입방식
								WHEN ISNULL(@가입방식,'') = '' THEN 'A'
								END) 
			OR (A.가입방식 = (CASE WHEN ISNULL(@가입방식,'') <> '' THEN @가입방식
								WHEN ISNULL(@가입방식,'') = '' THEN 'K'
								END)
			))
			
		AND CASE WHEN @갱신대상사용여부 = 'T' THEN LEFT(a.계약종료일,6) ELSE '1' END 
		= CASE WHEN @갱신대상사용여부 = 'T' THEN @갱신대상 ELSE '1' END
	END -- 탭3

	IF CONVERT(VARCHAR(2),@구분) = '99' -- 가입현황
	BEGIN
		
		SELECT  @사업단코드 = ISNULL(사업단,'')
		FROM	점포마스터V
		WHERE	점포코드 = @점포코드

		CREATE TABLE #미환수(
			 사원코드	varchar(15)
			,미환수일자	varchar(15)
			,당일금액	numeric(18, 0)
		)

		/*
		미환수마스터_메가 사용 사업단
		0000002202	메가제이케이 (2020.04.21기준 사용종료)
		0000000002	메가라펫	 (2020.04.21기준 사용종료)
		0000000767	메가솔로몬	
		0000000008	미래라이프
		0000000012	메가웰스
		*/
		IF @사업단코드 IN ('','0000000767','0000000008','0000000012')
		BEGIN
			INSERT INTO #미환수 (
				사원코드,미환수일자,당일금액
			)
			SELECT	사원코드,미환수일자,당일금액
			FROM	미환수마스터_메가 (NOLOCK)
			WHERE	미환수일자 <= @청구기준일자
		END

		IF @사업단코드 NOT IN ('0000000767','0000000008','0000000012')
		BEGIN
			INSERT INTO #미환수 (
				사원코드,미환수일자,당일금액
			)
			SELECT	사원코드,미환수일자,당일금액
			FROM	미환수마스터 (NOLOCK)
			WHERE	미환수일자 <= @청구기준일자
		END

		SELECT	A.사원코드, B.최초일자, A.최종일자, A.최종금액    
		INTO	#미환수결과
		FROM	(SELECT A.사원코드, A.미환수일자 AS 최종일자, A.당일금액 AS 최종금액
				 FROM	#미환수 A
				 INNER JOIN
						(SELECT 사원코드, MAX(미환수일자) 미환수일자
						 FROM	#미환수 A
						 WHERE	미환수일자 LIKE @청구기준년월 +'%'
						 GROUP BY 사원코드
						 ) B
				ON		A.사원코드 = B.사원코드
				AND		A.미환수일자 = B.미환수일자
				AND		A.당일금액 < 0
				) A
		INNER JOIN 
				(SELECT	사원코드 , MIN(미환수일자) 최초일자
				 FROM	#미환수
				 WHERE	미환수일자 <  CONVERT(VARCHAR(8),DATEADD(MONTH,-23,@청구기준년월+'01'),112) 
				 GROUP BY 사원코드 ) B 
		ON		A.사원코드 = B.사원코드


		SELECT	A.사원코드
		,		B.사원명
		,		A.최종금액 AS 미환수금액
		,		LEFT(A.최종일자,6) AS 최종년월
		,		LEFT(A.최초일자,6) AS 최초발생년월
		FROM #미환수결과 A
		INNER JOIN 사원마스터 B ON A.사원코드 = B.사원코드
		WHERE A.사원코드 = @사원코드
	END
END
