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
@Table(name = "RAW2_현대해상_일반비례")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Raw2HyundaiMarineOBBR.Id.class)
public class Raw2HyundaiMarineOBBR {

    @jakarta.persistence.Id
    @Column(name = "업적년월", length = 10)
    private String performanceMonth;

    @jakarta.persistence.Id
    @Column(name = "계약번호", length = 50)
    private String contractNumber;

    @jakarta.persistence.Id
    @Column(name = "취급자", length = 50)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "수당")
    private Long colUnnamed2;

    @jakarta.persistence.Id
    @Column(name = "개시일", length = 10)
    private String colUnnamed3;

    @jakarta.persistence.Id
    @Column(name = "계약자", length = 50)
    private String contractor;

    @jakarta.persistence.Id
    @Column(name = "차량번호", length = 50)
    private String vehicleNumber;

    @jakarta.persistence.Id
    @Column(name = "영수보험료")
    private Long Premium;

    @jakarta.persistence.Id
    @Column(name = "영수일", length = 10)
    private String colUnnamed4;

    @jakarta.persistence.Id
    @Column(name = "상품명", length = 100)
    private String productName;

    @jakarta.persistence.Id
    @Column(name = "수당적용보험료")
    private Long Premium2;

    @jakarta.persistence.Id
    @Column(name = "일반성과")
    private Long Performance;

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

    @jakarta.persistence.Id
    @Column(name = "회차")
    private Integer installment;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String performanceMonth;
        private String contractNumber;
        private String colUnnamed;
        private Long colUnnamed2;
        private String colUnnamed3;
        private String contractor;
        private String vehicleNumber;
        private Long Premium;
        private String colUnnamed4;
        private String productName;
        private Long Premium2;
        private Long Performance;
        private String temp1;
        private String temp2;
        private String temp3;
        private String temp4;
        private String temp5;
        private Integer installment;
    }
}