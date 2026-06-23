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
import java.time.LocalDateTime;

@Entity
@Table(name = "계약_업로드처리옵션")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractUploadProcessingOS.Id.class)
public class ContractUploadProcessingOS {

    @jakarta.persistence.Id
    @Column(name = "업로드구분", length = 30)
    private String uploadCategory;

    @jakarta.persistence.Id
    @Column(name = "계약구분", length = 10)
    private String contractType;

    @jakarta.persistence.Id
    @Column(name = "처리구분", length = 5)
    private String processingCategory;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "컬럼명", length = 100)
    private String Name;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "사용여부", length = 2)
    private String useYn;

    @Column(name = "제거유형", length = 10)
    private String Type;

    @Column(name = "제거공식", length = 10)
    private String colUnnamed;

    @Column(name = "제거값", length = 200)
    private String colUnnamed2;

    @Column(name = "자릿수구분", length = 10)
    private String Category;

    @Column(name = "자릿수앞뒤구분", length = 2)
    private String Category2;

    @Column(name = "자릿수")
    private Integer colUnnamed3;

    @Column(name = "자릿수문자", length = 50)
    private String Sms;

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
        private String uploadCategory;
        private String contractType;
        private String processingCategory;
        private String insuranceCompanyCode;
        private String Name;
        private Long serialNumber;
    }
}