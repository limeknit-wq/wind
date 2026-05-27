/*========================================================*/
-- 작성일   :   2019.12.05
-- 작성자   :   김정기
-- 수정자   :   김정기
-- 설명     :   보험사소속이동신청_팝업 - 사원검색
-- 변경이력 :	
-- 계산방식 :   

-- EXEC P_boheomsaOrgMove_p01_사원검색 'NULL','NULL','0000000000','ISR101'
-- EXEC P_boheomsaOrgMove_p01_사원검색 'undefined',N'undefined',N'0000000003',N'ISR101'

-- EXEC P_boheomsaOrgMove_p01_사원검색 NULL,NULL,NULL,N'ISR101',N'1'
/*========================================================*/
CREATE proc [dbo].[P_boheomsaOrgMove_p01_사원검색]
	@사원코드		VARCHAR(10) = ''
	,@사원명		VARCHAR(30) = ''
	,@점포코드		VARCHAR(30) = ''
	,@보험사코드	VARCHAR(10) = ''
	,@신청일련번호	INT = 0
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
   
	IF (ISNULL(@점포코드,'') = '' ) SET @점포코드 = '0000000000'
	IF (ISNULL(@사원코드,'') = '' ) SET @사원코드 = ''
	IF (ISNULL(@사원명,'') = '' )   SET @사원명 = ''
	IF (ISNULL(@보험사코드,'') = '' ) SET @보험사코드 = ''


	--IF @신청일련번호 <> 0
	--BEGIN
	--
	--	SELECT	A.일련번호
	--			, A.신청일련번호
	--			, A.신청일자
	--			, B.채널명					AS CHANNEL_NM
	--			, B.본부명					AS BONBU_NM
	--			, B.지사명					AS JISA_NM
	--			, B.지점명					
	--			, B.팀명
	--			, A.사원코드				AS NO_EMP
	--			, B.사원명					AS NM_KORNAME
	--			, B.주민번호				AS JUMIN_NUM
	--			, C.사용인코드				AS USER_CD
	--			, B.재직구분				AS JAEJIG_CD
	--			, B.재직구분명				AS JAEJIG_NM
	--			, B.직책코드_new			AS POSITION_CD
	--			, B.직책명_new				AS POSITION_NM
	--			, A.현소속지점코드
	--			, D.점포명 AS 현소속지점명
	--			, A.변경후지점코드
	--			, E.점포명 AS 변경후지점명
	--			, A.동일사업단여부
	--			, A.동일사업단사유
	--			, A.진행상태
	--			, A.진행처리일자
	--			, A.처리내용
	--			, CONVERT(VARCHAR(10),'') AS 보험사코드
	--	FROM	사원_보험사소속이동상세 AS A
	--	INNER JOIN
	--			사원마스터V AS B	
	--	ON		A.사원코드 = B.사원코드 
	--	LEFT OUTER JOIN 
	--			사원_사용인코드 AS C (NOLOCK)
	--	ON		A.사원코드 = C.사원코드
	--	AND		C.보험사코드 = 'ISR101'
	--	AND		CONVERT(VARCHAR(8), GETDATE(),112) BETWEEN C.위촉일자 AND C.해촉일자
	--	LEFT OUTER JOIN
	--			점포마스터 AS D
	--	ON		A.현소속지점코드 = D.점포코드
	--	LEFT OUTER JOIN
	--			점포마스터 AS E
	--	ON		A.변경후지점코드 = E.점포코드
	--	WHERE	A.신청일련번호 = @신청일련번호
	--END

		SELECT	0 AS CHK
				, A.사업단					AS CHANNEL_CD
				, A.사업단명				AS CHANNEL_NM
				, A.본부					AS BONBU_CD
				, A.본부명					AS BONBU_NM
				, A.지점				    AS JISA_CD
				, A.지점명        			AS JISA_NM
				, A.재직구분				AS JAEJIG_CD
				, A.재직구분명				AS JAEJIG_NM
				, A.직책코드_new			AS POSITION_CD
				, A.직책명_new				AS POSITION_NM
				, A.사원코드				AS NO_EMP
				, A.사원명					AS NM_KORNAME
				, GG.사용인코드				AS USER_CD
				, A.주민번호				AS JUMIN_NUM
				, CONVERT(VARCHAR(10), '')	AS AFTER_JISA_CD
				, CONVERT(VARCHAR(10), '')	AS AFTER_JISA_NM
		FROM	사원마스터V AS A
		INNER JOIN
				dbo.F_ORG_TopDown_현시점(@점포코드) AS b 
		ON		A.직상점포코드 = B.점포코드
		INNER JOIN
				사원_사용인코드 AS GG 
		ON		GG.보험사코드	= @보험사코드
		AND		A.사원코드		= GG.사원코드 
		AND		CONVERT(VARCHAR(8),GETDATE(),112) BETWEEN GG.위촉일자 AND GG.해촉일자
		WHERE	A.사원코드	LIKE @사원코드 + '%'
		AND		A.사원명	LIKE @사원명 + '%'
	--			CASE WHEN @사원코드 = '' THEN '1' ELSE A.사원코드	END
	--	=		CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드	END
	--	AND		CASE WHEN @사원명	= '' THEN '1' ELSE A.사원명		END
	--	=		CASE WHEN @사원명	= '' THEN '1' ELSE @사원명		END


	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END

