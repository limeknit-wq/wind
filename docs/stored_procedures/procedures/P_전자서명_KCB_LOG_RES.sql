
-- =============================================
-- Author: 임준용
-- Create date: 2021-05-12
-- Description: 전자서명 본인증증, KCB 응답전문 로그

-- select * from 전자서명_KCB_LOG_RES
-- =============================================
CREATE PROCEDURE [dbo].[P_전자서명_KCB_LOG_RES](
    @TX_SEQ_NO         VARCHAR(25) = '' -- 모듈내부생성 일련번호
    ,@MDL_TKN          VARCHAR(80) = '' -- KCB전문인증 토큰
    ,@SERVICE_NAME     VARCHAR(25) = '' -- 전문서비스명
    ,@RETURN_MSG       VARCHAR(100) = '' -- 응답전문에서 다시 돌려받을 메세지
    ,@RSLT_CD          VARCHAR(15) = '' -- 처리결과응답코드
    ,@RSLT_MSG         VARCHAR(100) = '' -- 처리결과응답메세지
    ,@CP_CD            VARCHAR(30) = '' -- KCB발급-회사코드
    ,@REMOTE_IP        VARCHAR(128) = '' -- 요청을처리하는 IP, KCB-IP
    ,@SERVER_IP        VARCHAR(128) = '' -- 요청을보내는 IP
    ,@MSG_VER          VARCHAR(10) = '' -- 암호화모듈
    ,@MDL_VER          VARCHAR(30) = '' -- 암호화모듈버전
    ,@CI_UPDATE        VARCHAR(2) = '' -- CI업데이트횟수
    ,@TEL_NO           VARCHAR(15) = '' -- 휴대전화번호
    ,@RSLT_BIRTHDAY    VARCHAR(8) = '' -- 생년월일(YYYYMMDD)
    ,@TEL_COM_CD       VARCHAR(2) = '' -- 통신사구분코드, [01:SKT, 02:KT, 03:LGU+, 04:알뜰폰SKT, 05:알뜰폰KT, 06:알뜰폰LGU+]
    ,@DI               VARCHAR(100) = '' -- DI,중복가입확인정보
    ,@CI               VARCHAR(100) = '' -- CI,연계정보확인정보
    ,@RSLT_NTV_FRNR_CD VARCHAR(1) = '' -- 내외국인 구분 (내국인:L, 외국인:F)
    ,@RSLT_SEX_CD      VARCHAR(1) = '' -- 성별 (남자:M, 여자:F)
    ,@RSLT_NAME        VARCHAR(80) = '' -- 성명
    ,@USER_INSERT      VARCHAR(30) = '' -- 등록한 WEB 로그인 아이디

    -- 2021-08-31 추가
    ,@CRD_CD           VARCHAR(2) = '' -- // 카드사 구분코드 - 국민카드:KB, 롯데카드:LT, 삼성카드:SS, 신한카드:SH, 하나카드:HN, 현대카드:HD, 비씨카드:BC
    ,@CI_RQST_DT_TM    VARCHAR(20) = '' -- CI수정일자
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

    IF @S_FORM_TYPE = 'SMS'
    BEGIN
        INSERT INTO 전자서명_KCB_LOG_RES(
            TX_SEQ_NO,MDL_TKN,FORM_TYPE,SERVICE_NAME,RETURN_MSG,RSLT_CD
            ,RSLT_MSG,CP_CD,REMOTE_IP,SERVER_IP,MSG_VER
            ,MDL_VER,CI_UPDATE,TEL_NO,RSLT_BIRTHDAY,TEL_COM_CD,DI
            ,CI,RSLT_NTV_FRNR_CD,RSLT_SEX_CD,RSLT_NAME,USER_INSERT
        )VALUES(
            @TX_SEQ_NO,@MDL_TKN,@S_FORM_TYPE,@SERVICE_NAME,@RETURN_MSG,@RSLT_CD
            ,@RSLT_MSG,@CP_CD,@REMOTE_IP,@SERVER_IP,@MSG_VER
            ,@MDL_VER,@CI_UPDATE,@TEL_NO,@RSLT_BIRTHDAY,@TEL_COM_CD,@DI
            ,@CI,@RSLT_NTV_FRNR_CD,@RSLT_SEX_CD,@RSLT_NAME,@USER_INSERT
        )
    END

    IF @S_FORM_TYPE = 'I-PIN'
    BEGIN
        INSERT INTO 전자서명_KCB_LOG_RES(
            TX_SEQ_NO,MDL_TKN,FORM_TYPE,SERVICE_NAME,RETURN_MSG,RSLT_CD
            ,RSLT_MSG,CP_CD,REMOTE_IP,SERVER_IP,MSG_VER
            ,MDL_VER,CI_UPDATE,TEL_NO,RSLT_BIRTHDAY,TEL_COM_CD,DI
            ,CI,RSLT_NTV_FRNR_CD,RSLT_SEX_CD,RSLT_NAME,USER_INSERT
        )VALUES(
            @TX_SEQ_NO,@MDL_TKN,@S_FORM_TYPE,@SERVICE_NAME,@RETURN_MSG,@RSLT_CD
            ,@RSLT_MSG,@CP_CD,@REMOTE_IP,@SERVER_IP,@MSG_VER
            ,@MDL_VER,@CI_UPDATE,@TEL_NO,@RSLT_BIRTHDAY,@TEL_COM_CD,@DI
            ,@CI,@RSLT_NTV_FRNR_CD,@RSLT_SEX_CD,@RSLT_NAME,@USER_INSERT
        )
    END

    -- 2021-08-31 추가, 카드인증
    IF @S_FORM_TYPE = 'CARD'
    BEGIN
        INSERT INTO 전자서명_KCB_LOG_RES(
            TX_SEQ_NO,MDL_TKN,FORM_TYPE,SERVICE_NAME,RETURN_MSG,RSLT_CD
            ,RSLT_MSG,CP_CD,CI_UPDATE,RSLT_BIRTHDAY,DI,CI
            ,RSLT_NTV_FRNR_CD,RSLT_SEX_CD,RSLT_NAME,USER_INSERT,CRD_CD,CI_RQST_DT_TM
        )VALUES(
            @TX_SEQ_NO,@MDL_TKN,@S_FORM_TYPE,@SERVICE_NAME,@RETURN_MSG,@RSLT_CD
            ,@RSLT_MSG,@CP_CD,@CI_UPDATE,@RSLT_BIRTHDAY,@DI,@CI
            ,@RSLT_NTV_FRNR_CD,@RSLT_SEX_CD,@RSLT_NAME,@USER_INSERT,@CRD_CD,@CI_RQST_DT_TM
        )
    END
END


