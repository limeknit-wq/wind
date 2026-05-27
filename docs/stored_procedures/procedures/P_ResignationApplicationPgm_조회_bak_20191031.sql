-- =============================================
-- Author:		김정기
-- Create date: 2019.02.21
-- Description:	해촉신청서 등록

-- select * from 사원_해촉자관리
-- exec P_ResignationApplicationPgm_조회 'S1','0000000000','20010111','99991221','','','','A',''

-- exec P_ResignationApplicationPgm_조회 'S2','0000000001','20010111','99991221','','4','','A',''

-- =============================================
Create PROCEDURE [dbo].[P_ResignationApplicationPgm_조회_bak_20191031]
	@구분				VARCHAR(2)	= ''	
	, @점포코드			VARCHAR(10)	= ''	
	, @해촉요청시작일자	VARCHAR(10)	= ''	
	, @해촉요청종료일자	VARCHAR(10)	= ''	
	, @사원코드			VARCHAR(10) = ''	
	, @해촉일련번호		INT			= 0
	, @처리상태			VARCHAR(2)  = ''
	, @조회일자구분		VARCHAR(1)  = ''
	, @해촉요청일		VARCHAR(8)  = ''
AS											
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
	
	DECLARE
		@현재일자			VARCHAR(8) = ''
		,@현재년			VARCHAR(4) = ''
		,@현재월			VARCHAR(2) = ''
		,@현재일			VARCHAR(2) = ''

	--현재날자 가져오기(년,월,일 변환)
	SET @현재일자	= CONVERT(VARCHAR(8),GETDATE(),112);
	SET	@현재년		= LEFT(@현재일자,4)
	SET	@현재월		= SUBSTRING(@현재일자,5,2)
	SET	@현재일		= RIGHT(@현재일자,2)

	IF @구분 = 'S1'
	BEGIN
		SELECT	'' AS 선택
				, A.해촉일련번호
				, B.채널명
				, B.본부명
				, B.지사명
				, B.지점명
				, B.팀명
				, A.사원코드
				, B.사원명
				, B.직급코드_new AS 직급코드
				, B.직급명_new AS 직급명
				, A.해촉신청일
				, A.해촉요청일
				, A.최종해촉일
				, A.해촉사유
				, A.해촉서류_파일명
				, A.해촉서류_파일경로
				, A.미환수금액
				, A.생보수금사원코드
				, LIFE.사원명 AS 생보수금사원명
				, A.손보수금사원코드
				, SONBO.사원명 AS 손보수금사원명
				, A.처리상태
				, A.사업단_승인사원코드
				, D.사원명 AS 사업단_승인사원명
				, A.사업단_승인일자
				, A.본사_승인사원코드
				, E.사원명 AS 본사_승인사원명
				, A.본사_승인일자
		INTO	#해촉사원_기초데이터
		FROM	사원_해촉자관리 AS A
		INNER JOIN
				사원마스터V AS B	
		ON		A.사원코드 = B.사원코드 
		INNER JOIN
				F_ORG_TOPDOWN(@점포코드) AS DT
		ON		B.직상점포코드 = DT.점포코드
		LEFT OUTER JOIN 
				사원_사용인코드 AS C
		ON		A.사원코드 = C.사원코드
		AND		C.보험사코드 = 'ISR112'
		AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
		LEFT OUTER JOIN
				사원마스터	AS D 
		ON		A.사업단_승인사원코드 = D.사원코드
		LEFT OUTER JOIN
				사원마스터	AS E
		ON		A.본사_승인사원코드 = E.사원코드
		LEFT OUTER JOIN
				SY_HRCODE	AS F
		ON		A.해촉사유 = F.CD_CODE 
		AND		CL_CODE = 'HU228'
		LEFT OUTER JOIN
				사원마스터	AS LIFE
		ON		A.생보수금사원코드 = LIFE.사원코드
		LEFT OUTER JOIN
				사원마스터	AS SONBO
		ON		A.손보수금사원코드 = SONBO.사원코드
		WHERE	(CASE WHEN @조회일자구분 = 'A' THEN A.해촉요청일
					  WHEN @조회일자구분 = 'B' THEN A.해촉신청일
					  ELSE A.최종해촉일 END) BETWEEN @해촉요청시작일자 AND @해촉요청종료일자
		AND		A.사원코드 LIKE @사원코드 + '%'
		ORDER BY DT.순서3, A.해촉요청일 DESC


		-- 계약건수 구해오기  
		SELECT	A.선택
				, A.해촉일련번호
				, A.채널명
				, A.본부명
				, A.지사명
				, A.지점명
				, A.팀명
				, A.사원코드
				, A.사원명
				, A.직급코드
				, A.직급명
				, A.해촉신청일
				, A.해촉요청일
				, A.최종해촉일
				, A.해촉사유
				, A.해촉서류_파일명
				, A.해촉서류_파일경로
				, A.미환수금액
				, COUNT(C.증권번호) AS 계약건수
				, A.생보수금사원코드
				, A.생보수금사원명
				, A.손보수금사원코드
				, A.손보수금사원명
				, A.처리상태
				, A.사업단_승인사원코드
				, A.사업단_승인사원명
				, A.사업단_승인일자
				, A.본사_승인사원코드
				, A.본사_승인사원명
				, A.본사_승인일자
		FROM	#해촉사원_기초데이터 AS A
		LEFT OUTER JOIN 
				사원_사용인코드 AS B (NOLOCK)
		ON		A.사원코드 = B.사원코드
		AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN B.위촉일자 AND B.해촉일자
		INNER JOIN
				계약마스터_보유계약V AS C (NOLOCK)
		ON		A.사원코드 = C.수금_사원코드 
		AND		B.보험사코드 = C.보험사코드
		AND		C.계약상태 IN ('C01','C07','C06') -- 정상, 실효, 만기
		AND		C.모집자구분 = '1' --대표인것만...
		GROUP BY A.선택, A.해촉일련번호, A.채널명, A.본부명, A.지사명, A.지점명, A.팀명, A.사원코드, A.사원명
				, A.직급코드, A.직급명, A.해촉신청일, A.해촉요청일, A.최종해촉일, A.해촉사유, A.처리상태
				, A.사업단_승인사원코드, A.사업단_승인사원명, A.사업단_승인일자, A.본사_승인사원코드, A.본사_승인사원명
				, A.본사_승인일자, A.해촉서류_파일명, A.해촉서류_파일경로, A.미환수금액, A.생보수금사원코드, A.생보수금사원명
				, A.손보수금사원코드, A.손보수금사원명
	END

	IF @구분 = 'S2'
	BEGIN
		SELECT	A.해촉일련번호
				, A.사원코드 AS 해촉사원코드
				, B.보험사코드
				, D.NM_CODE AS 보험사명
				, B.사용인코드
				, B.위촉일자
				, CASE WHEN B.해촉일자 = '99991231' 
					   THEN '' 
					   ELSE B.해촉일자 
				  END AS 해촉일자
				, C.증권번호
				, CASE WHEN ISNULL(A.본사_승인사원코드,'')		<> '' THEN 'Y' ELSE 'N' END AS 본사_승인여부
				, CASE WHEN ISNULL(A.사업단_승인사원코드,'')	<> '' THEN 'Y' ELSE 'N' END AS 사업단_승인여부
		INTO	#TMP -- drop table #TMP
		FROM	사원_해촉자관리 AS A (NOLOCK)
		LEFT OUTER JOIN 
				사원_사용인코드 AS B (NOLOCK)
		ON		A.사원코드 = B.사원코드
		AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN B.위촉일자 AND B.해촉일자
		INNER JOIN
				계약마스터_보유계약V AS C (NOLOCK)
		ON		A.사원코드 = C.수금_사원코드 
		AND		B.보험사코드 = C.보험사코드
		AND		C.계약상태 IN ('C01','C07','C06') -- 정상, 실효, 만기
		AND		C.모집자구분 = '1' --대표인것만...
		LEFT OUTER JOIN
				SY_HRCODE AS D (NOLOCK)
		ON		B.보험사코드 = D.CD_CODE 
		AND		CL_CODE = 'IS01'
		WHERE	A.해촉일련번호 = @해촉일련번호
		ORDER BY D.NO_SORT

		-- 결과.  
		SELECT	 해촉일련번호
				, 해촉사원코드
				, 보험사코드
				, 보험사명
				, 사용인코드
				, 위촉일자
				, 해촉일자
				, COUNT(증권번호) AS 계약건수
				, 본사_승인여부
				, 사업단_승인여부
		INTO	#TMP_RST  -- DROP TABLE #TMP_RST
		FROM	#TMP
		GROUP BY 해촉일련번호,해촉사원코드, 보험사코드,보험사명, 사용인코드, 위촉일자, 해촉일자, 본사_승인여부, 사업단_승인여부
		

		SELECT	 A.해촉일련번호
				, A.해촉사원코드
				, A.보험사코드
				, A.보험사명
				, A.사용인코드
				, A.위촉일자
				, A.해촉일자
				, CASE WHEN ISNULL(B.수금이관_계약건수,'') = '' THEN 계약건수 ELSE B.수금이관_계약건수 END  AS 수금이관_계약건수
				, B.수금이관대상자_사원코드
				, DT.사원명 AS 수금이관대상자_사원명
				, B.수금이관대상자_사용인코드
				, A.본사_승인여부
				, A.사업단_승인여부				
		FROM	#TMP_RST AS A
		LEFT OUTER JOIN 
				사원_해촉자관리_상세 AS B
		ON		A.해촉일련번호 = B.해촉일련번호 
		AND		A.해촉사원코드 = B.해촉사원코드
		AND		A.보험사코드 = B.보험사코드
		LEFT OUTER JOIN
				사원_해촉자관리 AS C
		ON		A.해촉일련번호 = C.해촉일련번호 
		AND		A.해촉사원코드 = C.사원코드	
		LEFT OUTER JOIN
				사원마스터 AS DT
		ON		B.수금이관대상자_사원코드 = DT.사원코드
		--LEFT OUTER JOIN
		--		SY_HRCODE AS SY_LIFE
		--ON		A.보험사코드 = SY_LIFE.CD_CODE
		--AND		SY_LIFE.CL_CODE = 'IS01'
		--AND		SY_LIFE.STR_RELATION2 = 'L'
		--LEFT OUTER JOIN
		--		SY_HRCODE AS SY_SONBO
		--ON		A.보험사코드 = SY_SONBO.CD_CODE
		--AND		SY_SONBO.CL_CODE = 'IS01'
		--AND		SY_SONBO.STR_RELATION2 = 'N'

	END

	--IF @구분 = 'RE'
	--BEGIN
	--	SELECT	'' AS 선택
	--			, A.해촉일련번호
	--			, B.본부명
	--			, B.지점명
	--			, C.사용인코드
	--			, A.사원코드
	--			, B.사원명
	--			, B.권한명 AS 직책
	--			, B.위촉일자
	--			, A.해촉사유			
	--			, A.해촉신청일
	--			, A.해촉요청일
	--			, A.최종해촉일
	--			, A.처리상태
	--			, A.승인사원코드
	--			, A.해촉서류_파일명
	--			, A.해촉서류_파일경로
	--			, A.미환수금액
	--			, oj.등록지사코드 as MLK지사코드
	--			, LEFT(B.주민번호,6) AS 생년월일
	--			, B.위촉차월수
	--			, B.Mentor사번
	--			, D.사원명 AS Mentor명
	--			, E.사용인코드 AS Mentor사용인코드
	--			, F.NM_CODE AS 해촉사유명
	--			, '' AS 비고
	--			, CASE WHEN ISNULL(G.해촉유예,'') = '' THEN 'N' ELSE 'Y' END AS 최저업적미달여부
	--			--, ISNULL(G.해촉유예,'') AS 최저업적미달여부
	--			, @현재년+'년 '+@현재월+'월 '+@현재일+' 일' AS 현재_년월일
	--	FROM	사원_해촉자관리 AS A (NOLOCK)
	--	INNER JOIN 
	--			사원마스터V AS B (NOLOCK) 
	--	ON		A.사원코드 = B.사원코드 
	--	INNER JOIN 
	--			F_ORG_TOPDOWN(@점포코드) AS DT
	--	ON		B.직상점포코드 = DT.점포코드
	--	left outer join 점포_원수사등록지사코드 oj(nolock) on B.지점 = oj.점포코드 and oj.보험사코드 = 'ISR112'
	--	LEFT OUTER JOIN 
	--			사원_사용인코드 AS C (NOLOCK)
	--	ON		A.사원코드 = C.사원코드
	--	AND		C.보험사코드 = 'ISR112'
	--	AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
	--	LEFT OUTER JOIN	사원마스터V AS D ON B.Mentor사번 = D.사원코드
	--	LEFT OUTER JOIN
	--			사원_사용인코드 AS E 
	--	ON		B.Mentor사번 = E.사원코드
	--	AND		E.보험사코드 = 'ISR112'
	--	AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
	--	LEFT OUTER JOIN
	--			sy_hrcode AS F
	--	ON		A.해촉사유 = F.CD_CODE 
	--	AND		CL_CODE = 'HU228'
	--	LEFT OUTER JOIN
	--			사원_최저업적대상 AS G
	--	ON		A.사원코드 = G.사원코드
	--	AND		LEFT(A.해촉신청일,6) = G.기준년월
	--	WHERE	A.해촉요청일 = @해촉요청일
	--	AND		A.처리상태 LIKE @처리상태 + '%'
	--	AND		A.사원코드 LIKE @사원코드 + '%'
	--	ORDER BY DT.순서3, A.해촉요청일 DESC
	--
	--END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
