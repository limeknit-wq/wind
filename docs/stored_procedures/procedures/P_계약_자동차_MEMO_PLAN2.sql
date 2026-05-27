
-- =============================================
-- Author       :  
-- Create date  : 2017.07.06
-- Description  : 피보험자 메모 입출력
-- Page         :  설계목록 view  (O)
-- =============================================
CREATE PROCEDURE P_계약_자동차_MEMO_PLAN2
    -- Add the parameters for the stored procedure here
        @MODE           VARCHAR(4) 
    ,   @CUID           VARCHAR(20)     --고객고유고유번호
    ,   @MEMO           NVARCHAR(1000)  
    ,   @GUBUN          TINYINT
    ,   @USER_ID        VARCHAR(6)   --관리사원코드
    ,   @INPUT_ID       VARCHAR(10)--사원코드
    ,   @INPUT_NAME     VARCHAR(30)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;

    -- Insert statements for procedure here
    IF ( @MODE = 'SEL' )
    BEGIN
        SELECT  CONVERT( VARCHAR(10)
                       , REGIDATE
                       , 121
                       )                AS  REGIDATE
        ,       MEMO                    AS  MEMO
        ,       INPUT_NAME              AS  INPUT_NAME
        FROM    계약_자동차_MEMO_PLAN2
        WHERE   1=1
        AND     CUID    =  @CUID
        AND     GUBUN   IN ( 2, 3 )
        ORDER BY IDX DESC
    END

    IF ( @MODE = 'INS' )
    BEGIN
        INSERT INTO 계약_자동차_MEMO_PLAN2 (
                                              CUID
                                            , REGIDATE
                                            , MEMO
                                            , GUBUN
                                            , MEBR_CODE
                                            , INPUT_ID
                                            , INPUT_NAME
        ) VALUES                            (
                                              @CUID
                                            , GETDATE()
                                            , @MEMO
                                            , @GUBUN
                                            , @USER_ID
                                            , @INPUT_ID
                                            , @INPUT_NAME
                                            )
		exec P_계약_자동차_MEMO_PLAN2 'SEL',@CUID,@MEMO,@GUBUN,@USER_ID,@INPUT_ID,@INPUT_NAME
    END
END

 