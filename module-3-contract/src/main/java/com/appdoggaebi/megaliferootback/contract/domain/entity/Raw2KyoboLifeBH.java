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
@Table(name = "RAW2_교보생명_부활")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2KyoboLifeBH.Id.class)
public class Raw2KyoboLifeBH {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "가입증서번호", length = 50)
    private String Number;

    @jakarta.persistence.Id
    @Column(name = "사원번호", length = 50)
    private String employeeNumber;

    @jakarta.persistence.Id
    @Column(name = "부활CGAP")
    private Long CGAP;

    @jakarta.persistence.Id
    @Column(name = "최종입금회차")
    private Long Installment;

    @jakarta.persistence.Id
    @Column(name = "CGAP")
    private Long cgap;

    @jakarta.persistence.Id
    @Column(name = "작업월", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "대리점명", length = 50)
    private String Name;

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
        private String Number;
        private String employeeNumber;
        private Long CGAP;
        private Long Installment;
        private Long cgap;
        private String colUnnamed;
        private String Name;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
    }
}