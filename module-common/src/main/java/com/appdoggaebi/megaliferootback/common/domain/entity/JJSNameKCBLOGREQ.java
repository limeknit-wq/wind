package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "전자서명_KCB_LOG_REQ")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(JJSNameKCBLOGREQ.Id.class)
public class JJSNameKCBLOGREQ {

    @jakarta.persistence.Id
    @Column(name = "TX_SEQ_NO", length = 25)
    private String txSeqNo;

    @jakarta.persistence.Id
    @Column(name = "MDL_TKN", length = 80)
    private String mdlTkn;

    @Column(name = "FORM_TYPE", length = 10)
    private String formType;

    @Column(name = "SERVICE_NAME", length = 25)
    private String serviceName;

    @Column(name = "RETURN_URL", length = 100)
    private String returnUrl;

    @Column(name = "SITE_NAME", length = 50)
    private String siteName;

    @Column(name = "SITE_URL", length = 100)
    private String siteUrl;

    @Column(name = "RQST_CAUS_CD", length = 3)
    private String rqstCausCd;

    @Column(name = "RETURN_MSG", length = 100)
    private String returnMsg;

    @Column(name = "RSLT_CD", length = 15)
    private String rsltCd;

    @Column(name = "RSLT_MSG", length = 100)
    private String rsltMsg;

    @Column(name = "CP_CD", length = 30)
    private String cpCd;

    @Column(name = "REMOTE_IP", length = 128)
    private String remoteIp;

    @Column(name = "CHNL_CD", length = 30)
    private String chnlCd;

    @Column(name = "SERVER_IP", length = 128)
    private String serverIp;

    @Column(name = "MSG_VER", length = 10)
    private String msgVer;

    @Column(name = "MDL_VER", length = 30)
    private String mdlVer;

    @Column(name = "USER_INSERT", length = 30)
    private String userInsert;

    @Column(name = "DT_INSERT")
    private LocalDateTime dtInsert;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String txSeqNo;
        private String mdlTkn;
    }
}