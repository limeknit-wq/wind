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
@Table(name = "마감마스터_변경이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class ClosingMasterChangeHistory {

    @Id
    @Column(name = "이력아이디")
    private Long history;

    @Column(name = "마감아이디")
    private Integer closingId;

    @Column(name = "업적년월", length = 6)
    private String performanceMonth;

    @Column(name = "인사마감", length = 1)
    private String Closing;

    @Column(name = "계약마감", length = 1)
    private String contractClosing;

    @Column(name = "수수료마감", length = 1)
    private String commissionClosing;

    @Column(name = "경리마감", length = 1)
    private String accountingClosing;

    @Column(name = "급여오픈일", length = 8)
    private String salary;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록사원코드", length = 20)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

}