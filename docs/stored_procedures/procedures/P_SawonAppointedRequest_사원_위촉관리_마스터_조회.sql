
-- =============================================
-- Author:		오종민
-- Create date: 2018.04.04
-- Description:	사원 위촉관리 마스터 조회 (팝업) : 기본적으로 신청기간에 유효한 리스트만 가져옴

-- MegaNet 신전산 이관
-- exec P_SawonAppointedRequest_사원_위촉관리_마스터_조회	N'202003',N'202003',NULL,N'',NULL,NULL
--select * from 사원_인사일정표 where 일정구분 = 'A'
-- =============================================
CREATE PROCEDURE [dbo].[P_SawonAppointedRequest_사원_위촉관리_마스터_조회](
	@위촉시작년월	varchar(6)	= ''
	, @위촉종료년월	varchar(6)	= ''
	, @보험사구분	varchar(10)	= ''
	, @보험사코드	varchar(10)	= ''
	, @위촉접수명	varchar(100)	= ''
	, @조회구분		varchar(1)	= ''
)
AS
BEGIN
	SET NOCOUNT ON;

    DECLARE
        @S일정구분 VARCHAR(1) = ''

    -- 2020-03-13 이후 인사조직 > 인사관리 > 업로드관리(본사) > 인사일정관리 프로그램에서도 데이터 업로드
    -- SELECT * FROM SY_HRCODE WHERE CL_CODE = 'HU267'
    SET @S일정구분 = 'A' -- 위촉


	SELECT	@보험사구분	= ISNULL(@보험사구분, '')
	SELECT	@보험사코드	= ISNULL(@보험사코드, '')
	SELECT	@조회구분	= ISNULL(@조회구분, '')
	SELECT	@위촉접수명	= ISNULL(@위촉접수명, '')

    SELECT  CD_CODE AS 보험사코드
            ,NM_CODE AS 보험사명
            ,CASE STR_RELATION2
                WHEN 'L' THEN '생보'
                WHEN 'N' THEN '손보'
                ELSE ''
            END AS 보험사구분
    INTO    #TMP_보험사코드
    FROM    SY_HRCODE (NOLOCK)
    WHERE   CL_CODE = 'IS01'
    AND     YN_USE = 'T'

	SELECT	A.일련번호
			,A.일정구분
            ,A.일정년월		AS 위촉년월
            ,A.보험사코드
			--,B.보험사명
			--,B.보험사구분
            ,A.차수			AS 위촉차수
			,A.처리일자		AS 위촉일자
			,신청시작일자
			,신청종료일자
            ,A.접수명		AS 위촉접수명
            , A.비고
	INTO	#사원_위촉관리_마스터  --	drop table #사원_위촉관리_마스터
	FROM	사원_인사일정표 AS A (nolock) -- 사원_위촉관리_마스터
    INNER JOIN
            #TMP_보험사코드 AS B (nolock)
    ON      A.보험사코드 = B.보험사코드
    AND     A.일정구분 = @S일정구분
	WHERE	A.일정년월 BETWEEN @위촉시작년월 AND @위촉종료년월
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
	
	IF @조회구분 = '1'
	BEGIN
		--SELECT	일련번호, 위촉년월, 보험사코드, 보험사명, 보험사구분, 위촉차수, 위촉접수명, 위촉일자, 신청시작일자, 신청종료일자, 비고
		SELECT	일련번호, 위촉년월, 보험사코드, 위촉차수, 위촉접수명, 위촉일자, 신청시작일자, 신청종료일자, 비고
		FROM	#사원_위촉관리_마스터
		ORDER BY 위촉년월,위촉차수,보험사코드
	END
	ELSE
	BEGIN
		--SELECT	일련번호, 위촉년월, 보험사코드, 보험사명, 보험사구분, 위촉차수, 위촉접수명, 위촉일자, 신청시작일자, 신청종료일자, 비고
		SELECT	일련번호, 위촉년월, 보험사코드, 위촉차수, 위촉접수명, 위촉일자, 신청시작일자, 신청종료일자, 비고
		FROM	#사원_위촉관리_마스터
		-- WHERE	위촉년월 BETWEEN @위촉시작년월 AND @위촉종료년월
		WHERE	CONVERT(VARCHAR(8), GETDATE(), 112) BETWEEN 신청시작일자 AND 신청종료일자
		ORDER BY 위촉년월,위촉차수,보험사코드
	END
END
