
-- =============================================
-- Author:      임준용
-- Create date: 2018-05-18
-- DescriptiON:	증명서발급신청 조회

-- exec P_M증명서발급신청_조회 N'0000000000',N'20000101',N'99991231',N'C105',N'admin',N'',N''
-- =============================================
CREATE PROCEDURE [dbo].[P_M증명서발급신청_조회]
    @점포코드         AS VARCHAR(10) 
    ,@시작일자        AS VARCHAR(8)
    ,@종료일자        AS VARCHAR(8)
    ,@증명서종류      AS VARCHAR(10)
    ,@발급대상사번    AS VARCHAR(10)
    ,@신청및승인상태  AS VARCHAR(10)
    ,@발행여부        AS VARCHAR(1)
AS
BEGIN
     SET NOCOUNT ON;

     if @발급대상사번 = 'admin' set @점포코드 = '0000000000'

     /*
     exec dbo.P_CertificateIssuePgm_증명서발급및신청_조회
        @점포코드
        ,@시작일자
        ,@종료일자
        ,@증명서종류
        ,@발급대상사번
        ,@신청및승인상태
        ,@발행여부
    */

    EXEC P_CertificateIssuePgm_NEW_증명서발급및신청_조회
        @점포코드
        ,@발급대상사번
        ,@시작일자
        ,@종료일자
        ,@증명서종류
        ,@신청및승인상태
        ,@발행여부
END

