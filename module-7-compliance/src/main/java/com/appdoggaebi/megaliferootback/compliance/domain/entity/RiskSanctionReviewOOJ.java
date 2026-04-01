package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "RISK_제재심의위일정")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class RiskSanctionReviewOOJ {

    @Id
    @Column(name = "심의위일련번호")
    private Integer reviewSerialNumber;

    @Column(name = "기준년도", length = 4)
    private String standardYear;

    @Column(name = "심의회차", length = 2)
    private String reviewInstallment;

    @Column(name = "심위개최일", length = 8)
    private String colUnnamed;

    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @Column(name = "소명시작일", length = 8)
    private String Name;

    @Column(name = "소명종료일", length = 8)
    private String Name2;

    @Column(name = "제재통보일", length = 8)
    private String sanction;

    @Column(name = "제재시행일", length = 8)
    private String sanction2;

    @Column(name = "비고", length = 100)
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