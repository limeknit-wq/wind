package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "SDK_SMS_SEND")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SdkSmsSend {

    @Id
    @Column(name = "IDX")
    private Long idx;

    @Column(name = "USER_ID", length = 10)
    private String userId;

    @Column(name = "SUBJECT", length = 100)
    private String subject;

    @Column(name = "SMS_MSG", length = 100)
    private String smsMsg;

    @Column(name = "CALLBACK_URL", length = 100)
    private String callbackUrl;

    @Column(name = "NOW_DATE", length = 20)
    private String nowDate;

    @Column(name = "SCHEDULE_TYPE", length = 10)
    private String scheduleType;

    @Column(name = "SEND_DATE", length = 20)
    private String sendDate;

    @Column(name = "CALLBACK", length = 50)
    private String callback;

    @Column(name = "DEST_INFO", length = 100)
    private String destInfo;

    @Column(name = "CDR_ID", length = 100)
    private String cdrId;

}