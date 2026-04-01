package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "Promotion_w_신청관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PromotionWApplicationManagement {

    @Id
    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "도전부분", length = 3)
    private String colUnnamed;

    @Column(name = "도전일자", length = 8)
    private String DateValue;

    @Column(name = "신청상태", length = 3)
    private String applicationStatus;

    @Column(name = "승인사원코드", length = 10)
    private String approvalEmployeeCode;

    @Column(name = "승인일자", length = 8)
    private String approvalDate;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}