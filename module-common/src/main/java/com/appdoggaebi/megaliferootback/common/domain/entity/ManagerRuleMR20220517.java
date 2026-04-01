package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "관리자규정_미래_20220517")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ManagerRuleMR20220517.Id.class)
public class ManagerRuleMR20220517 {

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 255)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 255)
    private String endDate;

    @jakarta.persistence.Id
    @Column(name = "사업단명", length = 255)
    private String businessUnitName;

    @jakarta.persistence.Id
    @Column(name = "사업단코드", length = 255)
    private String businessUnitCode2;

    @jakarta.persistence.Id
    @Column(name = "본부명", length = 255)
    private String headquartersName;

    @jakarta.persistence.Id
    @Column(name = "본부코드", length = 255)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "지사명", length = 255)
    private String branchName;

    @jakarta.persistence.Id
    @Column(name = "지사코드", length = 255)
    private String branchCode;

    @jakarta.persistence.Id
    @Column(name = "수수료명", length = 255)
    private String commissionName;

    @jakarta.persistence.Id
    @Column(name = "생손보_구분", length = 255)
    private String 생손보_Category;

    @jakarta.persistence.Id
    @Column(name = "수수료_율", columnDefinition = "float")
    private Double commission_Rate;

    @jakarta.persistence.Id
    @Column(name = "직급", length = 255)
    private String positionGrade;

    @jakarta.persistence.Id
    @Column(name = "시작구간", columnDefinition = "float")
    private Double startRange;

    @jakarta.persistence.Id
    @Column(name = "종료구간", columnDefinition = "float")
    private Double endRange;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 255)
    private String status;

    @jakarta.persistence.Id
    @Column(name = "지급구분", length = 255)
    private String paymentType;

    @jakarta.persistence.Id
    @Column(name = "비고", length = 255)
    private String remarks;

    @jakarta.persistence.Id
    @Column(name = "등록자", length = 255)
    private String registrar;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String startDate;
        private String endDate;
        private String businessUnitName;
        private String businessUnitCode2;
        private String headquartersName;
        private String headquartersCode;
        private String branchName;
        private String branchCode;
        private String commissionName;
        private String 생손보_Category;
        private Double commission_Rate;
        private String positionGrade;
        private Double startRange;
        private Double endRange;
        private String status;
        private String paymentType;
        private String remarks;
        private String registrar;
    }
}