-- =============================================
-- Author:      김정기
-- Create date: 2019.06.24
-- Description: 해촉신청서 사원찾기 팝업

-- exec P_MyVacationMag_휴가신청팝업 '0000000000','M000003','','',''
-- exec P_ResignationApplicationPgm_해촉신청서_사원찾기_팝업 '0000000000','M000003','','','F'
-- exec P_ResignationApplicationPgm_해촉신청서_사원찾기_팝업 '0000000000','','','','F'

	-- select TOP 1 변액자격,* from 사원마스터V 
	-- select 사대보험가입여부,사대보험가입일자,* from 사원_상세1
-- =============================================
CREATE PROCEDURE [dbo].[P_AffiliateCompanyFire_보험사해촉신청_사원찾기_팝업]
	@점포코드	VARCHAR(10)	= ''
	,@사원코드	VARCHAR(10)	= ''
	,@사원명	VARCHAR(50)	= ''
	,@권한코드	VARCHAR(10)	= ''
	,@퇴직여부	VARCHAR(1)	= ''
AS
BEGIN

    SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	-- 1. 사원정보 추출
		SELECT	B.사원코드, B.사원명, B.직책코드, B.직책, B.재직구분명 AS 재직여부,B.퇴직여부, B.퇴직일자, B.소속조직명, B.점포코드, B.점포명
				, B.본부, B.본부명, B.지사, B.지사명, B.지점, B.지점명, B.팀, B.팀명
				, B.이메일, CASE WHEN ISNULL(B.휴대폰,'') = '' THEN C.휴대전화1+C.휴대전화2+C.휴대전화3 ELSE B.휴대폰 END AS 휴대전화
		        , B.주민번호, B.현주소1+' '+현주소2 AS 주소
				, CASE WHEN ISNULL(B.위촉일자,'') = '' THEN B.입사일자 ELSE B.위촉일자 END AS 위촉일자
				, B.입사일자, B.위촉차월수
				, D.최초협회등록일, CASE WHEN E.협회말소일자 = '99991231' THEN '' ELSE  E.협회말소일자 END AS 협회말소일자
				, B.직상점포코드
				--, B.MP사번
				--, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = B.MP사번) AS MP성명
				--, B.MENTOR사번
				--, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = B.MENTOR사번) AS MENTOR성명
				, B.현주소우편번호, B.현주소1, B.현주소2, B.퇴직일자 AS 해촉일자
				, B.권한코드, B.권한명
				--, B.RM사번
				--, (SELECT 사원명 FROM 사원마스터V WHERE 사원코드 = B.RM사번) AS RM성명
		        , HU2.위촉예정일
				, B.사원구분
				, B.조직권한코드
				--, ISNULL(F.변경일자,'') AS 점포및직책변경일자
				--, dbo.F_본인이하사원수_함수(B.사원코드,B.직상점포코드) AS 본인이하_사원수
				, B.채널, B.채널명
				, B.변액자격
				, CASE	WHEN ISNULL(C.사대보험가입여부, '') = ''
						THEN 'F'
						ELSE C.사대보험가입여부
						END	AS 사대보험가입여부
				, C.사대보험가입일자 AS 사대보험가입일자
		--		, CONVERT(VARCHAR(1),'') AS 생보수금계약여부
		--		, CONVERT(VARCHAR(1),'') AS 손보수금계약여부
		INTO	#TMP_사원정보 -- drop table #TMP_사원정보
		FROM	F_ORG_TOPDOWN(@점포코드) AS A
				INNER JOIN 사원마스터V AS B  ON A.점포코드 =  B.직상점포코드
				LEFT OUTER JOIN 사원_상세1 AS C ON B.사원코드 = C.사원코드 
				LEFT OUTER JOIN ( SELECT 사원코드, MIN(협회등록일자) AS 최초협회등록일
								  FROM	 사원_생손보협회등록말소이력 
								  GROUP BY 사원코드) D ON B.사원코드 = D.사원코드
				LEFT OUTER JOIN ( SELECT 사원코드, MAX(CASE WHEN ISNULL(협회말소일자, '') = '' THEN '99991231' ELSE 협회말소일자 END) AS 협회말소일자
								  FROM 사원_생손보협회등록말소이력 
								  GROUP BY 사원코드
								 ) AS E ON D.사원코드 = E.사원코드
				LEFT OUTER JOIN 사원_입사신청서 AS HU2 ON B.사원코드 = HU2.입사자_사원코드
				--LEFT OUTER JOIN	( SELECT 사원코드, MAX(변경일자) AS 변경일자
				--				  FROM 사원점포변경이력 
				--				  WHERE	종료년월 = '999912' 
				--				  AND	직책코드 IN ('00025', '00027')
				--				  GROUP BY 사원코드
				--				  ) AS F ON B.사원코드 = F.사원코드
				--LEFT OUTER JOIN 사원_상세1 AS G ON B.사원코드 = G.사원코드
		WHERE	ISNULL(B.사원코드 ,'')	LIKE '%'+ISNULL(@사원코드,'')+'%'
		AND		ISNULL(B.사원명	  ,'')	LIKE '%'+ISNULL(@사원명,'')+'%'
		AND		ISNULL(B.권한코드 ,'')	LIKE	 ISNULL(@권한코드,'')+'%'
		AND		ISNULL(B.퇴직여부 ,'')	LIKE	 ISNULL(@퇴직여부,'')+'%'
		ORDER BY 사원코드


	
		--UPDATE	A
		--SET		생보수금계약여부	= CASE WHEN ISNULL(B.계약건수,0) = 0 THEN 'N' ELSE 'Y' END 
		--		,손보수금계약여부	= CASE WHEN ISNULL(C.계약건수,0) = 0 THEN 'N' ELSE 'Y' END 
		--FROM	#TMP_사원정보 AS A
		--LEFT OUTER JOIN (
		--					SELECT top 1수금_사원코드
		--							,보험사코드
		--							,증권번호
		--							,COUNT(*) AS 계약건수
		--					FROM #TMP_사원정보 AS AA
		--					LEFT OUTER JOIN
		--							계약마스터_보유계약V AS BB (NOLOCK)
		--					ON		AA.사원코드 = BB.수금_사원코드 
		--					AND		LEFT(보험사코드,4) = 'ISR1'
		--					AND		BB.계약상태 IN ('C01','C07','C06') -- 정상, 실효, 만기
		--					AND		BB.모집자구분 = '1' --대표인것만...
		--					GROUP BY 수금_사원코드,보험사코드,증권번호
		--				) AS B ON A.사원코드 = B.수금_사원코드
		--LEFT OUTER JOIN (
		--					SELECT top 1 수금_사원코드
		--							,보험사코드
		--							,증권번호
		--							,COUNT(*) AS 계약건수
		--					FROM #TMP_사원정보 AS AA
		--					LEFT OUTER JOIN
		--							계약마스터_보유계약V AS BB (NOLOCK)
		--					ON		AA.사원코드 = BB.수금_사원코드 
		--					AND		LEFT(보험사코드,4) = 'ISR1'
		--					AND		BB.계약상태 IN ('C01','C07','C06') -- 정상, 실효, 만기
		--					AND		BB.모집자구분 = '1' --대표인것만...
		--					GROUP BY 수금_사원코드,보험사코드,증권번호
		--				) AS C ON A.사원코드 = B.수금_사원코드


		-- 3. 결과
		SELECT	A.사원코드, A.사원명, A.직책코드, A.직책, A.재직여부, A.퇴직여부, A.퇴직일자, A.소속조직명, A.점포코드, A.점포명
				, A.본부, A.본부명, A.지사, A.지사명, A.지점, A.지점명, A.팀, A.팀명
				, A.이메일, A.휴대전화
		        , A.주민번호, A.주소, A.입사일자, A.위촉일자, A.위촉차월수
				, A.최초협회등록일, A.협회말소일자
				, A.직상점포코드
			--	, A.MP사번, A.MP성명
			--	, A.MENTOR사번, A.MENTOR성명
				, A.현주소우편번호, A.현주소1, A.현주소2, A.해촉일자
				, A.권한코드, A.권한명
			--	, A.RM사번, A.RM성명
		        , A.위촉예정일
				, A.사원구분
				, A.조직권한코드
			--	, A.점포및직책변경일자
			--	, A.본인이하_사원수
				, A.채널, A.채널명, A.변액자격
				, A.사대보험가입여부, A.사대보험가입일자
				--, A.생보수금계약여부
				--, A.손보수금계약여부
		FROM	#TMP_사원정보 AS A
		
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
