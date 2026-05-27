
-- =============================================
-- Author:	임준용
-- Create date: 2021-07-08
-- Description:	인사조직 > 신청서(후보자) > 후보자등록, 전자서명문자발송

-- select * from ums_data
-- select * from ums_log

-- exec P_전자서명_문자발송 '','20210802','4585','','전자서명','admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_전자서명_문자발송]
(
    @구분        VARCHAR(20) = ''
    ,@신청일자   VARCHAR(10) = ''
    ,@일련번호   VARCHAR(20) = ''
    ,@발송구분   VARCHAR(20) = '' -- 전자서명,필수첨부파일
    ,@등록자     VARCHAR(20) = ''
)
AS
BEGIN
    declare
        @S_Cmid     varchar(32)
        ,@S구분     varchar(20)
        ,@발송내용  VARCHAR(MAX)

    set @S_Cmid = 'INSA_SIGN_'+replace(replace(replace(convert(varchar(26),getdate(),126),'.',''),':',''),'-','')

    IF @발송구분 NOT IN('전자서명','필수첨부파일')
    BEGIN
        RAISERROR('발송방식이 잘못되었습니다, 관리자에게 문의하세요.',16, 1, '', '', '')
        RETURN
    END -- END OF IF

    SELECT  A.사원코드
            ,ISNULL(A.휴대폰1,'')+ISNULL(A.휴대폰2,'')+ISNULL(A.휴대폰3,'') AS 수신번호
            ,ISNULL(A.성명,'') AS 수신자명
            ,CONVERT(VARCHAR(30),'') AS 발신번호
            ,CONVERT(VARCHAR(100),'') AS 발신자명
            ,CONVERT(VARCHAR(MAX),'') AS 발송내용
            ,B.사업단
            ,@S_CMID AS CMID
            ,@발송구분 AS 발송구분
            ,@등록자 AS 등록자
            ,GETDATE() AS 요청일시
    INTO    #TMP_발신정보
    FROM    사원_후보자_영업사원 AS A (NOLOCK)
    LEFT OUTER JOIN
            점포마스터V AS B (NOLOCK)
    ON      A.직상점포 = B.점포코드
    AND     B.폐쇄일자 = '99991231' -- 현재조직기준
    WHERE   신청일자 = @신청일자
    AND     일련번호 = @일련번호

    IF (SELECT COUNT(*) FROM #TMP_발신정보) = 0
    BEGIN
        RAISERROR('발송대상이 없습니다.',16, 1, '', '', '')
        RETURN
    END -- END OF IF

    -- 사업단에 따라 발신번호 틀려짐, 각 사업단에 협회지점정보 전화번호항목에 발신번호 입력
    -- 해당 전화번호는 비즈뿌리오에 등록되어 있어야 사용가능, 메가담당자가 처리함
    UPDATE  A
    SET     A.발신번호 = REPLACE(ISNULL((SELECT 전화번호 FROM 점포마스터 AS S1 (NOLOCK) WHERE S1.점포코드 = A.사업단),''),'-','')
    FROM    #TMP_발신정보 AS A

    IF (SELECT 발신번호 FROM #TMP_발신정보) = ''
    BEGIN
        RAISERROR('등록된 발신번호가 없습니다, 관리자에게 문의하세요.',16, 1, '', '', '')
        RETURN
    END -- END OF IF

    IF @발송구분 = '전자서명'
    BEGIN
        SET @발송내용 = ''
        SET @발송내용 = @발송내용 + '메가㈜ 위촉계약서 체결을 위해 아래와 같이 링크를 보내드리오니 클릭하시고 절차대로 진행해 주시기 바랍니다.'
        SET @발송내용 = @발송내용 + CHAR(10)+CHAR(13)+CHAR(10)+CHAR(13)+'https://sign.megafn.com'
    END -- END OF IF

    IF @발송구분 = '필수첨부파일'
    BEGIN
        SET @발송내용 = ''
        SET @발송내용 = @발송내용 + '메가㈜ 위촉계약서 체결을 위한 필수첨부파일 제출을 위해 아래와 같이 링크를 보내드리오니 클릭하시고 절차대로 진행해 주시기 바랍니다.'
        SET @발송내용 = @발송내용 + CHAR(10)+CHAR(13)+CHAR(10)+CHAR(13)+'https://sign.megafn.com'
    END -- END OF IF

    UPDATE  A
    SET     A.발송내용 = @발송내용
    FROM    #TMP_발신정보 AS A

    INSERT INTO UMS_DATA(
        CMID ,MSG_TYPE ,STATUS ,REQUEST_TIME ,DEST_PHONE ,DEST_NAME ,SEND_PHONE ,SEND_NAME ,MSG_BODY
        ,ETC1,ETC2,ETC3,ETC4
    )
    SELECT  CMID
            ,5 AS MSG_TYPE -- MMS
            ,0 AS [STATUS]
            ,요청일시 AS REQUEST_TIME
            ,수신번호 AS DEST_PHONE
            ,수신자명 AS DEST_PHONE
            ,발신번호 AS SEND_PHONE
            ,발신자명 AS SEND_NAME
            ,발송내용 AS MSG_BODY
            ,발송구분 AS ETC1
            ,사원코드 AS ETC2
            ,사업단 AS ETC3
            ,등록자 AS ETC4
    FROM    #TMP_발신정보

    -- 발송이력 처리
    IF @@ROWCOUNT >= 1 AND @발송구분 = '전자서명'
    BEGIN
        UPDATE  A
        SET     A.전자서명문자발송여부 = 'Y'
                ,A.전자서명문자발송일시 = GETDATE()
        FROM    사원_후보자_영업사원 AS A (NOLOCK)
        WHERE   신청일자 = @신청일자
        AND     일련번호 = @일련번호
    END -- END OF IF
END
