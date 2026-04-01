package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_정보보호체크결과")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskInfoBHChKResult.Id.class)
public class RiskInfoBHChKResult {

    @jakarta.persistence.Id
    @Column(name = "년도", length = 4)
    private String year;

    @jakarta.persistence.Id
    @Column(name = "분기", length = 1)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "소속지점코드", length = 10)
    private String SubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "문항번호")
    private Long Number;

    @Column(name = "문항구분1", length = 50)
    private String Category1;

    @Column(name = "문항구분2", length = 100)
    private String Category2;

    @Column(name = "점검사항문장", length = 200)
    private String Matter;

    @Column(name = "점검결과", length = 10)
    private String Result;

    @Column(name = "비고", length = 50)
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
        private String year;
        private String colUnnamed;
        private String SubBranchCode;
        private Long Number;
    }
}