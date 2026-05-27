-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION


/* ============================================================ */
/* 작성일   :   2016.04.25                                      */
/* 작성자   :   ALEX                                            */
/* 설명     :   FP별 생손보 협회 최종등록 / 말소일자 목록조회   */
/* 변경이력 :                                                   */
/*                                                              */
/* ============================================================ */
/* ============================================================ */
/*
SET SHOWPLAN_ALL ON;
SELECT * FROM [dbo].[F_FP별협회최종등록말소조회] ( '', '', '' );
SET SHOWPLAN_ALL OFF;
*/
/* ============================================================ */

/* ============================================================ 
select * from dbo.F_FP별협회최종등록말소조회('130824','','')
*/

CREATE FUNCTION [dbo].[F_FP별협회최종등록말소조회]
(
 @사원코드				AS	NVARCHAR(10) -- 사원번호
,@시작일				AS  NVARCHAR(8)  -- 조회일자(FROM_YYMMDD)
,@종료일				AS  NVARCHAR(8)  -- 조회일자(TO_YYMMDD)
)
RETURNS TABLE
AS

    RETURN
    (
        SELECT  @사원코드                                                                   AS 사원코드             -- 사원번호
        ,       A.생보협회등록일자                                                          AS 생보협회등록일자      -- 생보협회등록일자
        ,       A.생보협회말소일자                                                          AS 생보협회말소일자    -- 생보협회말소일자
        ,       A.손보협회등록일자                                                          AS 손보협회등록일자      -- 손보협회등록일자
        ,       A.손보협회말소일자                                                          AS 손보협회말소일자    -- 손보협회말소일자
        ,       CASE WHEN ISNULL( A.생보협회등록일자     , ''    ) <> ''
                      AND ISNULL( A.생보협회말소일자   , ''    ) = '' THEN 1
                ELSE 0
                END                                                                         AS 살아있는생보      -- 살아있는 생보
        ,       CASE WHEN ISNULL( A.손보협회등록일자     , ''    ) <> ''
                      AND ISNULL( A.손보협회말소일자   , ''    ) = '' THEN 1
                ELSE 0
                END                                                                         AS 살아있는손보      -- 살아있는 손보
        ,		CASE WHEN	(ISNULL(A.생보협회등록일자, '') <> '' AND ISNULL(A.생보협회말소일자, '') = '')
					  OR
							(ISNULL(A.손보협회등록일자, '') <> '' AND ISNULL(A.손보협회말소일자, '') = '')
				THEN 'T'
				ELSE 'F'
				END																			AS YN_REGISTER
		FROM    (
                    SELECT  T1.사원코드                                                   AS 사원코드
                    ,       CASE WHEN MAX( T1.생보협회등록일자      ) = '99991231' THEN ''
                            ELSE      MAX( T1.생보협회등록일자      )
                            END                                                         AS 생보협회등록일자
                    ,       CASE WHEN MAX( T1.생보협회말소일자    ) = '99991231' THEN ''
                            ELSE      MAX( T1.생보협회말소일자    )
                            END                                                         AS 생보협회말소일자
                    ,       CASE WHEN MAX( T1.손보협회등록일자      ) = '99991231' THEN ''
                            ELSE      MAX( T1.손보협회등록일자      )
                            END                                                         AS 손보협회등록일자
                    ,       CASE WHEN MAX( T1.손보협회말소일자    ) = '99991231' THEN ''
                            ELSE      MAX( T1.손보협회말소일자    )
                            END                                                         AS 손보협회말소일자
                    FROM    (
							--생보
                            SELECT  사원코드                                                  AS 사원코드
                            ,       협회구분                                              AS 협회구분
                            ,       CASE WHEN STR( ISNULL( 협회등록일자   , '' )  ) <> 0
									THEN 협회등록일자
                                    ELSE '99991231'
                                    END                                                     AS 생보협회등록일자
                            ,       CASE WHEN STR( ISNULL( 협회말소일자 , '' )  ) <> 0
									THEN 협회말소일자
                                    ELSE '99991231'
                                    END                                                     AS 생보협회말소일자
							
							,		''														AS 손보협회등록일자
							,		''														AS 손보협회말소일자

                            FROM    사원_생손보협회등록말소이력    WITH(NOLOCK)
                            WHERE   1=1
                            -- 협회구분_HU98
                            AND     협회구분 = 'H01'

--AND 사원코드 = '204846'
                            -- 검색조건 : 생보협회 : 등록일자 >= 조회일자(FROM_YYMMDD) AND 등록일자 <= 조회일자(FROM_YYMMDD)
                            AND     협회등록일자 BETWEEN CASE WHEN ISDATE(@시작일) = 0 THEN '19000101' ELSE ISDATE(@시작일) END
												   AND CASE WHEN ISDATE(@종료일) = 0 THEN '99991231' ELSE ISDATE(@종료일) END

							UNION ALL
							--손보
                            SELECT  사원코드                                                  AS 사원코드
                            ,       협회구분                                              AS 협회구분

							,		''														AS 생보협회등록일자
							,		''														AS 생보협회말소일자

                            ,       CASE WHEN STR( ISNULL( 협회등록일자   , '' )  ) <> 0 THEN 협회등록일자
                                    ELSE '99991231'
                                    END                                                     AS 손보협회등록일자
                            ,       CASE WHEN STR( ISNULL( 협회말소일자 , '' )  ) <> 0 THEN 협회말소일자
                                    ELSE '99991231'
                                    END                                                     AS 손보협회말소일자

                            FROM    사원_생손보협회등록말소이력    WITH(NOLOCK)
                            WHERE   1=1
                            -- 협회구분_HU98
                            AND     협회구분 = 'H02'
							--AND 사원코드 = '204846'
                            -- 검색조건 : 생보협회 : 등록일자 >= 조회일자(FROM_YYMMDD) AND 등록일자 <= 조회일자(FROM_YYMMDD)
                            AND     협회등록일자 BETWEEN CASE WHEN ISDATE(@시작일) = 0 THEN '19000101' ELSE ISDATE(@시작일) END
												   AND CASE WHEN ISDATE(@종료일) = 0 THEN '99991231' ELSE ISDATE(@종료일) END

                            )   AS T1
                    WHERE   1=1
                    AND     ISNULL( T1.사원코드  , '' ) <> ''
                    GROUP BY T1.사원코드
                ) A
        WHERE   1=1

        -- 검색조건 : 사원번호
        AND     CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE A.사원코드  END
            =   CASE WHEN @사원코드 = '' OR @사원코드 = '%' THEN '1' ELSE @사원코드   END

        /*
        -- 검색조건 : 생보협회등록일자 >= 조회일자(FROM_YYMMDD) AND 생보협회등록일자 <= 조회일자(FROM_YYMMDD)
        AND     (
                    A.생보협회등록일자
                >=  CASE WHEN @시작일 = '' OR @시작일 = '%'   THEN '19000101' ELSE @시작일 + '01'   END
                AND A.생보협회등록일자
                <=  CASE WHEN @시작일 = '' OR @시작일 = '%'   THEN '99991231' ELSE CONVERT( VARCHAR(8), DATEADD( DD, -1, CONVERT( VARCHAR(8), DATEADD( MM, 1, @종료일 + '01' ), 112 ) ), 112 )   END
                )

        -- 검색조건 : 손보협회등록일자 >= 조회일자(FROM_YYMMDD) AND 생보협회등록일자 <= 조회일자(FROM_YYMMDD)
        OR      (
                    A.손보협회등록일자
                >=  CASE WHEN @시작일 = '' OR @시작일 = '%'   THEN '19000101' ELSE @시작일 + '01'   END
                AND A.손보협회등록일자
                <=  CASE WHEN @시작일 = '' OR @시작일 = '%'   THEN '99991231' ELSE CONVERT( VARCHAR(8), DATEADD( DD, -1, CONVERT( VARCHAR(8), DATEADD( MM, 1, @종료일 + '01' ), 112 ) ), 112 )   END
                )
        */

        --ORDER BY A.사원코드

    )


