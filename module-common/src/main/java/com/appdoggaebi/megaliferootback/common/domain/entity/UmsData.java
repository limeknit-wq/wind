package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "ums_data")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class UmsData {

    @Id
    @Column(name = "cmid", length = 32)
    private String cmid;

    @Column(name = "umid", length = 32)
    private String umid;

    @Column(name = "msg_type")
    private Short msgType;

    @Column(name = "status")
    private Short status;

    @Column(name = "request_time")
    private LocalDateTime requestTime;

    @Column(name = "send_time")
    private LocalDateTime sendTime;

    @Column(name = "report_time")
    private LocalDateTime reportTime;

    @Column(name = "dest_phone", length = 20)
    private String destPhone;

    @Column(name = "dest_name", length = 20)
    private String destName;

    @Column(name = "send_phone", length = 20)
    private String sendPhone;

    @Column(name = "send_name", length = 20)
    private String sendName;

    @Column(name = "subject", length = 128)
    private String subject;

    @Column(name = "msg_body", length = 2000)
    private String msgBody;

    @Column(name = "wap_url", length = 100)
    private String wapUrl;

    @Column(name = "cover_flag")
    private Short coverFlag;

    @Column(name = "sms_flag")
    private Short smsFlag;

    @Column(name = "reply_flag")
    private Short replyFlag;

    @Column(name = "retry_cnt")
    private Short retryCnt;

    @Column(name = "fax_file", length = 1000)
    private String faxFile;

    @Column(name = "vxml_file", length = 50)
    private String vxmlFile;

    @Column(name = "call_result")
    private Integer callResult;

    @Column(name = "use_page")
    private Integer usePage;

    @Column(name = "use_time")
    private Integer useTime;

    @Column(name = "sn_result")
    private Short snResult;

    @Column(name = "wap_info", columnDefinition = "char(10)")
    private String wapInfo;

    @Column(name = "cinfo", length = 32)
    private String cinfo;

    @Column(name = "etc1", columnDefinition = "char(50)")
    private String etc1;

    @Column(name = "etc2", columnDefinition = "char(50)")
    private String etc2;

    @Column(name = "etc3", columnDefinition = "char(50)")
    private String etc3;

    @Column(name = "etc4", columnDefinition = "char(50)")
    private String etc4;

    @Column(name = "etc5", columnDefinition = "char(50)")
    private String etc5;

}