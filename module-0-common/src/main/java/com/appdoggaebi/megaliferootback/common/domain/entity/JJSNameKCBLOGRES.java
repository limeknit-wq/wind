package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "전자서명_KCB_LOG_RES")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(JJSNameKCBLOGRES.Id.class)
public class JJSNameKCBLOGRES {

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

    @Column(name = "SERVER_IP", length = 128)
    private String serverIp;

    @Column(name = "MSG_VER", length = 10)
    private String msgVer;

    @Column(name = "MDL_VER", length = 30)
    private String mdlVer;

    @Column(name = "CI_UPDATE", length = 2)
    private String ciUpdate;

    @Column(name = "TEL_NO", length = 15)
    private String telNo;

    @Column(name = "RSLT_BIRTHDAY", length = 8)
    private String rsltBirthday;

    @Column(name = "TEL_COM_CD", length = 2)
    private String telComCd;

    @Column(name = "CRD_CD", length = 2)
    private String crdCd;

    @Column(name = "DI", length = 100)
    private String di;

    @Column(name = "CI", length = 100)
    private String ci;

    @Column(name = "CI_RQST_DT_TM", length = 20)
    private String ciRqstDtTm;

    @Column(name = "RSLT_NTV_FRNR_CD", length = 1)
    private String rsltNtvFrnrCd;

    @Column(name = "RSLT_SEX_CD", length = 1)
    private String rsltSexCd;

    @Column(name = "RSLT_NAME", length = 80)
    private String rsltName;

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