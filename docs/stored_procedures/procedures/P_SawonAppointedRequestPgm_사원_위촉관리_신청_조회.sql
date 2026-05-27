
-- =============================================
-- Author:		오종민
-- Create date: 2018.04.03
-- Description:	위촉 신청 리스트 조회

-- P_SawonAppointedRequestPgm_사원_위촉관리_신청_조회 '6',NULL,NULL,NULL,NULL,NULL,NULL
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonAppointedRequestPgm_사원_위촉관리_신청_조회](
	@신청일련번호	int			= 0
	, @점포코드		varchar(10)	= ''
	--, @본부코드		varchar(10)	= ''
	--, @지사코드		varchar(10)	= ''
	--, @지점코드		varchar(10)	= ''
	, @사원코드		varchar(10)	= ''
	, @신청상태구분	varchar(10)	= ''
	, @신청상태		varchar(10)	= ''
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S일정구분 VARCHAR(1) = ''

    -- 2020-03-13 이후 인사조직 > 인사관리 > 업로드관리(본사) > 인사일정관리 프로그램에서도 데이터 업로드
    -- SELECT * FROM SY_HRCODE WHERE CL_CODE = 'HU267'
    SET @S일정구분 = 'A' -- 위촉

    --SELECT	@본부코드 = CASE WHEN ISNULL(@본부코드, '') IN ('00000', '') THEN '' ELSE @본부코드 END
    --SELECT	@지사코드 = CASE WHEN ISNULL(@지사코드, '') IN ('00000', '') THEN '' ELSE @지사코드 END
    --SELECT	@지점코드 = CASE WHEN ISNULL(@지점코드, '') IN ('00000', '') THEN '' ELSE @지점코드 END
    SELECT	@사원코드 = CASE WHEN ISNULL(@사원코드, '') IN ('00000', '') THEN '' ELSE @사원코드 END
    SELECT	@신청상태구분 = CASE WHEN ISNULL(@신청상태구분, '') = '' THEN '' ELSE @신청상태구분 END
    SELECT	@신청상태 = CASE WHEN ISNULL(@신청상태, '') = '' THEN '' ELSE @신청상태 END
    
	SELECT	'0'								AS CHK
			, D.접수일련번호				AS 접수일련번호
			, D.신청일련번호				AS 신청일련번호
			, SW.사업단명					AS 본부명
			, SW.본부명						AS 지사명
			, SW.지점명						AS 지점명
			, D.사원코드					AS 사원코드
			, SW.사원명						AS 사원명
			, SW.재직구분명					AS 재직구분

			, M.보험사코드					AS 보험사코드
			, M.일정년월					AS 위촉년월
			, M.차수      					AS 위촉차수
			, M.처리일자					AS 위촉일자
            , SW.사원명_영문                AS 영문명
			, D.경력증명서제출여부			AS 경력증명서제출여부
            
            , 협회.협회등록여부											AS 협회등록유무
			, 협회.생보협회보험사									    AS 협회등록보험사
			, 협회.생보협회등록일자										AS 협회등록일자
			, D.보험사_지점코드				AS 보험사지점코드
			
            -- , (SELECT MAX(ISNULL(보험사지점명,'')) FROM 보험사지점상세 (NOLOCK) WHERE 관리지점코드 = D.보험사_지점코드) AS 보험사지점명
            , (SELECT MAX(ISNULL(보험사지점명,'')) FROM 점포_원수사등록지사코드 (NOLOCK) WHERE 점포코드 = D.보험사_지점코드) AS 보험사지점명
            
            
			, D.지점장코드					AS 지점장코드
			, SWJ.사원명					AS 지점장명

			, SW.주민번호					AS 주민번호
			, SW.휴대폰						AS 핸드폰
            , SW.현주소우편번호             AS 우편번호
            , SW.현주소1                    AS 주소
            , SW.현주소2                    AS 상세주소
			, SW.이메일						AS 이메일

			-- , SW.내외국인
			-- , SW.나라명						AS 국적명

            ,협회.생보협회경력여부 AS 경력구분
            ,협회.생보자격구분 AS 자격구분

			, D.변액신청여부 AS 변액신청여부
            ,SW.변액자격 AS 변액유무
            ,SW.변액일자 AS 변액취득일자
            ,SW.변액번호 AS 변액자격번호
            ,SW.변액자격증종류 AS 변액자격증종류
			-- , SW.변액유무_상세				AS 
			, D.사업단_처리상태코드			AS 사업단처리상태
			, D.사업단_처리내용				AS 사업단처리내용
			, D.본사_처리상태코드			AS 본사처리상태
			, D.본사_처리내용				AS 본사처리내용
			, D.비고						AS 비고
			, D.협회신청유무
            , D.신청자격
			, SW.협회고유번호				AS 협회고유번호 -- 20231121 추가 요청
	FROM	사원_위촉관리_신청 AS D (NOLOCK)
	LEFT OUTER JOIN 
			사원마스터V AS SW (NOLOCK)
	ON		D.사원코드 = SW.사원코드
	INNER JOIN
			F_ORG_TOPDOWN(@점포코드) AS DT
	ON		SW.직상점포코드 = DT.점포코드
	LEFT OUTER JOIN 
			사원마스터V AS SWJ (NOLOCK)
	ON		D.지점장코드 = SWJ.사원코드
	INNER JOIN 
			사원_인사일정표 AS M (NOLOCK) -- 사원_위촉관리_마스터
	ON		D.신청일련번호 = M.일련번호
    AND     M.일정구분 = @S일정구분
    LEFT OUTER JOIN
            사원_상세2 AS 협회 (NOLOCK)
    ON      SW.사원코드 = 협회.사원코드
	WHERE	D.신청일련번호 = @신청일련번호
	--AND		CASE WHEN @본부코드 = '' THEN '1' ELSE SW.사업단	END
	--=		CASE WHEN @본부코드 = '' THEN '1' ELSE @본부코드	END
	--AND		CASE WHEN @지사코드 = '' THEN '1' ELSE SW.본부	END
	--=		CASE WHEN @지사코드 = '' THEN '1' ELSE @지사코드	END
	--AND		CASE WHEN @지점코드 = '' THEN '1' ELSE SW.지점	END
	--=		CASE WHEN @지점코드 = '' THEN '1' ELSE @지점코드	END
	AND		CASE WHEN @사원코드 = '' THEN '1' ELSE D.사원코드	END
	=		CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드	END
	AND		CASE WHEN @신청상태구분 = '' THEN '1' ELSE (CASE WHEN @신청상태구분 = 'HU273' THEN D.사업단_처리상태코드 ELSE D.본사_처리상태코드 END) END
    =       CASE WHEN @신청상태구분 = '' THEN '1' ELSE @신청상태 END
END
