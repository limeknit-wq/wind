package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "문자발송_발송결과이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(MJBSBSResultHistory.Id.class)
public class MJBSBSResultHistory {

    @jakarta.persistence.Id
    @Column(name = "중계사발송요청코드", length = 30)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "고객사발송요청코드", length = 100)
    private String customerCode;

    @Column(name = "발신사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "발송상태코드", length = 2)
    private String StatusCode;

    @Column(name = "발송종류", length = 1)
    private String Kind;

    @Column(name = "메시지", length = 2000)
    private String colUnnamed;

    @Column(name = "수신번호", length = 16)
    private String Number;

    @Column(name = "발신번호", length = 16)
    private String Number2;

    @Column(name = "알림톡발송결과코드", length = 4)
    private String ResultCode;

    @Column(name = "알림톡발송결과메시지", length = 250)
    private String Result;

    @Column(name = "알림톡실패시문자발송결과코드", length = 4)
    private String SmsResultCode;

    @Column(name = "알림톡실패시문자발송결과메시지", length = 250)
    private String SmsResult;

    @Column(name = "중계사발송일시", length = 14)
    private String colUnnamed2;

    @Column(name = "중계사발송결과수신일시", length = 14)
    private String Result2;

    @Column(name = "수신설계사명", length = 40)
    private String Name;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String Code;
        private String customerCode;
    }
}