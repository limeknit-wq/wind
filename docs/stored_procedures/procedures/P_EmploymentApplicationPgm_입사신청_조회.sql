-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.19
-- Description:	입사신청 조회

-- 
-- SELECT * FROM 사원마스터V
-- SELECT * FROM 사원마스터_현시점V
-- SELECT * FROM 사원마스터_전체V
-- SELECT * FROM 사원_입사신청서요청  ORDER BY 입사자소속지점코드 DESC WHERE 입사자성명 = '길진석'
-- EXEC P_EmploymentApplicationPgm_입사신청_조회 'M','0000000001','20150101','20161107','',''
-- exec  P_EmploymentApplicationPgm_입사신청_조회 'C',NULL,NULL,NULL,NULL,NULL
-- =============================================
CREATE PROCEDURE [dbo].[P_EmploymentApplicationPgm_입사신청_조회]
@MOD					AS VARCHAR(1)	= ''
,@점포코드				AS VARCHAR(10)  = ''
,@시작일자				AS VARCHAR(8)	= ''
,@종료일자				AS VARCHAR(8)	= ''
,@입사자발급사원번호	AS VARCHAR(10)	= ''
,@처리상태				AS VARCHAR(10)	= ''

AS
BEGIN
	
	SET NOCOUNT ON;

	IF @MOD = 'C' -- 권한 코드 조회
	BEGIN
		SELECT	권한코드,권한명 
		FROM	sy_권한관리 
		WHERE	사용여부 ='T'
	END

	ELSE IF @MOD = 'M' -- 입사신청 및 승인내역
		BEGIN
				SELECT	EA.일련번호, EA.등록구분
						, EA.신청일자, CASE WHEN BL.주민등록번호 IS NULL THEN 'F' ELSE 'T' END   AS 사고유무
						, EA.입사자발급사원번호, EA.입사자성명, EA.입사자소속지사코드,EA.입사자소속지점코드--, CD.점포명 AS 입사자소속지점명
						, EA.직책, EA.시스템사용권한, cd.점포명

						, (case when EA.탐스권한부여신청여부 = 'T' then 1 else 0 end) AS 탐스권한부여신청여부

						, EA.입사자주민번호앞, EA.입사자주민번호뒤, EA.실생년월일, EA.양력_음력
						, EA.입사자핸드폰통신사, EA.입사자핸드폰국번, EA.입사자핸드폰번호
						, EA.기혼여부
						, EA.최종학력
						, EA.입사자우편번호앞 AS 입사자우편번호
						, EA.입사자주소1		AS 입사자주소
						, EA.경력구분
						, EA.경력증명서제출방법

						, (case when EA.입사신청서제출여부 = 'T' then 1 else 0 end)			AS 입사신청서제출여부
						, (case when EA.위촉계약서제출여부 = 'T' then 1 else 0 end)			AS 위촉계약서제출여부
						, (case when EA.개인신용정보동의서제출여부 = 'T' then 1 else 0 end) AS 개인신용정보동의서제출여부
						, (case when EA.신분증사본제출여부 = 'T' then 1 else 0 end)			AS 신분증사본제출여부
						, (case when EA.특별위촉신청여부 = 'T' then 1 else 0 end)			AS 특별위촉신청여부
						, (case when EA.특별위촉신청자입보여부 = 'T' then 1 else 0 end)		AS 특별위촉신청자입보여부
						, (case when EA.생명보험등록여부 = 'T' then 1 else 0 end)			AS 생명보험등록여부
						, (case when EA.손해보험등록여부 = 'T' then 1 else 0 end)			AS 손해보험등록여부
						, (case when EA.제3보험등록여부 = 'T' then 1 else 0 end)			AS 제3보험등록여부

						, (SELECT TOP 1 신용등급 FROM 사원_설계사신용조회 WHERE 주민번호 =  EA.입사자주민번호앞+입사자주민번호뒤 ORDER BY 신용조회일 DESC) AS 신용등급
						, (SELECT TOP 1 특이사항 FROM 사원_설계사신용조회 WHERE 주민번호 =  EA.입사자주민번호앞+입사자주민번호뒤 ORDER BY 신용조회일 DESC) AS 특이사항_신용
						
						, EA.처리상태, EA.처리상태	AS old_처리상태
						, EA.승인거부사유

						--, HA.실결재사원코드			AS 지점장확인자코드
						--, EM2.사원명				AS 지점장확인자명
						--, HA.결재일자				AS 지점장확인일자

						, HA2.실결재사원코드		AS 지사장확인자코드
						, EM3.사원명				AS 지사장확인자명
						, HA2.결재일자				AS 지사장확인일자

						, HA3.실결재사원코드		AS 본사승인자코드
						, EM4.사원명				AS 본사승인자명
						, HA3.결재일자				AS 본사승인일자
						
						, EA.신청자사번,  EM.사원명 AS 신청자성명
						, EA.신청자소속지점코드
						, EM.소속조직명				AS 신청자소속지점명

						, EA.승인처리사원번호, EA.승인처리일자		-- 최종 승인자..(본사?)

						, EA.승인처리사원번호		AS old_승인처리사원번호
						, EA.승인처리일자			AS old_승인처리일자

						, ''						AS 결재라인
						, ''						AS 원결재사번
						, ''						AS 원결재자직책

						--, CASE WHEN ISNULL(HA.결재일자,'')='' THEN '06' ELSE '02' END	AS 지점장확인
						, CASE WHEN ISNULL(HA2.결재일자,'')='' THEN '06' ELSE '03' END	AS 지사장확인

						, CD.직할여부
						, EA.생보자격
						, EA.손보자격
						, EA.변액자격
						, EA.변액번호
						, EA.변액일자 
						, EA.특이사항
						, EA.이메일
				FROM	사원_입사신청서요청								EA
						inner join F_ORG_TopDown(@점포코드)				CD	ON (case when isnull(EA.입사자소속지점코드,'') = '' then EA.입사자소속지사코드 else EA.입사자소속지점코드 end) = CD.점포코드  --EA.입사자소속지점코드 = CD.점포코드
						--  EA.입사자소속지사코드  = CD.점포코드
						--LEFT OUTER JOIN	사원_설계사신용조회				FC	ON EA.입사자주민번호앞+입사자주민번호뒤 = FC.주민번호 --AND EA.입사자소속지점코드 = FC.지점코드
						LEFT OUTER JOIN	사원마스터V						EM	ON EA.신청자사번 = EM.사원코드

						--LEFT OUTER JOIN 사원_증명서발급승인				HA	ON EA.일련번호 = HA.발급일련번호 AND HA.발급구분 ='A02' AND HA.결재라인 = '02'
						LEFT OUTER JOIN 사원_증명서발급승인				HA2	ON EA.일련번호 = HA2.발급일련번호 AND HA2.발급구분 ='A02' AND HA2.결재라인 = '03'
						LEFT OUTER JOIN 사원_증명서발급승인				HA3	ON EA.일련번호 = HA3.발급일련번호	AND HA3.발급구분 = 'A02' AND HA3.결재라인 = '04' and HA3.결재상태 not in ('05')
						--LEFT OUTER JOIN	사원마스터						EM2	ON HA.실결재사원코드 = EM2.사원코드
						LEFT OUTER JOIN	사원마스터						EM3	ON HA2.실결재사원코드 = EM3.사원코드
						LEFT OUTER JOIN	사원마스터						EM4	ON HA3.실결재사원코드 = EM4.사원코드
						LEFT OUTER JOIN (
				                        SELECT  주민등록번호
				                        FROM    사원_블랙_사고자리스트
				                        GROUP BY 주민등록번호
				                        )								BL  ON  EA.입사자주민번호앞 + EA.입사자주민번호뒤 = BL.주민등록번호
						

				WHERE	EA.신청일자 BETWEEN @시작일자 AND @종료일자
				AND		ISNULL(EA.입사자발급사원번호,'') LIKE @입사자발급사원번호 +'%'
				AND		isnull(EA.처리상태,'') LIKE @처리상태 +'%'
				AND		EA.논리삭제여부 = 'F'

				ORDER BY EA.신청일자 DESC
	
		END


END

