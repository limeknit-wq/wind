package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "상품비교확인서_이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ProductBGHOSHistory.Id.class)
public class ProductBGHOSHistory {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "신청년월", length = 6)
    private String application;

    @jakarta.persistence.Id
    @Column(name = "신청년월일련번호")
    private Integer applicationSerialNumber;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "설계사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "증권번호", length = 50)
    private String policyNumber;

    @Column(name = "계약일자", length = 8)
    private String contractDate;

    @Column(name = "고객명", length = 80)
    private String customerName;

    @Column(name = "고객생년월일", length = 8)
    private String customerBirthDate;

    @Column(name = "사업자번호", length = 30)
    private String businessNumber;

    @Column(name = "청약보험사", length = 10)
    private String InsuranceCompany;

    @Column(name = "청약상품", length = 20)
    private String Product;

    @Column(name = "유사상품1", length = 20)
    private String Product1;

    @Column(name = "유사상품2", length = 20)
    private String Product2;

    @Column(name = "생성여부", length = 1)
    private String Yn;

    @Column(name = "법인여부", length = 1)
    private String Yn2;

    @Column(name = "비고", length = 300)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private String application;
        private Integer applicationSerialNumber;
    }
}