package com.appdoggaebi.megaliferootback.auto.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "자동차_비교견적_신청")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class AutoBGGJApplication {

    @Id
    @Column(name = "신청번호")
    private Long applicationNumber;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "신청사원코드", length = 10)
    private String applicationEmployeeCode;

    @Column(name = "상태", length = 20)
    private String status;

    @Column(name = "처리사원코드", length = 10)
    private String processingEmployeeCode;

    @Column(name = "처리일자", length = 8)
    private String processDate;

    @Column(name = "보험종목", length = 20)
    private String insurance;

    @Column(name = "피보험자명", length = 80)
    private String insuredName;

    @Column(name = "피보험자번호", length = 30)
    private String insuredNumber;

    @Column(name = "보험시작일자", length = 8)
    private String insuranceStartDate;

    @Column(name = "보험종료일자", length = 8)
    private String insuranceEndDate;

    @Column(name = "차량번호", length = 30)
    private String vehicleNumber;

    @Column(name = "비교견적일자", length = 10)
    private String DateValue;

    @Column(name = "비교견적번호", length = 5)
    private String Number;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}