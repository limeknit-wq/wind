-- =============================================
-- Author:		김정기
-- Create date: 2019.11.21
-- Description:	

-- exec P_AffiliateCompanyFire_보험사해촉_조회 '0000000000','A','20190101','20191231','','','ADMIN'
  
-- exec P_AffiliateCompanyFire_보험사해촉_조회 '0000000000','A','20191101','20191121','','','admin'

-- exec P_AffiliateCompanyFire_보험사해촉_조회 N'0000000000',N'A',N'20000101',N'99991231',N'ISR107',N'',N'admin'

-- exec P_AffiliateCompanyFire_보험사해촉_조회 N'0000000000',N'A',N'20000101',N'99991231',N'ISR209',N'',N'admin','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_AffiliateCompanyFire_보험사해촉_조회]
	@점포코드			VARCHAR(10) = ''
	,@일자구분			VARCHAR(1) = '' -- A : 신청일자 , B : 해촉예정일
	,@조회시작일자		VARCHAR(8) = ''
	,@조회종료일자		VARCHAR(8) = ''
	,@보험사코드		VARCHAR(8) = ''
	,@등록구분			VARCHAR(2) = ''
	,@등록사원코드		VARCHAR(10) = ''
	,@사원코드			VARCHAR(10) = ''
	,@신청상태구분		VARCHAR(10)	= ''
	,@신청상태			VARCHAR(3)	= ''
--	,@사업단처리상태	VARCHAR(3) = ''
	,@본사처리상태		VARCHAR(3) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	
--	select * from 사원_사용인코드 where 사원코드 = 'M010258'


	SELECT	A.해촉보험사처리_일련번호
			,'0' AS 선택
			, A.신청일자
			, A.등록구분
			, B.사업단명
			, B.본부명
			, B.지점명
			, B.센터명
			, B.팀명
			, B.사원구분
			, B.직급코드_NEW AS 직급코드
			, B.직급명_NEW AS 직급명
			, B.주민번호
			, B.퇴직일자 AS 최종퇴사일
			, A.해촉대상사원코드
			, B.사원명 AS 해촉대상사원명
			, A.해촉대상보험사코드
			--, E.사용인코드 AS 해촉대상사용인코드 
			, A.해촉대상사용인코드 
			, CASE WHEN LEFT(A.해촉대상보험사코드,4) = 'ISR1' THEN G.생보협회보험사 ELSE G.손보협회보험사 END AS 협회등록보험사
			, CASE WHEN LEFT(A.해촉대상보험사코드,4) = 'ISR1' THEN G.생보자격구분 ELSE G.손보자격구분 END AS 협회등록자격
			, A.해촉대상사용인위촉일자 AS 해촉대상사용인위촉일자
			, A.해촉대상사용인해촉일자 AS 해촉대상사용인해촉일자
			, B.변액자격
			, A.보험사수금이관대상자_계약건수
			, A.보험사수금이관대상자_전권이관여부
			, A.보험사수금이관대상자_사원코드
			, F.사원명 AS 보험사수금이관대상자_사원명
			, A.보험사수금이관대상자_사용인코드
			, F.변액자격 AS 보험사수금이관대상자_변액자격
			, A.해촉예정일
			, ISNULL(A.사업단_처리상태		,'') AS 사업단_처리상태
			, ISNULL(A.사업단_승인사원코드  ,'') AS 사업단_승인사원코드
			, ISNULL(A.사업단_처리내용		,'') AS 사업단_처리내용
			, ISNULL(A.본사_처리상태		,'') AS 본사_처리상태
			, ISNULL(A.본사_승인사원코드	,'') AS 본사_승인사원코드
			, ISNULL(A.본사_처리내용		,'') AS 본사_처리내용
			--, CONVERT(VARCHAR(22), DATEADD(DAY, 0, H.등록일자), 120) + ' 현재' AS 최종등록일
	FROM	사원_해촉자관리_보험사 AS A
	INNER JOIN 
			사원마스터V AS B (NOLOCK) 
	ON		A.해촉대상사원코드 = B.사원코드 
	INNER JOIN 
			F_ORG_TOPDOWN(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	--LEFT OUTER JOIN
	--		사원_사용인코드 AS E (NOLOCK)
	--ON		A.해촉대상사원코드 = E.사원코드
	--AND		A.해촉대상보험사코드 = E.보험사코드
	--AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN E.위촉일자 AND E.해촉일자
	--LEFT OUTER JOIN	(
	--					SELECT	A.보험사코드,A.사원코드,MAX(A.위촉일자) AS 위촉일자, MAX(A.해촉일자) AS 해촉일자, MAX(A.사용인코드) AS 사용인코드
	--					FROM	사원_사용인코드 AS A (NOLOCK)
	--					GROUP BY	A.보험사코드,A.사원코드
	--				)AS E ON	A.해촉대상사원코드 = E.사원코드
	LEFT OUTER JOIN
			사원마스터 AS F
	ON		A.보험사수금이관대상자_사원코드 = F.사원코드
	LEFT OUTER JOIN
			사원_상세2 AS G
	ON		A.해촉대상사원코드 = G.사원코드
	--LEFT OUTER JOIN ( -- 등록한 최종등록일자 가져올때
	--					SELECT 해촉보험사처리_일련번호,MAX(등록일자) AS 등록일자
	--					FROM 사원_해촉자관리_보험사
	--					GROUP BY 해촉보험사처리_일련번호
	--				)AS H ON A.해촉보험사처리_일련번호 = H.해촉보험사처리_일련번호
	WHERE	(CASE WHEN @일자구분 = 'A' 
				  THEN A.신청일자  -- A : 신청일자 , B : 해촉예정일
				  ELSE A.해촉예정일 END) BETWEEN @조회시작일자 AND @조회종료일자
	AND		ISNULL(A.해촉대상보험사코드,'') LIKE @보험사코드 + '%'
	AND		ISNULL(A.등록구분,'') LIKE @등록구분 + '%'
--	AND		ISNULL(A.사업단_처리상태,'') LIKE @사업단처리상태 + '%'
--	AND		ISNULL(A.본사_처리상태,'') LIKE @본사처리상태 + '%'
	AND		CASE WHEN @본사처리상태 = 'T' THEN ISNULL(a.본사_처리상태,'') ELSE '1'	END
	=		CASE WHEN @본사처리상태 = 'T' THEN '' ELSE '1'	END
	AND		CASE WHEN @사원코드 = '' THEN '1' ELSE A.해촉대상사원코드	END
	=		CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드	END
	AND		CASE	WHEN ISNULL(@신청상태구분,'') = ''
					THEN
						'1'
					ELSE
						CASE	WHEN ISNULL(@신청상태구분,'') = 'HU261'
								THEN
									A.사업단_처리상태
								ELSE
									A.본사_처리상태
								END
					END
	=		CASE	WHEN ISNULL(@신청상태구분,'') = ''
					THEN
						'1'
					ELSE
						ISNULL(@신청상태,'')
					END
	ORDER BY 순서3, 신청일자 DESC

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
