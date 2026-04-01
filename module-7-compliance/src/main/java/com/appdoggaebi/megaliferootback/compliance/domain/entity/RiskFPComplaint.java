package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_FP민원")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskFPComplaint.Id.class)
public class RiskFPComplaint {

    @jakarta.persistence.Id
    @Column(name = "대분류", length = 10)
    private String Classification;

    @jakarta.persistence.Id
    @Column(name = "소분류", length = 10)
    private String Classification2;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "점포장소속", length = 10)
    private String store;

    @Column(name = "점포장사원번호", length = 10)
    private String storeEmployeeNumber;

    @Column(name = "점포장사원명", length = 30)
    private String storeEmployeeName;

    @Column(name = "점포장직책", length = 10)
    private String store2;

    @Column(name = "민원대상자지점", length = 10)
    private String complaintSubBranchCode;

    @Column(name = "민원대상자사번", length = 10)
    private String complaint;

    @Column(name = "민원대상자성명", length = 30)
    private String complaintName;

    @Column(name = "민원대상자직책", length = 10)
    private String complaint2;

    @Column(name = "민원대상자재직여부", length = 1)
    private String complaintYn;

    @Column(name = "대내외구분", length = 10)
    private String Category;

    @Column(name = "접수일", length = 8)
    private String colUnnamed;

    @Column(name = "종결여부", length = 10)
    private String Yn;

    @Column(name = "종결예정일", length = 8)
    private String colUnnamed2;

    @Column(name = "종결일", length = 8)
    private String colUnnamed3;

    @Column(name = "민원인성명", length = 50)
    private String complaintName2;

    @Column(name = "민원인구분", length = 10)
    private String complaintCategory;

    @Column(name = "민원인사원여부", length = 1)
    private String complaintEmployeeYn;

    @Column(name = "민원인재직여부", length = 1)
    private String complaintYn2;

    @Column(name = "주요내용", length = 100)
    private String Content;

    @Column(name = "대외접수접수처", length = 30)
    private String colUnnamed4;

    @Column(name = "대외접수담당자", length = 30)
    private String Manager;

    @Column(name = "대외접수담당연락처", length = 30)
    private String colUnnamed5;

    @Column(name = "민원결과", length = 1)
    private String complaintResult;

    @Column(name = "취하", length = 1)
    private String colUnnamed6;

    @Column(name = "수용", length = 1)
    private String colUnnamed7;

    @Column(name = "불가", length = 1)
    private String colUnnamed8;

    @Column(name = "세부내용", length = 50)
    private String Content2;

    @Column(name = "수수료환수여부", length = 1)
    private String commissionRefundYn;

    @Column(name = "비고", length = 50)
    private String remarks;

    @Column(name = "등록자지점", length = 10)
    private String registrarSubBranchCode;

    @Column(name = "등록자사번", length = 10)
    private String registrar;

    @Column(name = "등록자성명", length = 30)
    private String registrarName;

    @Column(name = "등록자직책", length = 10)
    private String registrar2;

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
        private String Classification;
        private String Classification2;
        private Long serialNumber;
    }
}