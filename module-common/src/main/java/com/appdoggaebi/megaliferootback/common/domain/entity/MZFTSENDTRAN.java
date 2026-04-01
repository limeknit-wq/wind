package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "MZFTSENDTRAN")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class MZFTSENDTRAN {

    @Id
    @Column(name = "SN", length = 100)
    private String sn;

    @Column(name = "SENDER_KEY", length = 40)
    private String senderKey;

    @Column(name = "CHANNEL", length = 1)
    private String channel;

    @Column(name = "SND_TYPE", length = 1)
    private String sndType;

    @Column(name = "PHONE_NUM", length = 16)
    private String phoneNum;

    @Column(name = "TMPL_CD", length = 30)
    private String tmplCd;

    @Column(name = "SUBJECT", length = 40)
    private String subject;

    @Column(name = "SND_MSG", length = 1000)
    private String sndMsg;

    @Column(name = "SMS_SND_MSG", length = 2000)
    private String smsSndMsg;

    @Column(name = "SMS_SND_NUM", length = 16)
    private String smsSndNum;

    @Column(name = "REQ_DEPT_CD", length = 50)
    private String reqDeptCd;

    @Column(name = "REQ_USR_ID", length = 50)
    private String reqUsrId;

    @Column(name = "REQ_DTM", length = 14)
    private String reqDtm;

    @Column(name = "SND_DTM", length = 14)
    private String sndDtm;

    @Column(name = "RSLT_CD", length = 4)
    private String rsltCd;

    @Column(name = "RCPT_MSG", length = 250)
    private String rcptMsg;

    @Column(name = "RCPT_DTM", length = 14)
    private String rcptDtm;

    @Column(name = "SMS_SND_DTM", length = 14)
    private String smsSndDtm;

    @Column(name = "SMS_RSLT_CD", length = 4)
    private String smsRsltCd;

    @Column(name = "SMS_RCPT_MSG", length = 250)
    private String smsRcptMsg;

    @Column(name = "SMS_RCPT_DTM", length = 14)
    private String smsRcptDtm;

    @Column(name = "SMS_GB", length = 1)
    private String smsGb;

    @Column(name = "SMS_SND_YN", length = 1)
    private String smsSndYn;

    @Column(name = "TRAN_SN", length = 16)
    private String tranSn;

    @Column(name = "TRAN_STS", length = 1)
    private String tranSts;

    @Column(name = "AGENT_ID", length = 20)
    private String agentId;

    @Column(name = "SLOT1", length = 100)
    private String slot1;

    @Column(name = "SLOT2", length = 100)
    private String slot2;

    @Column(name = "TR_TYPE_CD", length = 1)
    private String trTypeCd;

    @Column(name = "ATTACHMENT", length = 4000)
    private String attachment;

    @Column(name = "USER_KEY", length = 30)
    private String userKey;

    @Column(name = "MSG_GRP_CD", length = 30)
    private String msgGrpCd;

    @Column(name = "AD_FLAG", length = 1)
    private String adFlag;

}