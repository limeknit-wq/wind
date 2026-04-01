package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_상벌사항")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeRewardPenaltyMatter.Id.class)
public class EmployeeRewardPenaltyMatter {

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "상벌일자", length = 10)
    private String rewardPenaltyDateValue;

    @Column(name = "상벌항목", length = 10)
    private String rewardPenaltyItem;

    @Column(name = "상벌상세", length = 10)
    private String rewardPenaltyDetail;

    @Column(name = "비고", length = 2000)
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
        private String employeeCode;
        private Long serialNumber;
    }
}