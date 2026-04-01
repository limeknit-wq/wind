package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "SY_스템정보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SySTInfo.Id.class)
public class SySTInfo {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @jakarta.persistence.Id
    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "본부", length = 10)
    private String headquartersCode;

    @Column(name = "소속", length = 50)
    private String colUnnamed;

    @Column(name = "성명", length = 50)
    private String Name;

    @Column(name = "직책", length = 50)
    private String colUnnamed2;

    @Column(name = "내선", length = 50)
    private String colUnnamed3;

    @Column(name = "직통번호", length = 50)
    private String Number;

    @Column(name = "팩스번호", length = 50)
    private String faxNumber;

    @Column(name = "주업무", length = 100)
    private String colUnnamed4;

    @Column(name = "비고", length = 300)
    private String remarks;

    @Column(name = "순서")
    private Integer sortOrder;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer serialNumber;
        private String registerEmployeeCode;
        private LocalDateTime registerDate;
        private String modifyEmployeeCode;
        private LocalDateTime modifyDate;
    }
}