package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "직무담당자연락처")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(JMDDJORCh.Id.class)
public class JMDDJORCh {

    @jakarta.persistence.Id
    @Column(name = "일련번호", columnDefinition = "float")
    private Double serialNumber;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 255)
    private String storeCode;

    @jakarta.persistence.Id
    @Column(name = "사업단명", length = 255)
    private String businessUnitName;

    @jakarta.persistence.Id
    @Column(name = "본부명", length = 255)
    private String headquartersName;

    @jakarta.persistence.Id
    @Column(name = "지점명", length = 255)
    private String subBranchName;

    @jakarta.persistence.Id
    @Column(name = "직책담당업무", length = 255)
    private String 직책담당업무;

    @jakarta.persistence.Id
    @Column(name = "성명", length = 255)
    private String 성Name;

    @jakarta.persistence.Id
    @Column(name = "휴대폰", length = 255)
    private String mobile;

    @jakarta.persistence.Id
    @Column(name = "전화번호", length = 255)
    private String phoneNumber;

    @jakarta.persistence.Id
    @Column(name = "팩스", length = 255)
    private String 팩스;

    @jakarta.persistence.Id
    @Column(name = "이메일", length = 255)
    private String email;

    @jakarta.persistence.Id
    @Column(name = "비고", length = 255)
    private String remarks;

    @jakarta.persistence.Id
    @Column(name = "우편번호", length = 255)
    private String zipCode;

    @jakarta.persistence.Id
    @Column(name = "주소", length = 255)
    private String 주소;

    @jakarta.persistence.Id
    @Column(name = "상세주소", length = 255)
    private String detail주소;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 255)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자", length = 255)
    private String registerDate;

    @jakarta.persistence.Id
    @Column(name = "수정사원코드", length = 255)
    private String modifyEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수정일자", length = 255)
    private String modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Double serialNumber;
        private String storeCode;
        private String businessUnitName;
        private String headquartersName;
        private String subBranchName;
        private String 직책담당업무;
        private String 성Name;
        private String mobile;
        private String phoneNumber;
        private String 팩스;
        private String email;
        private String remarks;
        private String zipCode;
        private String 주소;
        private String detail주소;
        private String registerEmployeeCode;
        private String registerDate;
        private String modifyEmployeeCode;
        private String modifyDate;
    }
}