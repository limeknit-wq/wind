-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION


/* ============================================================ */
/* 작성일   :   2015.04.25                                      */
/* 작성자   :   OH.J.S											*/
/* 설명     :   FP별 변액자격증 최종등록 목록조회				*/
/* 변경이력 :                                                   */
/*                                                              */
/* ============================================================ */
/* ============================================================ */
/*
SET SHOWPLAN_ALL ON;
SELECT * FROM [dbo].[UFN_GET_HU_LICENSE_L004_HISTORY] ( '204846', '', '' );
SET SHOWPLAN_ALL OFF;
*/
/* ============================================================ */
/* ============================================================ */
/* ============================================================ */

CREATE FUNCTION [dbo].[F_사원_변액자격증최종등록조회]
(
 @사원코드			AS  NVARCHAR(10) -- 사원코드
,@시작일			AS  NVARCHAR(8)  -- 조회일자(FROM_YYMM)
,@종료일			AS  NVARCHAR(8)  -- 조회일자(TO_YYMM)
)
RETURNS TABLE
AS

    RETURN
    (
        SELECT  A.사원코드         AS 사원코드
        ,       A.자격증번호       AS 자격증번호
        ,       A.취득일자         AS 취득일자

		FROM    (
                    SELECT  T1.사원코드             AS 사원코드
                    ,       MAX(T1.자격증번호)		AS 자격증번호
                    ,       MAX(T1.취득일자)		AS 취득일자

                    FROM    (
                            SELECT  LH.사원코드
							,		LH.자격증번호
                            ,       LH.취득일자

                            FROM    사원_자격면허취득이력		LH	WITH(NOLOCK)
									INNER JOIN	(
												SELECT	사원코드
												,		자격구분
												,		MAX(취득일자)	AS 취득일자
												FROM	사원_자격면허취득이력
												WHERE   1=1
												-- 자격구분코드_HU52
												AND     자격구분 = 'L004'	--(변액자격)
												--취득당시 일자로 기준일 때 조건 추가	
												---- 검색조건 : 취득일자 >= 조회일자(FROM_YYMMDD) AND 취득일자 <= 조회일자(TO_YYMMDD)
												--AND     취득일자 BETWEEN CASE WHEN ISDATE(@시작일) = 0 THEN '19000101' ELSE @시작일 END
												--						AND CASE WHEN ISDATE(@종료일) = 0 THEN '99991231' ELSE @종료일 END
												GROUP BY 사원코드, 자격구분
												)	FL	ON	LH.사원코드 = FL.사원코드 AND LH.자격구분 = FL.자격구분
                            WHERE   1=1
                            -- 자격구분코드_HU52
                            AND     LH.자격구분 = 'L004'	--(변액자격)
							--취득일자 중 가장 최근거에서						
                            -- 검색조건 : 취득일자 >= 조회일자(FROM_YYMMDD) AND 취득일자 <= 조회일자(TO_YYMMDD)
                            AND     LH.취득일자 BETWEEN CASE WHEN ISDATE(@시작일) = 0 THEN '19000101' ELSE @시작일 END
													   AND CASE WHEN ISDATE(@종료일) = 0 THEN '99991231' ELSE @종료일 END
                        )   AS T1
                    WHERE   1=1
                    AND     ISNULL( T1.사원코드  , '' ) <> ''
                    GROUP BY T1.사원코드
                )	A
        WHERE   1=1
        -- 검색조건 : 사원번호
        AND     CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE A.사원코드  END
            =   CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE @사원코드   END

        --ORDER BY A.사원코드
    )


