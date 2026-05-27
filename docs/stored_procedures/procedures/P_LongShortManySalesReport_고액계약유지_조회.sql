-- =============================================
-- Author:		박지영
-- Create date: 2020 01 7
-- Description:	집중관리 고액계약유지 조회

-- select * from 리스크_고액계약미유지V where 사유서파일명 like '%사유서%'

-- EXEC dbo.P_LongShortManySalesReport_고액계약유지_조회 '0000000000','','','202001' ,'','','','','ISR103','110395360','','',''
-- =============================================

-- 생성
CREATE PROCEDURE [dbo].[P_LongShortManySalesReport_고액계약유지_조회]
(
	@점포코드			VARCHAR(10)	= ''
	, @시작일자			VARCHAR(8)	= ''
	, @종료일자			VARCHAR(8)	= ''
	, @기준년월			VARCHAR(8)	= ''
	, @진행상태			VARCHAR(10)	= ''
	, @관련사원코드		VARCHAR(10)	= ''
	, @관심계약여부		VARCHAR(10)	= ''
	, @인사유의자여부	VARCHAR(10)	= ''
	, @보험사코드		VARCHAR(10)	= ''
	, @증권번호			VARCHAR(30)	= ''
	, @사유서파일명		VARCHAR(100)	= ''
	, @자기계약여부		VARCHAR(10)	= ''
	, @패널티			INT	= ''
)   
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	IF @진행상태 = '99' 
	BEGIN

		SELECT   기준년월
				,A.진행상태
				,A.관심계약여부
				,A.인사유의자여부
				,A.사유서파일명
				,A.사유서경로
				,A.자동추출결과
				,A.자기계약여부
				,A.패널티
				,A.전전월미유지여부 AS 전전월고액미유건여부
				,A.전월미유지여부 AS 직전월고액미유건여부
				,A.RMS등급
			
				,A.사업단	AS 사업단코드
				,B.사업단명 AS 사업단
				,A.지점	AS 지점코드
				,B.지점명 AS 지점
				,A.관련사원코드 AS 사원코드
				,A.사원명
				,A.입사일자 AS 입사일
				,A.퇴직일자 AS 퇴사일
				,A.보험사코드
				,A.증권번호
				,A.보종코드 AS 보종
				,A.원보험료 AS 보험료
				,A.최종납입회차 AS 회차
				,A.계약자명 AS 계약자
				,A.주피보험자명 AS 피보험자
				,A.최종납입월도 AS 최종납입월
				,A.계약상태명 AS 계약상태
				,A.수납상태 AS 수금상태
				,A.계약일자 AS 계약일
				,A.소멸년월
				,A.납입주기
				,A.상품명
				,A.모집_사원명 AS 모집인
				,A.모집사원코드
				,A.수금_사원명 AS 수금인
				,A.수금사원코드

                , (CASE
                       WHEN D.STR_RELATION2 = 'L' THEN '생보' 
                       ELSE '손보'
                   END) AS 생손보구분
                , ISNULL(E.STR_RELATION1, '') AS 계약구분
                , ISNULL(E.STR_RELATION3, '') AS 중분류
                , ISNULL(E.STR_RELATION4, '') AS 소분류
                , ISNULL(E.STR_RELATION5, '') AS 상품종류
			
				,0 AS CHK
		FROM    리스크_고액계약미유지V AS A (NOLOCK)
		INNER JOIN
				사원마스터V AS B (NOLOCK)
		ON		A.관련사원코드 = B.사원코드
		INNER JOIN 
				F_ORG_TOPDOWN(@점포코드) AS OG 
		ON		A.직상점포코드 = OG.점포코드 
        LEFT OUTER JOIN -- 보험사정보
                SY_HRCODE AS D (NOLOCK)
        ON      D.CL_CODE = 'IS01'
        AND     D.CD_CODE = A.보험사코드
        LEFT OUTER JOIN -- 보종
                SY_HRCODE AS E (NOLOCK)
        ON      E.CL_CODE = 'IS22'
        AND     E.CD_CODE = A.보종코드
		WHERE	기준년월 = @기준년월
		AND		A.소멸년월 BETWEEN @시작일자 AND @종료일자
		AND		A.관련사원코드 LIKE @관련사원코드 + '%'
		AND		A.보험사코드 LIKE @보험사코드 +'%'
		AND		A.증권번호 LIKE	'%'+@증권번호 +'%'
		AND		A.진행상태 <> '04' --본사승인
		AND (	CASE WHEN ISNULL(@자기계약여부,'')='' THEN 'A'
				ELSE A.자기계약여부
				END
		) = (	CASE WHEN ISNULL(@자기계약여부,'')='' THEN 'A'
				ELSE @자기계약여부
				END
		)
		AND (
				(@사유서파일명 = '1' AND ISNULL(A.사유서파일명,'') <> '')
				OR 
				(@사유서파일명 = '2' AND ISNULL(A.사유서파일명,'') = '')
				OR
				(ISNULL(@사유서파일명,'') = '' AND 1=1)
		)
		AND (
				(@패널티 = '1' AND A.패널티 <> 0)
				OR 
				(@패널티 = '2' AND A.패널티 = 0)
				OR
				(ISNULL(@패널티,'') = '' AND 1=1)
		)
		AND (
				(@관심계약여부 = '1' AND A.관심계약여부 = 'Y')
				OR 
				(@관심계약여부 = '2' AND ISNULL(A.관심계약여부,'') <> 'Y')
				OR
				(ISNULL(@관심계약여부,'') = '' AND 1=1)
		)
		AND	(
				(@인사유의자여부 = '1' AND 인사유의자여부 = 'Y')
				OR
				(@인사유의자여부 = '2' AND ISNULL(인사유의자여부, '') <> 'Y')
				OR
				(ISNULL(@인사유의자여부,'') = '' AND 1=1)
		)

		ORDER BY OG.순서3
		
	END

	ELSE BEGIN
	-- 기존 조회 쿼리...
	SELECT  기준년월,A.진행상태
			, A.관심계약여부
			, A.인사유의자여부
			, A.사유서파일명
			, A.사유서경로
			, A.자동추출결과
			, A.자기계약여부
			, A.패널티
			, A.전전월미유지여부 AS 전전월고액미유건여부
			, A.전월미유지여부 AS 직전월고액미유건여부
			, A.RMS등급
			
			, A.사업단	AS 사업단코드
			, B.사업단명 AS 사업단
			, A.지점	AS 지점코드
			, B.지점명 AS 지점
			, A.관련사원코드 AS 사원코드
			, A.사원명
			, A.입사일자 AS 입사일
			, A.퇴직일자 AS 퇴사일

			, A.보험사코드
			, A.증권번호
			, A.보종코드 AS 보종
			, A.원보험료 AS 보험료
			, A.최종납입회차 AS 회차
			, A.계약자명 AS 계약자
			, A.주피보험자명 AS 피보험자
			, A.최종납입월도 AS 최종납입월
			, A.계약상태명 AS 계약상태
			, A.수납상태 AS 수금상태
			, A.계약일자 AS 계약일
			, A.소멸년월
			, A.납입주기
			, A.상품명
			, A.모집_사원명 AS 모집인
			, A.모집사원코드
			, A.수금_사원명 AS 수금인
			, A.수금사원코드

            , (CASE
                   WHEN D.STR_RELATION2 = 'L' THEN '생보' 
                   ELSE '손보'
               END) AS 생손보구분
            , ISNULL(E.STR_RELATION1, '') AS 계약구분
            , ISNULL(E.STR_RELATION3, '') AS 중분류
            , ISNULL(E.STR_RELATION4, '') AS 소분류
            , ISNULL(E.STR_RELATION5, '') AS 상품종류
			
			, 0 AS CHK

	FROM 리스크_고액계약미유지V  AS A (NOLOCK)
	INNER JOIN
			사원마스터V AS B (NOLOCK)
	ON		A.관련사원코드 = B.사원코드
	INNER JOIN 
			F_ORG_TOPDOWN(@점포코드) OG 
	ON		A.직상점포코드 = OG.점포코드 
	LEFT OUTER JOIN -- 보험사정보
                SY_HRCODE AS D (NOLOCK)
    ON      D.CL_CODE = 'IS01'
    AND     D.CD_CODE = A.보험사코드
    LEFT OUTER JOIN -- 보종
            SY_HRCODE AS E (NOLOCK)
    ON      E.CL_CODE = 'IS22'
    AND     E.CD_CODE = A.보종코드
	WHERE	기준년월 = @기준년월
	AND		A.소멸년월 BETWEEN @시작일자 AND @종료일자
	AND		A.관련사원코드 LIKE @관련사원코드 + '%'
	AND		A.보험사코드 LIKE @보험사코드 +'%'
	AND		A.증권번호 LIKE	'%'+@증권번호 +'%'
	AND		A.진행상태 LIKE @진행상태 + '%'
	AND (	CASE WHEN ISNULL(@자기계약여부,'')='' THEN 'A'
			ELSE A.자기계약여부
			END
	) = (	CASE WHEN ISNULL(@자기계약여부,'')='' THEN 'A'
			ELSE @자기계약여부
			END
	)
	AND (
			(@사유서파일명 = '1' AND ISNULL(A.사유서파일명,'') <> '')
			OR 
			(@사유서파일명 = '2' AND ISNULL(A.사유서파일명,'') = '')
			OR
			(ISNULL(@사유서파일명,'') = '' AND 1=1)
	)
	AND (
			(@패널티 = '1' AND A.패널티 <> 0)
			OR 
			(@패널티 = '2' AND A.패널티 = 0)
			OR
			(ISNULL(@패널티,'') = '' AND 1=1)
	)
	AND (
			(@관심계약여부 = '1' AND A.관심계약여부 = 'Y')
			OR 
			(@관심계약여부 = '2' AND ISNULL(A.관심계약여부,'') <> 'Y')
			OR
			(ISNULL(@관심계약여부,'') = '' AND 1=1)
	)
	AND	(
			(@인사유의자여부 = '1' AND 인사유의자여부 = 'Y')
			OR
			(@인사유의자여부 = '2' AND ISNULL(인사유의자여부, '') <> 'Y')
			OR
			(ISNULL(@인사유의자여부,'') = '' AND 1=1)
	)
	
	ORDER BY OG.순서3

	END

	SET TRANSACTION ISOLATION LEVEL READ COMMITTED;


end

