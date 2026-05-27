
-- =============================================
-- Author:		오종민
-- Create date: 2018.03.22
-- Description:	사원 위촉관리 마스터 조회

-- MegaNet 신전산 이관

-- exec P_SawonAppointedRequestPgm_사원_위촉관리_마스터_조회 '201805', '201805', '', '', ''
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonAppointedRequestPgm_사원_위촉관리_마스터_조회](
	@위촉시작년월	varchar(6)		= ''
	, @위촉종료년월	varchar(6)		= ''
	, @보험사구분	varchar(10)		= ''
	, @보험사코드	varchar(10)		= ''
	, @위촉접수명	varchar(100)	= ''

	, @점포코드		varchar(10)		= ''
	--, @본부코드		varchar(20)		= ''
	--, @지사코드		varchar(20)		= ''
	--, @지점코드		varchar(20)		= ''
	--, @팀코드		varchar(20)		= ''
)
AS
BEGIN
	SET NOCOUNT ON;

    DECLARE
        @S일정구분 VARCHAR(1) = ''

    -- 2020-03-13 이후 인사조직 > 인사관리 > 업로드관리(본사) > 인사일정관리 프로그램에서도 데이터 업로드
    -- SELECT * FROM SY_HRCODE WHERE CL_CODE = 'HU267'
    SET @S일정구분 = 'A' -- 위촉

	SELECT @보험사구분	= ISNULL(@보험사구분, '')
	SELECT @보험사코드	= ISNULL(@보험사코드, '')
	SELECT @위촉접수명	= ISNULL(@위촉접수명, '')

	--SELECT @본부코드	= CASE WHEN ISNULL(@본부코드, '')	IN ('', '00000') THEN '' ELSE @본부코드	END
	--SELECT @지사코드	= CASE WHEN ISNULL(@지사코드, '')	IN ('', '00000') THEN '' ELSE @지사코드	END
	--SELECT @지점코드	= CASE WHEN ISNULL(@지점코드, '')	IN ('', '00000') THEN '' ELSE @지점코드	END
	--SELECT @팀코드		= CASE WHEN ISNULL(@팀코드, '')		IN ('', '00000') THEN '' ELSE @팀코드	END

    SELECT  CD_CODE AS 보험사코드
            ,NM_CODE AS 보험사명
            , CASE B.STR_RELATION2
                WHEN 'L' THEN '생보'
                WHEN 'N' THEN '손보'
                ELSE ''
            END AS 보험사구분
    INTO    #TMP_보험사
    FROM    SY_HRCODE AS B (nolock)
    WHERE   CL_CODE = 'IS01'
    AND     B.YN_USE = 'T'

    /*
	-- 통계성 데이터 집계
	SELECT	신청일련번호
			, SUM(CASE WHEN 사업단_처리상태코드 = '01' THEN 1 ELSE 0 END) AS 신청수
			, SUM(CASE WHEN 사업단_처리상태코드 = '02' THEN 1 ELSE 0 END) AS 사업단_승인수
			, SUM(CASE WHEN 사업단_처리상태코드 = '04' THEN 1 ELSE 0 END) AS 사업단_반려수
			, COUNT(*) AS 총접수건
	INTO	#사원_위촉관리_신청
	FROM	사원_위촉관리_신청 AS A (NOLOCK)
	INNER JOIN 
			사원마스터v AS B (NOLOCK)
	ON		A.사원코드 = B.사원코드
	INNER JOIN
			F_ORG_TOPDOWN(@점포코드) AS DT
	ON		B.직상점포코드 = DT.점포코드
	--WHERE	CASE WHEN @본부코드 = '' THEN '1' ELSE B.사업단	END
	--=		CASE WHEN @본부코드 = '' THEN '1' ELSE @본부코드	END
	--
	--AND		CASE WHEN @지사코드 = '' THEN '1' ELSE B.본부	END
	--=		CASE WHEN @지사코드 = '' THEN '1' ELSE @지사코드	END
	--
	--AND		CASE WHEN @지점코드 = '' THEN '1' ELSE B.지점	END
	--=		CASE WHEN @지점코드	= '' THEN '1' ELSE @지점코드	END
	--
	--AND		CASE WHEN @팀코드	= '' THEN '1' ELSE B.팀		END
	--=		CASE WHEN @팀코드	= '' THEN '1' ELSE @팀코드		END
	GROUP BY 신청일련번호

	SELECT	A.일정년월 AS 위촉년월
            , A.보험사코드
            ,A.차수 AS 위촉차수
            ,A.접수명 AS 위촉접수명
            ,A.처리일자 AS 위촉일자
            , 신청시작일자
            , 신청종료일자
            , A.비고
			, ISNULL(신청수, 0) AS 신청수
            , ISNULL(사업단_승인수, 0) AS 사업단_승인수
            , ISNULL(사업단_반려수, 0) AS 사업단_반려수
            , ISNULL(총접수건, 0) AS 총접수건
			,A.일련번호
            ,B.보험사명
            ,B.보험사구분
	FROM	사원_인사일정표 AS A (nolock) -- 사원_위촉관리_마스터
			INNER JOIN #TMP_보험사 AS B (nolock)
			ON A.보험사코드 = B.보험사코드
            
			LEFT OUTER JOIN #사원_위촉관리_신청 AS C (NOLOCK)
			ON A.일련번호 = C.신청일련번호
	WHERE	A.일정구분 = @S일정구분
    AND     A.일정년월 BETWEEN @위촉시작년월 AND @위촉종료년월
	AND		CASE	WHEN @보험사코드 <> ''
					THEN
						A.보험사코드
					ELSE
						CASE	WHEN @보험사구분 IN ('생보', '손보')
								THEN
									B.보험사구분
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
	AND		A.접수명 LIKE '%' + @위촉접수명 + '%'
	ORDER BY A.일정년월,a.차수,A.보험사코드
    */

    -- 대상사원 산출 - 점포코드조건
    SELECT  A.사원코드
    INTO    #TMP_대상사원
    FROM    사원마스터V AS A (NOLOCK)
    INNER JOIN
            F_ORG_TOPDOWN(@점포코드) AS B
    ON      A.직상점포코드 = B.점포코드

    -- 통계성 데이터 집계
    SELECT  신청일련번호
            , SUM(CASE WHEN 사업단_처리상태코드 = '01' THEN 1 ELSE 0 END) AS 신청수
            , SUM(CASE WHEN 사업단_처리상태코드 = '02' THEN 1 ELSE 0 END) AS 사업단_승인수
            , SUM(CASE WHEN 사업단_처리상태코드 = '04' THEN 1 ELSE 0 END) AS 사업단_반려수
            , COUNT(*) AS 총접수건
    INTO    #사원_위촉관리_신청
    FROM    사원_위촉관리_신청 AS A (NOLOCK)
    INNER JOIN 
            #TMP_대상사원 AS B (NOLOCK)
    ON      A.사원코드 = B.사원코드
    GROUP BY 신청일련번호

    SELECT  A.일정년월 AS 위촉년월
            , A.보험사코드
            ,A.차수 AS 위촉차수
            ,A.접수명 AS 위촉접수명
            ,A.처리일자 AS 위촉일자
            , 신청시작일자
            , 신청종료일자
            , A.비고
            , ISNULL(신청수, 0) AS 신청수
            , ISNULL(사업단_승인수, 0) AS 사업단_승인수
            , ISNULL(사업단_반려수, 0) AS 사업단_반려수
            , ISNULL(총접수건, 0) AS 총접수건
            ,A.일련번호
            ,B.보험사명
            ,B.보험사구분
    FROM    사원_인사일정표 AS A (nolock) -- 사원_위촉관리_마스터
    INNER JOIN
            #TMP_보험사 AS B (nolock)
    ON      A.보험사코드 = B.보험사코드
    LEFT OUTER JOIN
            #사원_위촉관리_신청 AS C (NOLOCK)
    ON      A.일련번호 = C.신청일련번호
    WHERE   A.일정구분 = @S일정구분
    AND     A.일정년월 BETWEEN @위촉시작년월 AND @위촉종료년월
    AND     CASE
                WHEN @보험사코드 <> '' THEN A.보험사코드
                ELSE CASE WHEN @보험사구분 IN ('생보', '손보') THEN B.보험사구분 ELSE '1' END
            END
            = CASE
                WHEN @보험사코드 <> '' THEN @보험사코드 
                ELSE CASE WHEN @보험사구분 IN ('생보', '손보') THEN @보험사구분 ELSE '1' END
            END
    AND     A.접수명 LIKE '%' + @위촉접수명 + '%'
    ORDER BY A.일정년월,a.차수,A.보험사코드
END

