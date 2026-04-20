package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_임대료_마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreRentMaster.Id.class)
public class StoreRentMaster {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "건물명", length = 80)
    private String buildingName;

    @Column(name = "계약시작일", length = 8)
    private String contractStartDate;

    @Column(name = "계약종료일", length = 8)
    private String contractEndDate;

    @Column(name = "보증금")
    private Long deposit;

    @Column(name = "임차료")
    private Long leaseFee;

    @Column(name = "정액관리비")
    private Long maintenanceFee;

    @Column(name = "채권보전", length = 30)
    private String bondConservation;

    @Column(name = "계약면적", precision = 13, scale = 2)
    private BigDecimal contractArea;

    @Column(name = "전용면적", precision = 13, scale = 2)
    private BigDecimal exclusiveArea;

    @Column(name = "임대인", length = 80)
    private String landlord;

    @Column(name = "첨부파일명", length = 150)
    private String attachmentFileName;

    @Column(name = "첨부파일경로", length = 150)
    private String attachmentFilePath;

    @Column(name = "주소", length = 150)
    private String address;

    @Column(name = "세부주소", length = 100)
    private String detailAddress;

    @Column(name = "우편번호", length = 5)
    private String zipCode;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "대출유무", length = 1)
    private String loanYn;

    @Column(name = "대출일", length = 8)
    private String loanDate;

    @Column(name = "대출금")
    private Long loanAmount;

    @Column(name = "대출갱신일", length = 8)
    private String loanRenewalDate;

    @Column(name = "대출상환일", length = 8)
    private String loanRepaymentDate;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "인테리어업체명", length = 80)
    private String interiorCompanyName;

    @Column(name = "인테리어비용")
    private Long interiorExpense;

    @Column(name = "집기비품비용")
    private Long equipmentExpense;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer serialNumber;
        private String storeCode;
    }
}
