


CREATE procedure [dbo].[sp_tablespec]
    @TABLE_NAME nvarchar(776) = NULL        -- object name we're after
AS
    SELECT
            D.COLUMN_DESC                                                       AS  [컬럼명]
        ,   C.COLUMN_NAME                                                       AS  [컬럼ID]
        ,   ',#' + C.COLUMN_NAME + '#'                                          AS  [FSP]
        ,   LOWER( COLUMN_TYPE )                                                AS  [Type & Length]
        ,   CASE    WHEN C.IS_NULLABLE = 'NO' THEN 'Y'
            ELSE    ''
            END                                                                 AS  [NOT NULL]
        ,   ISNULL( K.PK    , ''    )                                           AS  PK
        ,   ISNULL( K.FK    , ''    )                                           AS  FK
        ,   ISNULL( K.INX   , ''    )                                           AS  INX
        ,   ', '    + C.COLUMN_NAME                                             AS  INSERT1
        ,   ', @'   + C.COLUMN_NAME                                             AS  INSERT2
        ,   ', '    + C.COLUMN_NAME + ' = @'    + C.COLUMN_NAME                 AS  UPDATE1
        ,   ', @'   + C.COLUMN_NAME + ' AS '    + Upper( COLUMN_TYPE )          AS  PARAM1

        --,   'oDataSet.addDataColumn( "'         + C.COLUMN_NAME + '", GauceDefine.' + C.COLUMN_TYPE_G + ', ' + C.COLUMN_LENGTH + ', GauceDefine.TB_NORMAL );'
        --,   'oDataSet.addChangingDataColumn( "' + C.COLUMN_NAME + '", GauceDefine.' + C.COLUMN_TYPE_G + ', ' + C.COLUMN_LENGTH + ', GauceDefine.TB_NORMAL );'

--  EXEC sp_tablespec 'IS_INCOMEISR203_TYPE7'

        --,   'oDataSet.addDataColumn( "' + C.COLUMN_NAME + '"'
        --                          + ', GauceDefine.' + C.COLUMN_TYPE_G
        --                          + ', '+ C.COLUMN_LENGTH
        --                          + ', GauceDefine.TB_NORMAL'
        --                          + (CASE WHEN ISNULL( C.NUMERIC_SCALE, '0' ) > 0 THEN ', ' + C.NUMERIC_SCALE END)
        --                          + ' );'
        --,   'oDataSet.addChangingDataColumn( "' + C.COLUMN_NAME + '"'
        --                          + ', GauceDefine.' + C.COLUMN_TYPE_G
        --                          + ', '+ C.COLUMN_LENGTH
        --                          + ', GauceDefine.TB_NORMAL'
        --                          + ', ' + C.NUMERIC_SCALE
        --                          + ' );'

        --,   ', dr_master[ "' + C.COLUMN_NAME + '" ].ToString()'
		 , '<Column id="'+ C.COLUMN_NAME +'" type="STRING" size="256"/>'
         ,   C.NUMERIC_SCALE	AS [자릿수] 

		


    FROM
            -- 컬럼정보
            (
            SELECT
                    TABLE_NAME
            ,       COLUMN_NAME
            ,       IS_NULLABLE
            ,       COLUMN_TYPE     = CASE  WHEN DATA_TYPE IN ( 'VARCHAR'   , 'NVARCHAR'    , 'char'    , 'nchar'   ) THEN DATA_TYPE + '(' + CONVERT(VARCHAR(10), ISNULL(CHARACTER_MAXIMUM_LENGTH, NUMERIC_PRECISION))              + ')'
                                            WHEN DATA_TYPE IN ( 'DECIMAL'   , 'NUMERIC'                             ) THEN DATA_TYPE + '(' + CONVERT(VARCHAR(10), NUMERIC_PRECISION) + ', ' + CONVERT(VARCHAR(10), NUMERIC_SCALE)   + ')'
                                      ELSE  DATA_TYPE
                                      END
            ,       COLUMN_TYPE_G   = CASE  WHEN DATA_TYPE IN ( 'VARCHAR'   , 'NVARCHAR', 'char', 'nchar'           ) THEN 'TB_STRING'
                                            WHEN DATA_TYPE IN ( 'bigint'                                            ) THEN 'TB_BIGINT'
                                            WHEN DATA_TYPE IN ( 'smallint'  , 'int'                                 ) THEN 'TB_INT'
                                            WHEN DATA_TYPE IN ( 'DECIMAL'   , 'NUMERIC'                             ) THEN 'TB_DECIMAL'
                                      ELSE  'TB_STRING'
                                      END
            ,       COLUMN_LENGTH   = CASE  WHEN DATA_TYPE = 'smallint' THEN '2'
                                            WHEN DATA_TYPE = 'int'      THEN '4'
                                            WHEN DATA_TYPE = 'bigint'   THEN '8'
                                            WHEN DATA_TYPE = 'datetime' THEN '10'
                                      ELSE  CONVERT( VARCHAR(10), ISNULL( CHARACTER_MAXIMUM_LENGTH, NUMERIC_PRECISION ) )
                                      END
            ,       ORDINAL_POSITION
            ,       NUMERIC_SCALE
            FROM    INFORMATION_SCHEMA.COLUMNS
            WHERE   1=1
            AND     TABLE_NAME = @TABLE_NAME
            ) AS C
            -- 키정보
            LEFT JOIN
                        (
                        SELECT
                                COLUMN_NAME
                        ,       PK  = MAX( PK   )
                        ,       FK  = MAX( FK   )
                        ,       INX = MAX( INX  )
                        FROM
                                (
                                SELECT
                                        COLUMN_NAME
                                ,       PK  = CASE WHEN K.CONSTRAINT_TYPE = 'PRIMARY KEY'   THEN 'Y' END
                                ,       FK  = CASE WHEN K.CONSTRAINT_TYPE = 'FOREIGN KEY'   THEN 'Y' END
                                ,       INX = CASE WHEN K.CONSTRAINT_TYPE = 'INDEX'         THEN 'Y' END
                                FROM    INFORMATION_SCHEMA.TABLE_CONSTRAINTS                    AS K
                                        INNER JOIN INFORMATION_SCHEMA.CONSTRAINT_COLUMN_USAGE   AS C ON K.CONSTRAINT_NAME = C.CONSTRAINT_NAME
                                WHERE   1=1
                                AND     K.TABLE_NAME = @TABLE_NAME
                                ) AS K
                        GROUP BY COLUMN_NAME
                        ) AS K ON C.COLUMN_NAME = K.COLUMN_NAME
            -- Description 정보
            LEFT JOIN
                        (
                        SELECT
                                COLUMN_NM   = COL_NAME( XP.MAJOR_ID, XP.MINOR_ID )
                         ,      COLUMN_DESC = CAST( XP.[VALUE] AS NVARCHAR( 4000 ) )
                        FROM    SYS.EXTENDED_PROPERTIES XP
                        WHERE   1=1
                        AND     XP.CLASS    = 1
                        AND     XP.MINOR_ID > 0
                        AND     XP.MAJOR_ID = OBJECT_ID( @TABLE_NAME )
                        AND     XP.NAME     IN ( N'MS_DESCRIPTION' )
                        ) AS D ON C.COLUMN_NAME = D.COLUMN_NM
    ORDER BY C.ORDINAL_POSITION
    ;

