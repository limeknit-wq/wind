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
@Table(name = "계약_업로드옵션")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractUploadOS.Id.class)
public class ContractUploadOS {

    @jakarta.persistence.Id
    @Column(name = "업로드구분", length = 30)
    private String uploadCategory;

    @jakarta.persistence.Id
    @Column(name = "계약구분", length = 50)
    private String contractType;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @jakarta.persistence.Id
    @Column(name = "컬럼명", length = 100)
    private String Name;

    @Column(name = "문자제거사용여부1", length = 1)
    private String smsUseYn1;

    @Column(name = "문자제거1", length = 50)
    private String sms1;

    @Column(name = "문자제거사용여부2", length = 1)
    private String smsUseYn2;

    @Column(name = "문자제거2", length = 50)
    private String sms2;

    @Column(name = "문자제거사용여부3", length = 1)
    private String smsUseYn3;

    @Column(name = "문자제거3", length = 50)
    private String sms3;

    @Column(name = "수식사용여부", length = 1)
    private String UseYn;

    @Column(name = "수식연산자구분", length = 30)
    private String Category;

    @Column(name = "수식계산값")
    private Long colUnnamed;

    @Column(name = "자릿수사용여부", length = 1)
    private String UseYn2;

    @Column(name = "자릿수구분", length = 50)
    private String Category2;

    @Column(name = "자릿수앞뒤구분", length = 2)
    private String Category3;

    @Column(name = "자릿수")
    private Integer colUnnamed2;

    @Column(name = "자릿수2")
    private Integer col2;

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
        private String insuranceCompanyCode;
        private String Name;
    }
}