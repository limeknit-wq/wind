
-- =============================================
-- Author: 임준용
-- Create date: 2023-11-15
-- Description:	 기 유지수수료 지급액 엑셀 업로드 - 미래라이프 전용
-- 미래라이프 전용처리

-- SELECT  * FROM 수수료기유지지급액업로드_미래라이프

-- EXEC P_수수료기유지금액Upload_미래라이프 'I','202311','','기본수수료','수수료1','0001','교보생명','1234','20230101','','1111','1112333','1','65','사업단장코드','지사장코드','이사코드','본부장코드','지점장A코드','지점장코드','팀장A코드','팀장코드','추가수수료코드1','추가수수료코드2','추가수수료코드3','추가수수료코드4','1','2','3','4','5','6','7','8','9','10','11','12'

-- EXEC P_수수료기유지금액Upload_미래라이프 '202310',N'1',N'admin',NULL,NULL,NULL,N'ISR101',NULL,N'20230110000000000',N'테스트상품',N'100',N'123',N'5',N'멍멍이1',N'보장',N'10000',NULL,N'지사장코드',N'이사코드',N'본부장코드',N'지점장A',N'지점장',N'팀장a',N'팀장',N'추가1',N'추가2',N'추가3',N'추가4',N'추가5',N'추가6',N'추가7',N'추가8',N'추가9',N'추가10',N'추가11',N'추가12',N'추가13',N'추가14',N'추가15',NULL,N'100',N'200',N'300',N'400',N'500',N'600',N'700',N'1',N'2',N'3',N'4',N'5',N'6',N'7',N'8',N'9',N'10',N'11',N'12',N'13',N'14',N'15'
-- =============================================
CREATE PROCEDURE [dbo].[P_수수료기유지금액Upload_미래라이프](
    @구분              VARCHAR(1) = 'I'-- I=INSERT, D=DELETE
    ,@마감월           VARCHAR(8) = ''
    ,@SEQ              VARCHAR(50) = ''
    ,@등록자           VARCHAR(15) = ''

    ,@수수료구분       VARCHAR(50) = ''
    ,@수수료명         VARCHAR(100) = ''
    ,@수금사원코드     VARCHAR(15)  = ''
    ,@보험사코드       VARCHAR(20) = ''
    ,@증권번호         VARCHAR(50) = ''
    ,@계약일자         VARCHAR(8) = ''
    ,@상품명           VARCHAR(100) = ''
    ,@보험료           VARCHAR(50) = ''
    ,@환산보험료       VARCHAR(50) = ''
    ,@지급회차         VARCHAR(10) = ''
    ,@계약자명         VARCHAR(100) = ''
    ,@상품종류         VARCHAR(100) = ''
    ,@지급수수료       VARCHAR(50) = ''
    -- 사원코드
    ,@사업단장코드     VARCHAR(15) = ''
    ,@지사장코드       VARCHAR(15) = ''
    ,@이사코드         VARCHAR(15) = ''
    ,@본부장코드       VARCHAR(15) = ''
    ,@지점장A코드      VARCHAR(15) = ''
    ,@지점장코드       VARCHAR(15) = ''
    ,@팀장A코드        VARCHAR(15) = ''
    ,@팀장코드         VARCHAR(15) = ''
    ,@추가수수료코드1  VARCHAR(15) = ''
    ,@추가수수료코드2  VARCHAR(15) = ''
    ,@추가수수료코드3  VARCHAR(15) = ''
    ,@추가수수료코드4  VARCHAR(15) = ''
    ,@추가수수료코드5  VARCHAR(15) = ''
    ,@추가수수료코드6  VARCHAR(15) = ''
    ,@추가수수료코드7  VARCHAR(15) = ''
    ,@추가수수료코드8  VARCHAR(15) = ''
    ,@추가수수료코드9  VARCHAR(15) = ''
    ,@추가수수료코드10 VARCHAR(15) = ''
    ,@추가수수료코드11 VARCHAR(15) = ''
    ,@추가수수료코드12 VARCHAR(15) = ''
    ,@추가수수료코드13 VARCHAR(15) = ''
    ,@추가수수료코드14 VARCHAR(15) = ''
    ,@추가수수료코드15 VARCHAR(15) = ''
    -- 수수료
    ,@사업단장수수료   VARCHAR(50) = ''
    ,@지사장수수료     VARCHAR(50) = ''
    ,@이사수수료       VARCHAR(50) = ''
    ,@본부장수수료     VARCHAR(50) = ''
    ,@지점장A수수료    VARCHAR(50) = ''
    ,@지점장수수료     VARCHAR(50) = ''
    ,@팀장A수수료      VARCHAR(50) = ''
    ,@팀장수수료       VARCHAR(50) = ''
    ,@추가수수료1      VARCHAR(50) = ''
    ,@추가수수료2      VARCHAR(50) = ''
    ,@추가수수료3      VARCHAR(50) = ''
    ,@추가수수료4      VARCHAR(50) = ''
    ,@추가수수료5      VARCHAR(50) = ''
    ,@추가수수료6      VARCHAR(50) = ''
    ,@추가수수료7      VARCHAR(50) = ''
    ,@추가수수료8      VARCHAR(50) = ''
    ,@추가수수료9      VARCHAR(50) = ''
    ,@추가수수료10     VARCHAR(50) = ''
    ,@추가수수료11     VARCHAR(50) = ''
    ,@추가수수료12     VARCHAR(50) = ''
    ,@추가수수료13     VARCHAR(50) = ''
    ,@추가수수료14     VARCHAR(50) = ''
    ,@추가수수료15     VARCHAR(50) = ''
)	
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S사업단          VARCHAR(10)

        ,@S_MSG           VARCHAR(100)
        ,@s증권번호       VARCHAR(50)
        ,@N지급회차       INT
        ,@N보험료         NUMERIC(13,3)
        ,@N환산보험료     NUMERIC(13,3)
        ,@N지급수수료     NUMERIC(13,3)
        ,@N사업단장수수료 NUMERIC(13,3)
        ,@N지사장수수료   NUMERIC(13,3)
        ,@N이사수수료     NUMERIC(13,3)
        ,@N본부장수수료   NUMERIC(13,3)
        ,@N지점장A수수료  NUMERIC(13,3)
        ,@N지점장수수료   NUMERIC(13,3)
        ,@N팀장A수수료    NUMERIC(13,3)
        ,@N팀장수수료     NUMERIC(13,3)
        ,@N추가수수료1    NUMERIC(13,3)
        ,@N추가수수료2    NUMERIC(13,3)
        ,@N추가수수료3    NUMERIC(13,3)
        ,@N추가수수료4    NUMERIC(13,3)
        ,@N추가수수료5    NUMERIC(13,3)
        ,@N추가수수료6    NUMERIC(13,3)
        ,@N추가수수료7    NUMERIC(13,3)
        ,@N추가수수료8    NUMERIC(13,3)
        ,@N추가수수료9    NUMERIC(13,3)
        ,@N추가수수료10   NUMERIC(13,3)
        ,@N추가수수료11   NUMERIC(13,3)
        ,@N추가수수료12   NUMERIC(13,3)
        ,@N추가수수료13   NUMERIC(13,3)
        ,@N추가수수료14   NUMERIC(13,3)
        ,@N추가수수료15   NUMERIC(13,3)

    SET @S사업단 = ''
    SELECT  @S사업단 = 채널
    FROM    사원점포변경이력 (NOLOCK)
    WHERE   사원코드 = @등록자
    AND     CONVERT(VARCHAR(10),GETDATE(),112) BETWEEN 시작년월 AND 종료년월

    SET @보험사코드   = ISNULL(@보험사코드,'');

    --사번코드 공백처리
    SET @사업단장코드     = CASE WHEN @사업단장코드     = '0' THEN '' ELSE ISNULL(@사업단장코드,'') END
    SET @지사장코드       = CASE WHEN @지사장코드       = '0' THEN '' ELSE ISNULL(@지사장코드,'') END
    SET @이사코드         = CASE WHEN @이사코드         = '0' THEN '' ELSE ISNULL(@이사코드,'') END
    SET @본부장코드       = CASE WHEN @본부장코드       = '0' THEN '' ELSE ISNULL(@본부장코드,'') END
    SET @지점장A코드      = CASE WHEN @지점장A코드      = '0' THEN '' ELSE ISNULL(@지점장A코드,'') END
    SET @지점장코드       = CASE WHEN @지점장코드       = '0' THEN '' ELSE ISNULL(@지점장코드,'') END
    SET @팀장A코드        = CASE WHEN @팀장A코드        = '0' THEN '' ELSE ISNULL(@팀장A코드,'') END
    SET @팀장코드         = CASE WHEN @팀장코드         = '0' THEN '' ELSE ISNULL(@팀장코드,'') END
    SET @추가수수료코드1  = CASE WHEN @추가수수료코드1  = '0' THEN '' ELSE ISNULL(@추가수수료코드1,'') END
    SET @추가수수료코드2  = CASE WHEN @추가수수료코드2  = '0' THEN '' ELSE ISNULL(@추가수수료코드2,'') END
    SET @추가수수료코드3  = CASE WHEN @추가수수료코드3  = '0' THEN '' ELSE ISNULL(@추가수수료코드3,'') END
    SET @추가수수료코드4  = CASE WHEN @추가수수료코드4  = '0' THEN '' ELSE ISNULL(@추가수수료코드4,'') END
    SET @추가수수료코드5  = CASE WHEN @추가수수료코드5  = '0' THEN '' ELSE ISNULL(@추가수수료코드5,'') END
    SET @추가수수료코드6  = CASE WHEN @추가수수료코드6  = '0' THEN '' ELSE ISNULL(@추가수수료코드6,'') END
    SET @추가수수료코드7  = CASE WHEN @추가수수료코드7  = '0' THEN '' ELSE ISNULL(@추가수수료코드7,'') END
    SET @추가수수료코드8  = CASE WHEN @추가수수료코드8  = '0' THEN '' ELSE ISNULL(@추가수수료코드8,'') END
    SET @추가수수료코드9  = CASE WHEN @추가수수료코드9  = '0' THEN '' ELSE ISNULL(@추가수수료코드9,'') END
    SET @추가수수료코드10 = CASE WHEN @추가수수료코드10 = '0' THEN '' ELSE ISNULL(@추가수수료코드10,'') END
    SET @추가수수료코드11 = CASE WHEN @추가수수료코드11 = '0' THEN '' ELSE ISNULL(@추가수수료코드11,'') END
    SET @추가수수료코드12 = CASE WHEN @추가수수료코드12 = '0' THEN '' ELSE ISNULL(@추가수수료코드12,'') END
    SET @추가수수료코드13 = CASE WHEN @추가수수료코드13 = '0' THEN '' ELSE ISNULL(@추가수수료코드13,'') END
    SET @추가수수료코드14 = CASE WHEN @추가수수료코드14 = '0' THEN '' ELSE ISNULL(@추가수수료코드14,'') END
    SET @추가수수료코드15 = CASE WHEN @추가수수료코드15 = '0' THEN '' ELSE ISNULL(@추가수수료코드15,'') END

    IF @구분 = 'D'
    BEGIN
        DELETE x
        FROM   수수료기유지지급액업로드_미래라이프 AS x
        WHERE  마감월 =  left(@마감월,6)
        AND    등록자 = @등록자

        RETURN
    END -- END OF IF : D

    IF @구분 = 'I'
    BEGIN
        -- 숫자 데이터 값 정의 ----------------------------------------------------------------------------
        BEGIN TRY
            SET  @N지급회차       = CASE WHEN ISNULL(@지급회차,'') = ''       THEN 0 ELSE CONVERT(INT,@지급회차) END
            SET  @N지급수수료     = CASE WHEN ISNULL(@지급수수료,'') = ''     THEN 0 ELSE CONVERT(NUMERIC(13,3),@지급수수료) END
            SET  @N보험료         = CASE WHEN ISNULL(@보험료,'') = ''         THEN 0 ELSE CONVERT(NUMERIC(13,3),@보험료) END
            SET  @N환산보험료     = CASE WHEN ISNULL(@환산보험료,'') = ''     THEN 0 ELSE CONVERT(NUMERIC(13,3),@환산보험료) END

            SET  @N사업단장수수료 = CASE WHEN ISNULL(@사업단장수수료,'') = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@사업단장수수료) END
            SET  @N지사장수수료   = CASE WHEN ISNULL(@지사장수수료,'')   = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@지사장수수료) END
            SET  @N이사수수료     = CASE WHEN ISNULL(@이사수수료,'')     = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@이사수수료) END
            SET  @N본부장수수료   = CASE WHEN ISNULL(@본부장수수료,'')   = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@본부장수수료) END
            SET  @N지점장A수수료  = CASE WHEN ISNULL(@지점장A수수료,'')  = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@지점장A수수료) END
            SET  @N지점장수수료   = CASE WHEN ISNULL(@지점장수수료,'')   = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@지점장수수료) END
            SET  @N팀장A수수료    = CASE WHEN ISNULL(@팀장A수수료,'')    = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@팀장A수수료) END
            SET  @N팀장수수료     = CASE WHEN ISNULL(@팀장수수료,'')     = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@팀장수수료) END
            SET  @N추가수수료1    = CASE WHEN ISNULL(@추가수수료1,'')    = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료1) END
            SET  @N추가수수료2    = CASE WHEN ISNULL(@추가수수료2,'')    = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료2) END
            SET  @N추가수수료3    = CASE WHEN ISNULL(@추가수수료3,'')    = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료3) END
            SET  @N추가수수료4    = CASE WHEN ISNULL(@추가수수료4,'')    = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료4) END
            SET  @N추가수수료5    = CASE WHEN ISNULL(@추가수수료5,'')    = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료5) END
            SET  @N추가수수료6    = CASE WHEN ISNULL(@추가수수료6,'')    = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료6) END
            SET  @N추가수수료7    = CASE WHEN ISNULL(@추가수수료7,'')    = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료7) END
            SET  @N추가수수료8    = CASE WHEN ISNULL(@추가수수료8,'')    = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료8) END
            SET  @N추가수수료9    = CASE WHEN ISNULL(@추가수수료9,'')    = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료9) END
            SET  @N추가수수료10   = CASE WHEN ISNULL(@추가수수료10,'')   = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료10) END
            SET  @N추가수수료11   = CASE WHEN ISNULL(@추가수수료11,'')   = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료11) END
            SET  @N추가수수료12   = CASE WHEN ISNULL(@추가수수료12,'')   = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료12) END
            SET  @N추가수수료13   = CASE WHEN ISNULL(@추가수수료13,'')   = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료13) END
            SET  @N추가수수료14   = CASE WHEN ISNULL(@추가수수료14,'')   = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료14) END
            SET  @N추가수수료15   = CASE WHEN ISNULL(@추가수수료15,'')   = ''  THEN 0 ELSE CONVERT(NUMERIC(13,3),@추가수수료15) END
        END TRY
        BEGIN CATCH
            SELECT @S_MSG  = '[증권번호]:'+@증권번호+' 에러가 발생 하였습니다.';
            RAISERROR(@S_MSG,16, 1, '', '', '')
            RETURN
        END CATCH

        -- 증권번호 공백값인 경우 강제 부여 ------------------------------------------------------------------------
        IF ISNULL(@증권번호,'') = ''
        BEGIN
            SET @S증권번호 = LEFT(@마감월,6)+'-'+@SEQ
        END
        ELSE BEGIN
            SET @S증권번호 = @증권번호
        END -- END OF IF~ELSE

        --보험사명 재설정
        SET @보험사코드 = (CASE @보험사코드
                              WHEN '미래에셋' THEN '미래에셋생명'
                              WHEN '알리안츠생명' THEN 'ABL생명'
                              WHEN '메리츠' THEN '메리츠화재'
                              ELSE @보험사코드
                          END)

        --set @보험사코드 = isnull((SELECT 보험사코드 FROM 보험사코드 WHERE 보험사명 = @보험사코드),@보험사코드)

        SET @보험사코드 = ISNULL((
                              SELECT  CD_CODE
                              FROM    SY_HRCODE (NOLOCK) 
                              WHERE   LTRIM(RTRIM(NM_CODE)) = @보험사코드
                              AND     CL_CODE = 'IS01'
                              AND     CD_CODE <> '*'
                          ),@보험사코드)

        -- INSERT --------------------------------------------------------------------------------------
        INSERT INTO 수수료기유지지급액업로드_미래라이프(
            마감월,수수료구분,수수료명,수금사원코드,보험사코드,증권번호,계약일자,상품명
            ,보험료,환산보험료,지급회차,지급수수료
            ,사업단장코드,지사장코드,이사코드,본부장코드,지점장A코드,지점장코드,팀장A코드,팀장코드
            ,추가수수료코드1,추가수수료코드2,추가수수료코드3,추가수수료코드4,추가수수료코드5
            ,추가수수료코드6,추가수수료코드7,추가수수료코드8,추가수수료코드9,추가수수료코드10
            ,추가수수료코드11,추가수수료코드12,추가수수료코드13,추가수수료코드14,추가수수료코드15
            ,사업단장수수료,지사장수수료,이사수수료,본부장수수료,지점장A수수료,지점장수수료,팀장A수수료,팀장수수료
            ,추가수수료1,추가수수료2,추가수수료3,추가수수료4,추가수수료5
            ,추가수수료6,추가수수료7,추가수수료8,추가수수료9,추가수수료10
            ,추가수수료11,추가수수료12,추가수수료13,추가수수료14,추가수수료15
            ,계약자명,상품종류,등록자,시스템일자
        )
        SELECT  LEFT(@마감월,6) AS 마감월
                ,@수수료구분,@수수료명,@수금사원코드,@보험사코드,@S증권번호
                ,REPLACE(@계약일자,'-','') AS 계약일자
                ,@상품명,@N보험료,@N환산보험료,@N지급회차,@N지급수수료
                ,@사업단장코드,@지사장코드,@이사코드,@본부장코드,@지점장A코드,@지점장코드,@팀장A코드,@팀장코드
                ,@추가수수료코드1,@추가수수료코드2,@추가수수료코드3,@추가수수료코드4,@추가수수료코드5
                ,@추가수수료코드6,@추가수수료코드7,@추가수수료코드8,@추가수수료코드9,@추가수수료코드10
                ,@추가수수료코드11,@추가수수료코드12,@추가수수료코드13,@추가수수료코드14,@추가수수료코드15
                ,@N사업단장수수료,@N지사장수수료,@N이사수수료,@N본부장수수료,@N지점장A수수료,@N지점장수수료,@N팀장A수수료,@N팀장수수료
                ,@N추가수수료1,@N추가수수료2,@N추가수수료3,@N추가수수료4,@N추가수수료5
                ,@N추가수수료6,@N추가수수료7,@N추가수수료8,@N추가수수료9,@N추가수수료10
                ,@N추가수수료11,@N추가수수료12,@N추가수수료13,@N추가수수료14,@N추가수수료15
                ,@계약자명,@상품종류,@등록자
                ,GETDATE() AS 시스템일자
    END -- END OF IF : I
END
