
CREATE PROCEDURE [dbo].[P_PAY_DB손보_기초자료] 
    @gbn                        CHAR(1) = '',
    @업적년월                  VARCHAR(10) = '',
    @구분                      VARCHAR(20) = '',
    @당월손해율                VARCHAR(18) = 0,
    @할증X                     VARCHAR(18) = 0,
    @적용율                    VARCHAR(18) = 0,
    @할증영수보험료            VARCHAR(18) = 0,
    @자보성과비사업용          VARCHAR(18) = 0,
    @자보성과사업용            VARCHAR(18) = 0,
    @자보성과지급실적          VARCHAR(18) = 0,
    @자보성과지급율            VARCHAR(18) = 0,
    @자보성과지급액            VARCHAR(18) = 0,
    @일반성과지급액            VARCHAR(18) = 0,
    @자보이익지급액            VARCHAR(18) = 0,
    @자보이익성과지급실적      VARCHAR(18) = 0
AS
BEGIN
    IF @gbn = 'd'
    BEGIN
        DELETE FROM PAY_DB손보_기초자료 
        WHERE 업적년월 = @업적년월 AND 구분 = @구분;
    END
    ELSE
    BEGIN
        DELETE FROM PAY_DB손보_기초자료 
        WHERE 업적년월 = @업적년월 AND 구분 = @구분;

        INSERT INTO PAY_DB손보_기초자료 (
            [업적년월],
            [구분],
            [당월손해율],
            [할증X],
            [적용율],
            [할증영수보험료],
            [자보성과비사업용],
            [자보성과사업용],
            [자보성과지급실적],
            [자보성과지급율],
            [자보성과지급액],
            [일반성과지급액],
            [자보이익지급액],
            [자보이익성과지급실적]
        )
        VALUES (
            @업적년월,
            @구분,
            CASE WHEN REPLACE(@당월손해율, ',', '') = '' THEN 0 ELSE CONVERT(NUMERIC(18,7), REPLACE(@당월손해율, ',', '')) END,
            CASE WHEN REPLACE(@할증X, ',', '') = '' THEN 0 ELSE CONVERT(NUMERIC(18,7), REPLACE(@할증X, ',', '')) END,
            CASE WHEN REPLACE(@적용율, ',', '') = '' THEN 0 ELSE CONVERT(NUMERIC(18,7), REPLACE(@적용율, ',', '')) END,
            CASE WHEN REPLACE(@할증영수보험료, ',', '') = '' THEN 0 ELSE CONVERT(NUMERIC(18,7), REPLACE(@할증영수보험료, ',', '')) END,
            CASE WHEN REPLACE(@자보성과비사업용, ',', '') = '' THEN 0 ELSE CONVERT(NUMERIC(18,7), REPLACE(@자보성과비사업용, ',', '')) END,
            CASE WHEN REPLACE(@자보성과사업용, ',', '') = '' THEN 0 ELSE CONVERT(NUMERIC(18,7), REPLACE(@자보성과사업용, ',', '')) END,
            CASE WHEN REPLACE(@자보성과지급실적, ',', '') = '' THEN 0 ELSE CONVERT(NUMERIC(18,7), REPLACE(@자보성과지급실적, ',', '')) END,
            CASE WHEN REPLACE(@자보성과지급율, ',', '') = '' THEN 0 ELSE CONVERT(NUMERIC(18,7), REPLACE(@자보성과지급율, ',', '')) END,
            CASE WHEN REPLACE(@자보성과지급액, ',', '') = '' THEN 0 ELSE CONVERT(NUMERIC(18,7), REPLACE(@자보성과지급액, ',', '')) END,
            CASE WHEN REPLACE(@일반성과지급액, ',', '') = '' THEN 0 ELSE CONVERT(NUMERIC(18,7), REPLACE(@일반성과지급액, ',', '')) END,
            CASE WHEN REPLACE(@자보이익지급액, ',', '') = '' THEN 0 ELSE CONVERT(NUMERIC(18,7), REPLACE(@자보이익지급액, ',', '')) END,
            CASE WHEN REPLACE(@자보이익성과지급실적, ',', '') = '' THEN 0 ELSE CONVERT(NUMERIC(18,7), REPLACE(@자보이익성과지급실적, ',', '')) END
        );
    END
END
