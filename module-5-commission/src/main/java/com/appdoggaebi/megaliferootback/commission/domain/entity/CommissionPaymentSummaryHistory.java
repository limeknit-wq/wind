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
@Table(name = "수수료지급집계이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class CommissionPaymentSummaryHistory {

    @Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "업적년월", length = 8)
    private String performanceMonth;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "작업자", length = 20)
    private String worker;

    @Column(name = "종류", length = 50)
    private String kind;

    @Column(name = "내용", length = 200)
    private String content;

    @Column(name = "진행시간")
    private LocalDateTime colUnnamed;

}