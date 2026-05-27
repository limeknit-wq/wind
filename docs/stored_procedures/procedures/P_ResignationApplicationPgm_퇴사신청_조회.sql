-- =============================================
-- Author:		S.H.J
-- Create date: 2016.05.24
-- Description:	퇴사신청 조회
-- select * from 사원_퇴사신청서요청
-- exec [P_ResignationApplicationPgm_퇴사신청_조회] '0000000001','20160101','20160930','',''

-- 2016.12.22 서기열차장님 제재이력안보이게 요청 
-- =============================================
CREATE PROCEDURE [dbo].[P_ResignationApplicationPgm_퇴사신청_조회]
@점포코드		AS NVARCHAR(10)
,@시작일자		AS NVARCHAR(8)
,@종료일자		AS NVARCHAR(8)
,@사원코드		AS NVARCHAR(10)
,@처리상태		AS NVARCHAR(10)

AS
BEGIN
	
	SET NOCOUNT ON;

	SELECT	RQ.일련번호
			, RQ.신청일자
			, RQ.퇴사자사번
			, HM.사원명					AS 퇴사자명
			, HM.직책코드					AS 퇴사자직책
			, RQ.퇴사자주민번호
			, RQ.퇴사자소속지점코드
			, HM.본부명, HM.지사명, HM.지점명
			, RQ.퇴사일
			, RQ.생보협회말소일, RQ.손보협회말소일

			, (CASE WHEN ISNULL(RQ.말소신청서확인여부,'F') = 'T' THEN 1 ELSE 0 END) AS 말소신청서확인여부
			, (CASE WHEN ISNULL(RQ.해촉증명서확인여부,'F') = 'T' THEN 1 ELSE 0 END) AS 해촉증명서확인여부
			, (CASE WHEN ISNULL(RQ.내용증명서확인여부,'F') = 'T' THEN 1 ELSE 0 END) AS 내용증명서확인여부
	 
			, RQ.처리상태
			
			--, (CASE WHEN ISNULL(RJ.건수,0) = 0 OR ISNULL(RF.건수,0) = 0 THEN 0 ELSE 4 END) AS 제재이력대상여부
			--, ISNULL(RJ.건수,0)					AS 제재_건수
			--, ISNULL(RF.건수,0)					AS 민원_건수
			 
			, RQ.블랙리스트대상사유
			, RQ.신청자사번
			, HM2.사원명				AS 신청자명
			, RQ.신청자소속지점코드
			, HM2.소속조직명
			
			, HA.실결재사원코드			AS 지점장확인자코드
			, EM2.사원명				AS 지점장확인자명
			, HA.결재일자				AS 지점장확인일자

			, HA2.실결재사원코드		AS 지사장확인자코드
			, EM3.사원명				AS 지사장확인자명
			, HA2.결재일자				AS 지사장확인일자

			, HA3.실결재사원코드		AS 본사승인자코드
			, EM4.사원명				AS 본사승인자명
			, HA3.결재일자				AS 본사승인일자
			
			, RQ.승인처리사원번호, RQ.승인처리일자
			, RQ.논리삭제여부, RQ.삭제자사번

			, ''						AS 결재라인
			, ''						AS 원결재사번
			, ''						AS 원결재자직책

			, CASE WHEN ISNULL(HA.결재일자,'')='' THEN '06' ELSE '02' END	AS 지점장확인
			, CASE WHEN ISNULL(HA2.결재일자,'')='' THEN '06' ELSE '03' END	AS 지사장확인

			, A.직할여부

	FROM	사원_퇴사신청서요청						RQ
			INNER JOIN 사원마스터V					HM	ON RQ.퇴사자사번 = HM.사원코드
			INNER JOIN 사원마스터V					HM2	ON RQ.신청자사번 = HM2.사원코드
			LEFT OUTER JOIN 사원_증명서발급승인		HA	ON RQ.일련번호 = HA.발급일련번호  AND HA.발급구분  = 'A03' AND HA.결재라인  = '02'
			LEFT OUTER JOIN 사원_증명서발급승인		HA2	ON RQ.일련번호 = HA2.발급일련번호 AND HA2.발급구분 = 'A03' AND HA2.결재라인 = '03'
			LEFT OUTER JOIN 사원_증명서발급승인		HA3	ON RQ.일련번호 = HA3.발급일련번호 AND HA3.발급구분 = 'A03' AND HA3.결재라인 = '04'
			LEFT OUTER JOIN	사원마스터				EM2	ON HA.실결재사원코드 = EM2.사원코드
			LEFT OUTER JOIN	사원마스터				EM3	ON HA2.실결재사원코드 = EM3.사원코드
			LEFT OUTER JOIN	사원마스터				EM4	ON HA3.실결재사원코드 = EM4.사원코드
			/*LEFT OUTER JOIN	(SELECT DISTINCT 제재FP사원코드
							 ,		COUNT(제재FP사원코드) 건수 
							 FROM 리스크_제재이력테이블 A
							 INNER JOIN 사원_퇴사신청서요청 B ON A.제재FP사원코드 = B.퇴사자사번
							 WHERE 제재FP사원코드 = B.퇴사자사번
							 GROUP BY 제재FP사원코드
							 ) RJ	ON RQ.퇴사자사번 = RJ.제재FP사원코드

			LEFT OUTER JOIN	(SELECT DISTINCT 민원대상자사번
							 ,		COUNT(민원대상자사번) 건수 
							 FROM 리스크_FP민원 A
							 INNER JOIN 사원_퇴사신청서요청 B ON A.민원대상자사번 = B.퇴사자사번
							 WHERE 민원대상자사번 = B.퇴사자사번
							 GROUP BY 민원대상자사번)	RF	ON RQ.퇴사자사번 = RF.민원대상자사번*/
			INNER JOIN F_ORG_TopDown_현시점(@점포코드)		A	ON RQ.퇴사자소속지점코드 = A.점포코드

	
	WHERE	RQ.신청일자		BETWEEN @시작일자 AND @종료일자
	AND		RQ.퇴사자사번	LIKE @사원코드 +'%'
	AND		RQ.처리상태		LIKE @처리상태 +'%'
	AND		ISNULL(RQ.논리삭제여부, 'F') = 'F'	--논리삭제건 제외	





END

