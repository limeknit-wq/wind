
-- =============================================
-- Author: 임준용
-- Create date: 2021-05-12
-- Description: 전자서명 본인증증, KCB 요청전문 로그

-- select * from 전자서명_KCB_LOG_REQ
-- =============================================
CREATE PROCEDURE [dbo].[P_전자서명_KCB_LOG_REQ]
(
    @TX_SEQ_NO       VARCHAR(25) = '' -- 모듈내부생성 일련번호
    ,@MDL_TKN        VARCHAR(80) = '' -- KCB전문인증 토큰
    ,@SERVICE_NAME   VARCHAR(25) = '' -- 전문서비스명
    ,@RETURN_URL     VARCHAR(100) = '' -- 결과전송URL
    ,@SITE_NAME      VARCHAR(50) = '' -- 사이트명
    ,@SITE_URL       VARCHAR(100) = '' -- 요청을 보내는 사이트 URL
    ,@RQST_CAUS_CD   VARCHAR(3) = '' -- 인증요청사유코드 [00:회원가입, 01:성인인증, 02:회원정보수정, 03:비밀번호찾기, 04:상품구매, 99:기타]
    ,@RETURN_MSG     VARCHAR(100) = '' -- 응답전문에서 다시 돌려받을 메세지
    ,@RSLT_CD        VARCHAR(15) = '' -- 처리결과응답코드
    ,@RSLT_MSG       VARCHAR(100) = '' -- 처리결과응답메세지
    ,@CP_CD          VARCHAR(30) = '' -- KCB발급-회사코드
    ,@REMOTE_IP      VARCHAR(128) = '' -- 요청을처리하는 IP, KCB-IP
    ,@CHNL_CD        VARCHAR(30) = '' -- 체널코드
    ,@SERVER_IP      VARCHAR(128) = '' -- 요청을보내는 IP
    ,@MSG_VER        VARCHAR(10) = '' -- 암호화모듈
    ,@MDL_VER        VARCHAR(30) = '' -- 암호화모듈버전
    ,@USER_INSERT    VARCHAR(30) = '' -- 등록한 WEB 로그인 아이디
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
        @S_FORM_TYPE VARCHAR(10) -- 전문구분[SMS, I-PIN,CARD]

    -- 휴대폰인증, 아이핀인증 구분
    SET @S_FORM_TYPE = CASE
                           WHEN @SERVICE_NAME LIKE 'IDS_HS_POPUP%' THEN 'SMS' -- 휴대폰인증
                           WHEN @SERVICE_NAME LIKE 'TIS_IPIN_POPUP%' THEN 'I-PIN' -- 아이핀인증
                           WHEN @SERVICE_NAME LIKE 'CID_CARD_POPUP%' THEN 'CARD' -- 카드인증
                           ELSE ''
                       END

    INSERT INTO 전자서명_KCB_LOG_REQ(
        TX_SEQ_NO,MDL_TKN,FORM_TYPE,SERVICE_NAME,RETURN_URL,SITE_NAME
        ,SITE_URL,RQST_CAUS_CD,RETURN_MSG,RSLT_CD,RSLT_MSG,CP_CD
        ,REMOTE_IP,CHNL_CD,SERVER_IP,MSG_VER,MDL_VER,USER_INSERT
    )VALUES(
        @TX_SEQ_NO,@MDL_TKN,@S_FORM_TYPE,@SERVICE_NAME,@RETURN_URL,@SITE_NAME
        ,@SITE_URL,@RQST_CAUS_CD,@RETURN_MSG,@RSLT_CD,@RSLT_MSG,@CP_CD
        ,@REMOTE_IP,@CHNL_CD,@SERVER_IP,@MSG_VER,@MDL_VER,@USER_INSERT
    )
END


