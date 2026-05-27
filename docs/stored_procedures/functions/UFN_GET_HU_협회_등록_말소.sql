-- Type: SQL_INLINE_TABLE_VALUED_FUNCTION


/* ============================================================ */
/* 작성일   :   2016.06.29                                      */
/* 작성자   :		                                            */
/* 설명     :   FP별 생손보 협회 최종등록 / 말소일자 목록조회   */
/* 변경이력 :                                                   */
/*                                                              */
/* ============================================================ */
/* ============================================================ */
/*
SET SHOWPLAN_ALL ON;
SELECT * FROM [dbo].[UFN_GET_HU_협회_등록_말소] ( '', '', '' );
SET SHOWPLAN_ALL OFF;
*/
/* ============================================================ */
/* ============================================================ */
/* ============================================================ */

CREATE FUNCTION [dbo].[UFN_GET_HU_협회_등록_말소]
(
 @NO_EMP				AS	NVARCHAR(10) -- 사원번호
,@BASE_YYMMDD_S			AS  NVARCHAR(8)  -- 조회일자(FROM_YYMMDD)
,@BASE_YYMMDD_E			AS  NVARCHAR(8)  -- 조회일자(TO_YYMMDD)
)
RETURNS TABLE
AS

    RETURN
    (
        SELECT  A.NO_EMP                                                                    AS NO_EMP               -- 사원번호
        ,       A.KLIA_ENTRY_DATE                                                           AS LIFE_ENTRY_DATE      -- 생보협회등록일자
        ,       A.KLIA_ERASURE_DATE                                                         AS LIFE_ERASURE_DATE    -- 생보협회말소일자
        ,       A.KNIA_ENTRY_DATE                                                           AS FIRE_ENTRY_DATE      -- 손보협회등록일자
        ,       A.KNIA_ERASURE_DATE                                                         AS FIRE_ERASURE_DATE    -- 손보협회말소일자
        ,       CASE WHEN ISNULL( A.KLIA_ENTRY_DATE     , ''    ) <> ''
                      AND ISNULL( A.KLIA_ERASURE_DATE   , ''    ) = '' THEN 1
                ELSE 0
                END                                                                         AS LIFE_LIVE_COUNT      -- 살아있는 생보
        ,       CASE WHEN ISNULL( A.KNIA_ENTRY_DATE     , ''    ) <> ''
                      AND ISNULL( A.KNIA_ERASURE_DATE   , ''    ) = '' THEN 1
                ELSE 0
                END                                                                         AS FIRE_LIVE_COUNT      -- 살아있는 손보
        ,		CASE WHEN	(ISNULL(A.KLIA_ENTRY_DATE, '') <> '' AND ISNULL(A.KLIA_ERASURE_DATE, '') = '')
					  OR
							(ISNULL(A.KNIA_ENTRY_DATE, '') <> '' AND ISNULL(A.KNIA_ERASURE_DATE, '') = '')
				THEN 'T'
				ELSE 'F'
				END																			AS YN_REGISTER
		FROM    (
                    SELECT  T1.NO_EMP                                                   AS NO_EMP
                    ,       CASE WHEN MAX( T1.KLIA_ENTRY_DATE      ) = '99991231' THEN ''
                            ELSE      MAX( T1.KLIA_ENTRY_DATE      )
                            END                                                         AS KLIA_ENTRY_DATE
                    ,       CASE WHEN MAX( T1.KLIA_ERASURE_DATE    ) = '99991231' THEN ''
                            ELSE      MAX( T1.KLIA_ERASURE_DATE    )
                            END                                                         AS KLIA_ERASURE_DATE
                    ,       CASE WHEN MAX( T1.KNIA_ENTRY_DATE      ) = '99991231' THEN ''
                            ELSE      MAX( T1.KNIA_ENTRY_DATE      )
                            END                                                         AS KNIA_ENTRY_DATE
                    ,       CASE WHEN MAX( T1.KNIA_ERASURE_DATE    ) = '99991231' THEN ''
                            ELSE      MAX( T1.KNIA_ERASURE_DATE    )
                            END                                                         AS KNIA_ERASURE_DATE
                    FROM    (
							--생보
                            SELECT  사원코드                                                AS NO_EMP
                            ,       협회구분												AS GB_SOCIETY
                            ,       CASE WHEN STR( ISNULL( 협회등록일자   , '' )  ) <> 0
									THEN 협회등록일자
                                    ELSE '99991231'
                                    END                                                     AS KLIA_ENTRY_DATE
                            ,       CASE WHEN STR( ISNULL( 협회말소일자 , '' )  ) <> 0
									THEN 협회말소일자
                                    ELSE '99991231'
                                    END                                                     AS KLIA_ERASURE_DATE
							
							,		''														AS KNIA_ENTRY_DATE
							,		''														AS KNIA_ERASURE_DATE

                            FROM    사원_생손보협회등록말소이력    WITH(NOLOCK)		-- select * from [dbo].[사원_생손보협회등록말소이력]
                            WHERE   1=1
                            -- 협회구분_HU98
                            AND     협회구분 = 'H01'
--AND NO_EMP = '204846'
                            -- 검색조건 : 생보협회 : 등록일자 >= 조회일자(FROM_YYMMDD) AND 등록일자 <= 조회일자(FROM_YYMMDD)
                            AND     협회등록일자 BETWEEN CASE WHEN ISDATE(@BASE_YYMMDD_S) = 0 THEN '19000101' ELSE ISDATE(@BASE_YYMMDD_S) END
												   AND CASE WHEN ISDATE(@BASE_YYMMDD_E) = 0 THEN '99991231' ELSE ISDATE(@BASE_YYMMDD_E) END

							UNION ALL
							--손보
                            SELECT  사원코드                                                  AS NO_EMP
                            ,       협회구분                                              AS GB_SOCIETY

							,		''														AS KLIA_ENTRY_DATE
							,		''														AS KLIA_ERASURE_DATE

                            ,       CASE WHEN STR( ISNULL( 협회등록일자   , '' )  ) <> 0 THEN 협회등록일자
                                    ELSE '99991231'
                                    END                                                     AS KNIA_ENTRY_DATE
                            ,       CASE WHEN STR( ISNULL( 협회말소일자 , '' )  ) <> 0 THEN 협회말소일자
                                    ELSE '99991231'
                                    END                                                     AS KNIA_ERASURE_DATE

                            FROM    사원_생손보협회등록말소이력    WITH(NOLOCK)
                            WHERE   1=1
                            -- 협회구분_HU98
                            AND     협회구분 = 'H02'
--AND NO_EMP = '204846'
                            -- 검색조건 : 생보협회 : 등록일자 >= 조회일자(FROM_YYMMDD) AND 등록일자 <= 조회일자(FROM_YYMMDD)
                            AND     협회등록일자 BETWEEN CASE WHEN ISDATE(@BASE_YYMMDD_S) = 0 THEN '19000101' ELSE ISDATE(@BASE_YYMMDD_S) END
												   AND CASE WHEN ISDATE(@BASE_YYMMDD_E) = 0 THEN '99991231' ELSE ISDATE(@BASE_YYMMDD_E) END

                            )   AS T1
                    WHERE   1=1
                    AND     ISNULL( T1.NO_EMP  , '' ) <> ''
                    GROUP BY T1.NO_EMP
                ) A
        WHERE   1=1

        -- 검색조건 : 사원번호
		AND		(len(@NO_EMP)=0 OR A.NO_EMP = @NO_EMP)

        /*
        -- 검색조건 : 생보협회등록일자 >= 조회일자(FROM_YYMMDD) AND 생보협회등록일자 <= 조회일자(FROM_YYMMDD)
        AND     (
                    A.KLIA_ENTRY_DATE
                >=  CASE WHEN @BASE_YYMMDD_S = '' OR @BASE_YYMMDD_S = '%'   THEN '19000101' ELSE @BASE_YYMMDD_S + '01'   END
                AND A.KLIA_ENTRY_DATE
                <=  CASE WHEN @BASE_YYMMDD_S = '' OR @BASE_YYMMDD_S = '%'   THEN '99991231' ELSE CONVERT( VARCHAR(8), DATEADD( DD, -1, CONVERT( VARCHAR(8), DATEADD( MM, 1, @BASE_YYMMDD_E + '01' ), 112 ) ), 112 )   END
                )

        -- 검색조건 : 손보협회등록일자 >= 조회일자(FROM_YYMMDD) AND 생보협회등록일자 <= 조회일자(FROM_YYMMDD)
        OR      (
                    A.KNIA_ENTRY_DATE
                >=  CASE WHEN @BASE_YYMMDD_S = '' OR @BASE_YYMMDD_S = '%'   THEN '19000101' ELSE @BASE_YYMMDD_S + '01'   END
                AND A.KNIA_ENTRY_DATE
                <=  CASE WHEN @BASE_YYMMDD_S = '' OR @BASE_YYMMDD_S = '%'   THEN '99991231' ELSE CONVERT( VARCHAR(8), DATEADD( DD, -1, CONVERT( VARCHAR(8), DATEADD( MM, 1, @BASE_YYMMDD_E + '01' ), 112 ) ), 112 )   END
                )
        */

        --ORDER BY A.NO_EMP

    )


