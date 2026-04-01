package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "TBL_사용인코드_업로드")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(TBLAgentCodeUpload.Id.class)
public class TBLAgentCodeUpload {

    @jakarta.persistence.Id
    @Column(name = "작업일자", length = 10)
    private String workDate;

    @jakarta.persistence.Id
    @Column(name = "작업구분")
    private Integer workType;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 20)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "SNO")
    private Long sno;

    @Column(name = "사용인코드", length = 50)
    private String agentCode;

    @Column(name = "이름", length = 50)
    private String colUnnamed;

    @Column(name = "생년월일", length = 20)
    private String birthDate;

    @Column(name = "주민번호", length = 20)
    private String residentNumber;

    @Column(name = "위촉일자", length = 8)
    private String commissionDate;

    @Column(name = "해촉일자", length = 8)
    private String dismissalDate;

    @Column(name = "위해촉상태", length = 50)
    private String Status;

    @Column(name = "소속명", length = 100)
    private String Name;

    @Column(name = "소속코드", length = 30)
    private String Code;

    @Column(name = "사원코드", length = 50)
    private String employeeCode;

    @Column(name = "작업처리상태", length = 50)
    private String ProcessingStatus;

    @Column(name = "작업로그", length = 100)
    private String colUnnamed2;

    @Column(name = "오류코드", length = 10)
    private String Code2;

    @Column(name = "매칭코드1", length = 50)
    private String Code1;

    @Column(name = "매칭코드2", length = 50)
    private String Code22;

    @Column(name = "인사사용인매칭사번", length = 50)
    private String Agent;

    @Column(name = "인사등록여부", length = 1)
    private String RegistrationYn;

    @Column(name = "작업자", length = 50)
    private String worker;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String workDate;
        private Integer workType;
        private String insuranceCompanyCode;
        private Long sno;
    }
}