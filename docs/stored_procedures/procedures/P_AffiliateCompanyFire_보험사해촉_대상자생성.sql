-- =============================================
-- Author:		김정기
-- Create date: 2019.11.21
-- Description:	

-- exec P_AffiliateCompanyFire_보험사해촉_조회 '0000000000','A','20190101','20191231','','','ADMIN'
  
-- exec P_AffiliateCompanyFire_보험사해촉_조회 '0000000000','A','20191101','20191121','','','admin'

-- exec P_AffiliateCompanyFire_보험사해촉_조회 N'0000000000',N'A',N'20000101',N'99991231',N'ISR107',N'',N'admin'

-- exec P_AffiliateCompanyFire_보험사해촉_조회 N'0000000000',N'A',N'20000101',N'99991231',N'ISR209',N'',N'admin','',''
-- =============================================
CREATE PROCEDURE [dbo].[P_AffiliateCompanyFire_보험사해촉_대상자생성]
	@점포코드			VARCHAR(10) = ''
	,@일자구분			VARCHAR(1) = '' -- A : 신청일자 , B : 해촉예정일
	,@조회시작일자		VARCHAR(8) = ''
	,@조회종료일자		VARCHAR(8) = ''
	,@보험사코드		VARCHAR(8) = ''
	,@등록구분			VARCHAR(2) = ''
	,@등록사원코드		VARCHAR(10) = ''
	,@사원코드			VARCHAR(10) = ''
	,@사업단처리상태	VARCHAR(3) = ''
	,@본사처리상태		VARCHAR(3) = ''
AS
BEGIN

	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


	-- 보험사코드가 전체일때 불가 시간너무 오래걸림
	IF ISNULL(@보험사코드,'') <> ''
	BEGIN
		SELECT	A.사원코드
				, CASE WHEN LEFT(B.보험사코드,4) = 'ISR1' THEN G.생보협회보험사 ELSE G.손보협회보험사 END AS 협회등록보험사
				, CASE WHEN LEFT(B.보험사코드,4) = 'ISR2' THEN G.생보자격구분 ELSE G.손보자격구분 END AS 협회등록자격
				, B.수금이관대상자_사원코드
				, B.수금이관대상자_사용인코드
				, B.수금이관_계약건수
				, B.전권이관여부
				, B.보험사코드
				, D.사용인코드 AS 해촉대상사용인코드
				, D.위촉일자   AS 해촉대상사용인위촉일자
				, D.해촉일자   AS 해촉대상사용인해촉일자
		INTO	#TMP_퇴사사원 --drop table #TMP_퇴사사원
		FROM	사원_해촉자관리 AS A
		LEFT OUTER JOIN
				사원_해촉자관리_상세 AS B
		ON		A.해촉일련번호 = B.해촉일련번호
		AND		A.사원코드 = B.해촉사원코드
		LEFT OUTER JOIN
				사원마스터 AS C
		ON		A.사원코드 = C.사원코드
		LEFT OUTER JOIN
				사원_상세2 AS G
		ON		A.사원코드 = G.사원코드
		LEFT OUTER JOIN 
				사원_사용인코드 AS D
		ON		B.해촉사원코드 = D.사원코드
		AND		B.보험사코드 = D.보험사코드
		AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN D.위촉일자 AND D.해촉일자
		WHERE	B.보험사코드 = @보험사코드
		AND		LEFT(A.사업단_승인일자,4) BETWEEN LEFT(@조회시작일자,4) AND LEFT(@조회종료일자,4)
		AND		A.사업단_처리상태 = '02'
		AND		A.해촉구분 IN ('01','03','04')


		-- 비교한뒤 동일한 데이터 삭제
		DELETE	B
		FROM	사원_해촉자관리_보험사 AS A
		INNER JOIN
				#TMP_퇴사사원 AS B
		ON		A.해촉대상사원코드 = B.사원코드
		AND		A.해촉대상보험사코드 = B.보험사코드

		--삭제후 인서트
		INSERT INTO 사원_해촉자관리_보험사 (
			해촉대상사원코드
			, 해촉대상보험사코드
			, 해촉대상사용인코드
			, 해촉대상사용인위촉일자
			, 해촉대상사용인해촉일자
			, 등록구분
			, 신청일자
			, 보험사수금이관대상자_사원코드
			, 보험사수금이관대상자_사용인코드
			, 보험사수금이관대상자_계약건수
			, 보험사수금이관대상자_전권이관여부
			, 보험사수금이관대상자_변액자격
			, 해촉예정일
			, 사업단_처리상태
			, 등록사원코드
			, 등록일자
		) 
		SELECT	A.사원코드
				, A.보험사코드
				, A.해촉대상사용인코드
				, A.해촉대상사용인위촉일자
				, A.해촉대상사용인해촉일자
				, '01'	AS 등록구분 -- 01 : 해촉대상자 , 02 : 수기등록
				,CONVERT(VARCHAR(8),GETDATE(),112) AS 신청일자
				, A.수금이관대상자_사원코드
				, A.수금이관대상자_사용인코드
				, A.수금이관_계약건수
				, A.전권이관여부
				, C.변액자격
				, ''	AS 해촉예정일
				, '01'	AS 사업단_처리상태 -- 01 : 신청
				, @등록사원코드 AS 등록사원코드
				, GETDATE() AS 등록일자
		FROM	#TMP_퇴사사원 AS A
		LEFT OUTER JOIN
				사원_해촉자관리_보험사 AS B
		ON		A.사원코드 = B.해촉대상사원코드
		AND		A.보험사코드 = B.해촉대상보험사코드
		LEFT OUTER JOIN
				사원마스터 AS C
		ON		A.수금이관대상자_사원코드 = C.사원코드
	END
	
	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
