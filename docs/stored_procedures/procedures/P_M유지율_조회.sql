-- =============================================
-- Author: 임준용
-- Create date: 2019.05.15
-- Description: 유지율(응당, 확정) 조회, 모바일

-- EXEC P_M유지율_조회 '0000000001', '001328', '201903', '응당', 'Y'
-- EXEC P_M유지율_조회 '0000000512', '', '201903', '응당', 'Y'
-- =============================================
CREATE PROCEDURE [dbo].[P_M유지율_조회](
    @점포코드    VARCHAR(10)	= ''
    ,@사원코드   VARCHAR(10)	= ''
    ,@산출년월   VARCHAR(6)	= ''
    ,@월마감기준 VARCHAR(10)	= '' -- 확정 / 응당
    ,@멘티12차월 VARCHAR(1)	= ''
)
AS
BEGIN
    SET NOCOUNT ON;
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

    SET @점포코드 = CASE WHEN ISNULL(@사원코드,'') <> '' THEN '' ELSE @점포코드 END

    CREATE TABLE #TMP_유지율(
        본부코드        VARCHAR(10)
        ,지점코드       VARCHAR(10)
        ,팀코드         VARCHAR(10)
        ,본부명         VARCHAR(50)
        ,지점명         VARCHAR(50)
        ,팀명           VARCHAR(50)
        ,사원코드       VARCHAR(10)
        ,사원명         VARCHAR(50)
        ,재직구분명     VARCHAR(100)
        ,직책명         VARCHAR(50)
        ,모집고0206     NUMERIC(18, 0)	DEFAULT 0
        ,유지고0206     NUMERIC(18, 0)	DEFAULT 0
        ,유지율0206     NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고0213     NUMERIC(18, 0)	DEFAULT 0
        ,유지고0213     NUMERIC(18, 0)	DEFAULT 0
        ,유지율0213     NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고0713     NUMERIC(18, 0)	DEFAULT 0
        ,유지고0713     NUMERIC(18, 0)	DEFAULT 0
        ,유지율0713     NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고0225     NUMERIC(18, 0)	DEFAULT 0
        ,유지고0225     NUMERIC(18, 0)	DEFAULT 0
        ,유지율0225     NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고0225IQA  NUMERIC(18, 0)	DEFAULT 0
        ,유지고0225IQA  NUMERIC(18, 0)	DEFAULT 0
        ,유지율0225IQA  NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고02       NUMERIC(18, 0)	DEFAULT 0
        ,유지고02       NUMERIC(18, 0)	DEFAULT 0
        ,유지율02       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고03       NUMERIC(18, 0)	DEFAULT 0
        ,유지고03       NUMERIC(18, 0)	DEFAULT 0
        ,유지율03       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고04       NUMERIC(18, 0)	DEFAULT 0
        ,유지고04       NUMERIC(18, 0)	DEFAULT 0
        ,유지율04       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고05       NUMERIC(18, 0)	DEFAULT 0
        ,유지고05       NUMERIC(18, 0)	DEFAULT 0
        ,유지율05       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고06       NUMERIC(18, 0)	DEFAULT 0
        ,유지고06       NUMERIC(18, 0)	DEFAULT 0
        ,유지율06       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고07       NUMERIC(18, 0)	DEFAULT 0
        ,유지고07       NUMERIC(18, 0)	DEFAULT 0
        ,유지율07       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고08       NUMERIC(18, 0)	DEFAULT 0
        ,유지고08       NUMERIC(18, 0)	DEFAULT 0
        ,유지율08       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고09       NUMERIC(18, 0)	DEFAULT 0
        ,유지고09       NUMERIC(18, 0)	DEFAULT 0
        ,유지율09       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고10       NUMERIC(18, 0)	DEFAULT 0
        ,유지고10       NUMERIC(18, 0)	DEFAULT 0
        ,유지율10       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고11       NUMERIC(18, 0)	DEFAULT 0
        ,유지고11       NUMERIC(18, 0)	DEFAULT 0
        ,유지율11       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고12       NUMERIC(18, 0)	DEFAULT 0
        ,유지고12       NUMERIC(18, 0)	DEFAULT 0
        ,유지율12       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고13       NUMERIC(18, 0)	DEFAULT 0
        ,유지고13       NUMERIC(18, 0)	DEFAULT 0
        ,유지율13       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고14       NUMERIC(18, 0)	DEFAULT 0
        ,유지고14       NUMERIC(18, 0)	DEFAULT 0
        ,유지율14       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고15       NUMERIC(18, 0)	DEFAULT 0
        ,유지고15       NUMERIC(18, 0)	DEFAULT 0
        ,유지율15       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고16       NUMERIC(18, 0)	DEFAULT 0
        ,유지고16       NUMERIC(18, 0)	DEFAULT 0
        ,유지율16       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고17       NUMERIC(18, 0)	DEFAULT 0
        ,유지고17       NUMERIC(18, 0)	DEFAULT 0
        ,유지율17       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고18       NUMERIC(18, 0)	DEFAULT 0
        ,유지고18       NUMERIC(18, 0)	DEFAULT 0
        ,유지율18       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고19       NUMERIC(18, 0)	DEFAULT 0
        ,유지고19       NUMERIC(18, 0)	DEFAULT 0
        ,유지율19       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고20       NUMERIC(18, 0)	DEFAULT 0
        ,유지고20       NUMERIC(18, 0)	DEFAULT 0
        ,유지율20       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고21       NUMERIC(18, 0)	DEFAULT 0
        ,유지고21       NUMERIC(18, 0)	DEFAULT 0
        ,유지율21       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고22       NUMERIC(18, 0)	DEFAULT 0
        ,유지고22       NUMERIC(18, 0)	DEFAULT 0
        ,유지율22       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고23       NUMERIC(18, 0)	DEFAULT 0
        ,유지고23       NUMERIC(18, 0)	DEFAULT 0
        ,유지율23       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고24       NUMERIC(18, 0)	DEFAULT 0
        ,유지고24       NUMERIC(18, 0)	DEFAULT 0
        ,유지율24       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고25       NUMERIC(18, 0)	DEFAULT 0
        ,유지고25       NUMERIC(18, 0)	DEFAULT 0
        ,유지율25       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고35       NUMERIC(18, 0)	DEFAULT 0
        ,유지고35       NUMERIC(18, 0)	DEFAULT 0
        ,유지율35       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고49       NUMERIC(18, 0)	DEFAULT 0
        ,유지고49       NUMERIC(18, 0)	DEFAULT 0
        ,유지율49       NUMERIC(18, 1)	DEFAULT 0.0
        ,모집고61       NUMERIC(18, 0)	DEFAULT 0
        ,유지고61       NUMERIC(18, 0)	DEFAULT 0
        ,유지율61       NUMERIC(18, 1)	DEFAULT 0.0
        ,순서3          NUMERIC(18, 0)	DEFAULT 0
        ,순서4          NUMERIC(18, 0)	DEFAULT 0
    )

    CREATE TABLE #TMP_결과(
        사원코드    VARCHAR(10)
        ,사원명     VARCHAR(50)
        ,재직구분명 VARCHAR(50)
        ,직책명     VARCHAR(50)
        ,항목명     VARCHAR(50)
        ,모집고     NUMERIC(18, 0) DEFAULT 0
        ,유지고     NUMERIC(18, 0) DEFAULT 0
        ,유지율     NUMERIC(18, 1) DEFAULT 0.0
    )

    INSERT INTO #TMP_유지율
    EXEC P_ContractKeepRatePer_유지율_조회 @점포코드,@사원코드, @산출년월, @월마감기준,@멘티12차월

    IF ISNULL(@사원코드,'') <> ''
    BEGIN
        DELETE  A
        FROM    #TMP_유지율 AS A
        WHERE   사원코드 <> @사원코드
    END
    ELSE
    BEGIN
        DELETE  A
        FROM    #TMP_유지율 AS A
        WHERE   직책명 <> '전체합계'

        -- 점포코드가 없는 경우에는 데이터 조회 안되도록
        IF ISNULL(@점포코드,'') = ''
        BEGIN
            DELETE  A
            FROM    #TMP_유지율 AS A
        END -- END OF IF
    END -- END OF IF-ELSE

    UPDATE  A
    SET     A.직책명 = CASE WHEN 직책명 LIKE '%합계' THEN '' ELSE 직책명 END
    FROM    #TMP_유지율 AS A

    INSERT INTO #TMP_결과(
        사원코드,사원명,재직구분명,직책명
        ,항목명,모집고,유지고,유지율
    )
    SELECT  사원코드,사원명,재직구분명,직책명,'4회차',모집고04,유지고04,유지율04 FROM #TMP_유지율
    UNION ALL SELECT 사원코드,사원명,재직구분명,직책명,'7회차',모집고07,유지고07,유지율07 FROM #TMP_유지율
    UNION ALL SELECT 사원코드,사원명,재직구분명,직책명,'13회차',모집고13,유지고13,유지율13 FROM #TMP_유지율
    UNION ALL SELECT 사원코드,사원명,재직구분명,직책명,'25회차',모집고25,유지고25,유지율25 FROM #TMP_유지율
    UNION ALL SELECT 사원코드,사원명,재직구분명,직책명,'2~6회차',모집고0206,유지고0206,유지율0206 FROM #TMP_유지율
    UNION ALL SELECT 사원코드,사원명,재직구분명,직책명,'2~13회차',모집고0213,유지고0213,유지율0213 FROM #TMP_유지율
    UNION ALL SELECT 사원코드,사원명,재직구분명,직책명,'2~25회차',모집고0225,유지고0225,유지율0225 FROM #TMP_유지율
    

    SELECT * FROM #TMP_결과

    SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
END
