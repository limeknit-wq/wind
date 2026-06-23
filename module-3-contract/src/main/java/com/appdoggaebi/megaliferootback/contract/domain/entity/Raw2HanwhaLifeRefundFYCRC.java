package com.appdoggaebi.megaliferootback.contract.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;

@Entity
@Table(name = "RAW2_한화생명_환수FYCRC")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HanwhaLifeRefundFYCRC.Id.class)
public class Raw2HanwhaLifeRefundFYCRC {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @jakarta.persistence.Id
    @Column(name = "모집인코드", length = 50)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Long installment;

    @jakarta.persistence.Id
    @Column(name = "계약일자", length = 10)
    private String contractDate;

    @jakarta.persistence.Id
    @Column(name = "수당금액")
    private Long allowanceAmount;

    @jakarta.persistence.Id
    @Column(name = "수당코드명", length = 50)
    private String CodeName;

    @jakarta.persistence.Id
    @Column(name = "임시1", length = 50)
    private String temp1;

    @jakarta.persistence.Id
    @Column(name = "임시2", length = 50)
    private String temp2;

    @jakarta.persistence.Id
    @Column(name = "임시3", length = 50)
    private String temp3;

    @jakarta.persistence.Id
    @Column(name = "임시4", length = 50)
    private String temp4;

    @jakarta.persistence.Id
    @Column(name = "임시5", length = 50)
    private String temp5;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String policyNumber;
        private String Code;
        private Long installment;
        private String contractDate;
        private Long allowanceAmount;
        private String CodeName;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}