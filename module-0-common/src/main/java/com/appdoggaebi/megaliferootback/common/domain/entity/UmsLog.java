package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "ums_log")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(UmsLog.Id.class)
public class UmsLog {

    @jakarta.persistence.Id
    @Column(name = "cmid", length = 32)
    private String cmid;

    @jakarta.persistence.Id
    @Column(name = "umid", length = 32)
    private String umid;

    @jakarta.persistence.Id
    @Column(name = "msg_type")
    private Short msgType;

    @jakarta.persistence.Id
    @Column(name = "status")
    private Short status;

    @jakarta.persistence.Id
    @Column(name = "request_time")
    private LocalDateTime requestTime;

    @jakarta.persistence.Id
    @Column(name = "send_time")
    private LocalDateTime sendTime;

    @jakarta.persistence.Id
    @Column(name = "report_time")
    private LocalDateTime reportTime;

    @jakarta.persistence.Id
    @Column(name = "dest_phone", length = 20)
    private String destPhone;

    @jakarta.persistence.Id
    @Column(name = "dest_name", length = 20)
    private String destName;

    @jakarta.persistence.Id
    @Column(name = "send_phone", length = 20)
    private String sendPhone;

    @jakarta.persistence.Id
    @Column(name = "send_name", length = 20)
    private String sendName;

    @jakarta.persistence.Id
    @Column(name = "subject", length = 128)
    private String subject;

    @jakarta.persistence.Id
    @Column(name = "msg_body", length = 2000)
    private String msgBody;

    @jakarta.persistence.Id
    @Column(name = "wap_url", length = 100)
    private String wapUrl;

    @jakarta.persistence.Id
    @Column(name = "cover_flag")
    private Short coverFlag;

    @jakarta.persistence.Id
    @Column(name = "sms_flag")
    private Short smsFlag;

    @jakarta.persistence.Id
    @Column(name = "reply_flag")
    private Short replyFlag;

    @jakarta.persistence.Id
    @Column(name = "retry_cnt")
    private Short retryCnt;

    @jakarta.persistence.Id
    @Column(name = "fax_file", length = 1000)
    private String faxFile;

    @jakarta.persistence.Id
    @Column(name = "vxml_file", length = 50)
    private String vxmlFile;

    @jakarta.persistence.Id
    @Column(name = "call_result")
    private Integer callResult;

    @jakarta.persistence.Id
    @Column(name = "use_page")
    private Integer usePage;

    @jakarta.persistence.Id
    @Column(name = "use_time")
    private Integer useTime;

    @jakarta.persistence.Id
    @Column(name = "sn_result")
    private Short snResult;

    @jakarta.persistence.Id
    @Column(name = "wap_info", columnDefinition = "char(10)")
    private String wapInfo;

    @jakarta.persistence.Id
    @Column(name = "cinfo", length = 32)
    private String cinfo;

    @jakarta.persistence.Id
    @Column(name = "etc1", columnDefinition = "char(50)")
    private String etc1;

    @jakarta.persistence.Id
    @Column(name = "etc2", columnDefinition = "char(50)")
    private String etc2;

    @jakarta.persistence.Id
    @Column(name = "etc3", columnDefinition = "char(50)")
    private String etc3;

    @jakarta.persistence.Id
    @Column(name = "etc4", columnDefinition = "char(50)")
    private String etc4;

    @jakarta.persistence.Id
    @Column(name = "etc5", columnDefinition = "char(50)")
    private String etc5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String cmid;
        private String umid;
        private Short msgType;
        private Short status;
        private LocalDateTime requestTime;
        private LocalDateTime sendTime;
        private LocalDateTime reportTime;
        private String destPhone;
        private String destName;
        private String sendPhone;
        private String sendName;
        private String subject;
        private String msgBody;
        private String wapUrl;
        private Short coverFlag;
        private Short smsFlag;
        private Short replyFlag;
        private Short retryCnt;
        private String faxFile;
        private String vxmlFile;
        private Integer callResult;
        private Integer usePage;
        private Integer useTime;
        private Short snResult;
        private String wapInfo;
        private String cinfo;
        private String etc1;
        private String etc2;
        private String etc3;
        private String etc4;
        private String etc5;
    }
}