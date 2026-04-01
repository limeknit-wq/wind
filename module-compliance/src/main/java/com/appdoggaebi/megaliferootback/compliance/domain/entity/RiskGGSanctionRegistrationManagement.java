package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_기관제재등록관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class RiskGGSanctionRegistrationManagement {

    @Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @Column(name = "접수일자", length = 8)
    private String receptionDate;

    @Column(name = "접수처", length = 10)
    private String colUnnamed;

    @Column(name = "사유분류", length = 10)
    private String Classification;

    @Column(name = "사유상세", length = 100)
    private String Detail;

    @Column(name = "제재구분", length = 10)
    private String sanctionCategory;

    @Column(name = "제재상세구분", length = 100)
    private String sanctionDetailType;

    @Column(name = "관련사원코드", length = 10)
    private String relatedEmployeeCode;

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

}