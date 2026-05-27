


CREATE PROCEDURE [dbo].[P_OrgCmpPgm_계약서이력저장]
/*========================================================*/
-- 작성일   :   2016.05.18
-- 작성자   :   
-- 설명     :   점포정보관리 - 저장(본지점계약서 이력)
-- 변경이력 :
/*========================================================*/
    @MOD                AS  NVARCHAR(1)

,   @점포코드	        AS  NVARCHAR(10)
,   @일련번호              AS  BIGINT

,   @시작일자           AS  NVARCHAR(8)
,   @종료일자           AS  NVARCHAR(8)
,   @문서번호           AS  NVARCHAR(500)
,   @메모               AS  NVARCHAR(500)
,   @사용여부           AS  NVARCHAR(1)

,   @등록사원코드       AS  NVARCHAR(10)
AS

BEGIN
SET QUOTED_IDENTIFIER ON
SET NOCOUNT ON


	IF @MOD IN ('i','u') 
	BEGIN
        UPDATE  점포_계약서이력
        SET     시작일자    = @시작일자
        ,       종료일자    = @종료일자
        ,       문서번호    = @문서번호
        ,       메모        = @메모
        --,       YN_USE      = @YN_USE

        ,       수정사원코드= @등록사원코드
        ,       수정일자    = GETDATE()
        WHERE   1=1
        AND     점포코드    = @점포코드
        AND     일련번호       = @일련번호
        ;
    END

	IF @@ROWCOUNT = 0 -- 신규등록 ==============================================================================================================
	BEGIN
        INSERT INTO 점포_계약서이력
                (
                    점포코드

                ,   시작일자
                ,   종료일자
                ,   문서번호
                ,   메모
                ,   사용여부

                ,   등록사원코드
                ,   등록일자
                ,   수정사원코드
                ,   수정일자
                )
        VALUES  (
                    @점포코드

                ,   @시작일자
                ,   @종료일자
                ,   @문서번호
                ,   @메모
                ,   @사용여부

                ,   @등록사원코드
                ,   GETDATE()
                ,   @등록사원코드
                ,   GETDATE()
                )
        ;
    END

/*
    ELSE IF @MOD = 'D'
    BEGIN
        --DELETE
        --FROM    IS_OFFICE_CONTRACT_DOC
        --WHERE   1=1
        --AND     CD_COMPANY  = @CD_COMPANY
        --AND     SEQNO       = @SEQNO
        --;
        UPDATE  IS_OFFICE_CONTRACT_DOC
        SET     YN_USE      = 'F'

        ,       NO_MODIFY   = @NO_MODIFY
        ,       DT_MODIFY   = GETDATE()
        WHERE   1=1
        AND     CD_COMPANY  = @CD_COMPANY
        AND     SEQNO       = @SEQNO
        ;
    END
*/

END

