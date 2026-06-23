package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.IdClass;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "마감마스터_메트")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ClosingMasterMT.Id.class)
public class ClosingMasterMT {

    @jakarta.persistence.Id
    @Column(name = "마감아이디")
    private Integer closingId;

    @jakarta.persistence.Id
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

    @Column(name = "수정사원코드", length = 20)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer closingId;
        private String performanceMonth;
    }
}