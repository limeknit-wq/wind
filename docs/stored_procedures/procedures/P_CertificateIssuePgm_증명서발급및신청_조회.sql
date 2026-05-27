
-- =============================================
-- Author:		S.H.J
-- Create date: 2016.03.11
-- DescriptiON:	증명서발급및신청 조회

-- EXEC [P_CertificateIssuePgm_증명서발급및신청_조회] '0000000305','20160826','20160830','','','',''
-- drop PROCEDURE P_CertificateIssuePgm_증명서발급및신청_조회
-- =============================================
CREATE PROCEDURE [dbo].[P_CertificateIssuePgm_증명서발급및신청_조회]
@CD_DEPT			AS	NVARCHAR(10) 
,@시작일자			AS	NVARCHAR(8)
,@종료일자			AS	NVARCHAR(8)
,@증명서종류		AS	NVARCHAR(10)
,@발급대상사번		AS	NVARCHAR(10)
,@신청및승인상태	AS	NVARCHAR(10)
,@발행여부			AS	NVARCHAR(1)

AS
BEGIN
	
	SET NOCOUNT ON;

		SELECT	CA.일련번호
				, CA.신청일자
				, CA.문서번호
				, CA.증명서종류
				, CA.신청자사번
				, dbo.UFN_GET_NM_KORNAME(CA.신청자사번 ) AS 신청자명
				, CA.발급대상사번
				, CA.발급대상성명
				, CA.발급대상주민번호
				, CA.발급대상직책
				, CA.발급대상입사일자
				, CA.발급대상퇴사일자
				-- 20170320 sjb 점포주소 오류 수정
				--, CA.발급대상주소
				, CASE WHEN ISNULL(JP.주소, '') = '' THEN CA.발급대상주소 ELSE JP.주소 END 발급대상주소
				, CA.발급용도
				, CA.발급수신처 
				, CA.신청및승인상태
				, ( case  CA.신청및승인상태 when '00' then '신청' 
				                            when '02' then '지점장확인'
											when '03' then '지사장확인'
											when '04' then '본사승인'
											when '05' then '반려'
											else '미확인' end
				
				) 상태명
				, CA.신청및승인상태		AS old_신청및승인상태
				, CA.발행여부, CONVERT(NVARCHAR(8), CA.발행일자, 112) AS 발행일자

				, ISNULL(HA.실결재사원코드,'')		AS 지점장확인자코드
				, ISNULL(EM2.사원명,'')			    AS 지점장확인자명
				, ISNULL(HA.결재일자,'')			AS 지점장확인일자

				, ISNULL(HA2.실결재사원코드,'')		AS 지사장확인자코드
				, ISNULL(EM3.사원명,'')				AS 지사장확인자명
				, ISNULL(HA2.결재일자,'')			AS 지사장확인일자

				, ISNULL(HA3.실결재사원코드,'')		AS 본사승인자코드
				, ISNULL(EM4.사원명,'')				AS 본사승인자명
				, ISNULL(HA3.결재일자,'')			AS 본사승인일자

				, CA.승인_담당사번
				, CA.승인일자

				
				, CA.비고
				, HM.소속조직명			AS 발급대상자소속
				, CA.삭제여부, CA.삭제자사번

				, ''					AS 결재라인
				, ''					AS 원결재사번
				, ''					AS 원결재자직책

				, CASE WHEN ISNULL(HA.결재일자,'')='' THEN '06' ELSE '02' END	AS 지점장확인
				, CASE WHEN ISNULL(HA2.결재일자,'')='' THEN '06' ELSE '03' END	AS 지사장확인

				, CD.직할여부

				, HM.조직권한코드
				, HM.사원구분
		FROM	사원_증명서발급신청 CA 
		LEFT OUTER JOIN	
				사원마스터V AS HM (nolock)
		ON		CA.발급대상사번 = HM.사원코드
		LEFT OUTER JOIN
				사원_증명서발급승인 AS HA	
		ON		CA.일련번호 = HA.발급일련번호	
		AND		HA.발급구분 = 'A01'  
		AND		HA.결재라인 = '02'
		LEFT OUTER JOIN
				사원_증명서발급승인	AS HA2
		ON		CA.일련번호 = HA2.발급일련번호
		AND		HA2.발급구분 = 'A01' 
		AND		HA2.결재라인 = '03'
		LEFT OUTER JOIN
				사원_증명서발급승인 AS HA3
		ON		CA.일련번호 = HA3.발급일련번호
		AND		HA3.발급구분 = 'A01' 
		AND		HA3.결재라인 = '04' 
		and		HA3.결재상태 not in ('05')
		LEFT OUTER JOIN	사원마스터			as EM2	ON HA.실결재사원코드 = EM2.사원코드
		LEFT OUTER JOIN	사원마스터			as EM3	ON HA2.실결재사원코드 = EM3.사원코드
		LEFT OUTER JOIN	사원마스터			as EM4	ON HA3.실결재사원코드 = EM4.사원코드
		INNER JOIN F_ORG_TopDown(@CD_DEPT)	as CD	ON HM.직상점포코드 = CD.점포코드
		-- 20170320 sjb 점포주소 오류 수정
		LEFT OUTER JOIN 점포마스터						JP	ON JP.점포코드 = HM.점포코드
		
		WHERE	CA.증명서종류		LIKE @증명서종류	 +'%'	
		AND		CA.신청일자			BETWEEN @시작일자 AND @종료일자
		AND		CA.발급대상사번		LIKE @발급대상사번   +'%'
		AND		CA.신청및승인상태	LIKE @신청및승인상태 +'%'
		AND		CA.발행여부			LIKE @발행여부		 +'%'
		AND		CA.삭제여부 = 'F'

		ORDER BY CA.일련번호 DESC
 
END

