
-- =============================================
-- Author:	임준용
-- Create date: 2021-07-08
-- Description:	인사조직 > 신청서(후보자) > 전자서명 이력관리, 전자서명문자발송

-- select * from ums_data
-- select * from ums_log

-- exec P_전자서명_문자발송_기위촉자 '','210813110645KC005542','전자서명','admin'
-- =============================================
CREATE PROCEDURE [dbo].[P_전자서명_문자발송_기위촉자]
(
    @구분        VARCHAR(20) = ''
    ,@TX_SEQ_NO  VARCHAR(25) = '' -- KCB본인인증 일련번호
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

    SELECT  A.사원코드,A.사업단코드
            -- ,휴대전화번호 AS 수신번호
            ,ISNULL(B.휴대폰1+B.휴대폰2+B.휴대폰3,'') AS 수신번호 -- 인증당시 휴대폰 -> 사원의 현재 휴대폰번호로
            ,ISNULL(A.성명,'') AS 수신자명
            ,CONVERT(VARCHAR(30),'') AS 발신번호
            ,CONVERT(VARCHAR(100),'') AS 발신자명
            ,CONVERT(VARCHAR(MAX),'') AS 발송내용
            ,@S_CMID AS CMID
            ,@발송구분 AS 발송구분
            ,@등록자 AS 등록자
            ,GETDATE() AS 요청일시
    INTO    #TMP_발신정보
    FROM    전자서명_동의내역 AS A (NOLOCK)
    LEFT OUTER JOIN
            사원마스터 AS B (NOLOCK)
    ON      A.사원코드 = B.사원코드
    WHERE   TX_SEQ_NO = @TX_SEQ_NO

    IF (SELECT COUNT(*) FROM #TMP_발신정보) = 0
    BEGIN
        RAISERROR('발송대상이 없습니다.',16, 1, '', '', '')
        RETURN
    END -- END OF IF

    IF (SELECT 수신번호 FROM #TMP_발신정보) = ''
    BEGIN
        RAISERROR('등록된 수신번호가 없습니다, 사원정보를 확인해주세요.',16, 1, '', '', '')
        RETURN
    END -- END OF IF

    -- 사업단에 따라 발신번호 틀려짐, 각 사업단에 협회지점정보 전화번호항목에 발신번호 입력
    -- 해당 전화번호는 비즈뿌리오에 등록되어 있어야 사용가능, 메가담당자가 처리함
    UPDATE  A
    SET     A.발신번호 = REPLACE(ISNULL((SELECT 전화번호 FROM 점포마스터 AS S1 (NOLOCK) WHERE S1.점포코드 = A.사업단코드),''),'-','')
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
        SET @발송내용 = @발송내용 + CHAR(10)+CHAR(13)+CHAR(10)+CHAR(13)+'http://sign.megafn.com'
    END -- END OF IF

    IF @발송구분 = '필수첨부파일'
    BEGIN
        SET @발송내용 = ''
        SET @발송내용 = @발송내용 + '메가㈜ 위촉계약서 체결을 위한 필수첨부파일 제출을 위해 아래와 같이 링크를 보내드리오니 클릭하시고 절차대로 진행해 주시기 바랍니다.'
        SET @발송내용 = @발송내용 + CHAR(10)+CHAR(13)+CHAR(10)+CHAR(13)+'http://sign.megafn.com'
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
            ,사업단코드 AS ETC3
            ,등록자 AS ETC4
    FROM    #TMP_발신정보
END
