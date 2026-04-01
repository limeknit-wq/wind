package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_마감_관리마스터")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyClosingManagementMaster.Id.class)
public class SyClosingManagementMaster {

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

    @Column(name = "조직마감", length = 1)
    private String organizationClosing;

    @Column(name = "비고", length = 200)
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
        private Integer closingId;
        private String performanceMonth;
    }
}