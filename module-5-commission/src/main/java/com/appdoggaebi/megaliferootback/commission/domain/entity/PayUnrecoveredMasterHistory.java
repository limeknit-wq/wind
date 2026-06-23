package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Entity
@Table(name = "Pay_미환수마스터_이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class PayUnrecoveredMasterHistory {

    @Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "미환수일자", length = 8)
    private String unrecoveredDate;

    @Column(name = "사원코드", length = 10)
    private String employeeCode;

    @Column(name = "전일금액")
    private Long previousDayAmount;

    @Column(name = "환수금액")
    private Long refundAmount;

    @Column(name = "당일금액")
    private Long currentDayAmount;

    @Column(name = "비고", length = 500)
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