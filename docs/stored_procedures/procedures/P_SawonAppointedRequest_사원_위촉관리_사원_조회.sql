
-- =============================================
-- Author:		오종민
-- Create date: 2018.04.03
-- Description:	위촉 사원 리스트 조회 (사원 상세정보를 포함한 기본정보만 조회)

/*
 * 구 -> 신전산 컨버트작업
*/

-- exec P_SawonAppointedRequest_사원_위촉관리_사원_조회 '', '', '', '', '201803', '201804'
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonAppointedRequest_사원_위촉관리_사원_조회](
	@점포코드		VARCHAR(10)		= ''
	--, @본부코드		VARCHAR(10)		= ''
	--, @지사코드		VARCHAR(10)		= ''
	--, @지점코드		VARCHAR(10)		= ''
	, @사원코드		VARCHAR(10)		= ''
	, @위촉시작년월	VARCHAR(6)		= ''
	, @위촉종료년월	VARCHAR(6)		= ''
	, @보험사구분	VARCHAR(10)		= ''
	, @보험사코드	VARCHAR(10)		= ''
	, @위촉접수명	VARCHAR(100)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

	--SELECT	@본부코드	= CASE WHEN ISNULL(@본부코드, '') IN ('00000', '') THEN '' ELSE @본부코드 END
	--SELECT	@지사코드	= CASE WHEN ISNULL(@지사코드, '') IN ('00000', '') THEN '' ELSE @지사코드 END
	--SELECT	@지점코드	= CASE WHEN ISNULL(@지점코드, '') IN ('00000', '') THEN '' ELSE @지점코드 END
	SELECT	@사원코드	= CASE WHEN ISNULL(@사원코드, '') IN ('00000', '') THEN '' ELSE @사원코드 END
	SELECT	@보험사구분	= ISNULL(@보험사구분, '')
	SELECT	@보험사코드	= ISNULL(@보험사코드, '')
	SELECT	@위촉접수명	= ISNULL(@위촉접수명, '')

	SELECT	SW.사업단													AS 본부코드
			, SW.사업단명												AS 본부명
			, SW.본부													AS 지사코드
			, SW.본부명													AS 지사명
			, SW.지점													AS 지점코드
			, SW.지점명													AS 지점명
			, SW.사원코드												AS 사원코드
			, SW.사원명													AS 사원명
			, SW.재직구분명												AS 재직구분	
			
			, 협회.협회등록여부											AS 협회등록유무
			, 협회.생보협회보험사									    AS 협회등록보험사
			, 협회.생보협회등록일자										AS 협회등록일자

			, SW.주민번호												AS 주민번호
			, SW.휴대폰													AS 핸드폰
            , SW.현주소우편번호											AS 우편번호
            , SW. 현주소1                                               AS 주소
            , SW. 현주소2                                               AS 상세주소
			, SW.이메일													AS 이메일
            , SW.사원명_영문                                            AS 영문명
            , SW.외국인여부                                             AS 내외국인
			-- , SW.나라명												AS 국적명

            ,협회.생보협회경력여부 AS 경력구분
            ,협회.생보자격구분 AS 자격구분
            ,SW.변액자격 AS 변액유무
            ,SW.변액일자 AS 변액취득일자
            ,SW.변액번호 AS 변액자격번호
            ,SW.변액자격증종류 AS 변액자격증종류
	FROM	사원마스터V AS SW (NOLOCK)
	INNER JOIN
			F_ORG_TOPDOWN(@점포코드) AS DT
	ON		SW.직상점포코드 = DT.점포코드
	INNER JOIN (
		SELECT	DISTINCT 사원코드
		FROM	사원_위촉관리_신청 AS D
				INNER JOIN 사원_인사일정표 AS M
				ON D.신청일련번호 = M.일련번호

				INNER JOIN SY_HRCODE AS INSU (nolock)
				ON M.보험사코드 = INSU.CD_CODE
                AND INSU.CL_CODE = 'IS01'
				-- AND INSU.비고 = '1'
		WHERE	M.일정년월 BETWEEN @위촉시작년월 AND @위촉종료년월
		/*
        AND		CASE	WHEN @보험사코드 <> ''
						THEN
							M.보험사코드
						ELSE
							CASE	WHEN @보험사구분 IN ('생보', '손보')
									THEN
										INSU.보험사구분
									ELSE
										'1'
									END
						END
		=		CASE	WHEN @보험사코드 <> ''
						THEN
							@보험사코드
						ELSE
							CASE	WHEN @보험사구분 IN ('생보', '손보')
									THEN
										@보험사구분
									ELSE
										'1'
									END
						END
        */
		AND		M.접수명 LIKE @위촉접수명 + '%'	
	) AS S
	ON SW.사원코드 = S.사원코드
    LEFT OUTER JOIN
            사원_상세2 AS 협회 (NOLOCK)
    ON      SW.사원코드 = 협회.사원코드
	WHERE	SW.사원코드 NOT IN ('130001', 'adm1n', 'AMEGA')
    --AND		CASE WHEN @본부코드 = '' THEN '1' ELSE SW.사업단	END
	--=		CASE WHEN @본부코드 = '' THEN '1' ELSE @본부코드	END
	--AND		CASE WHEN @지사코드 = '' THEN '1' ELSE SW.본부	END
	--=		CASE WHEN @지사코드 = '' THEN '1' ELSE @지사코드	END
	--AND		CASE WHEN @지점코드 = '' THEN '1' ELSE SW.지점	END
	--=		CASE WHEN @지점코드 = '' THEN '1' ELSE @지점코드	END
	AND		CASE WHEN @사원코드 = '' THEN '1' ELSE SW.사원코드	END
	=		CASE WHEN @사원코드 = '' THEN '1' ELSE @사원코드	END
	ORDER BY SW.사업단, SW.본부, SW.지점, SW.사원코드
END