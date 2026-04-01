package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "공용코드_임시2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(CommonCodeOS2.Id.class)
public class CommonCodeOS2 {

    @jakarta.persistence.Id
    @Column(name = "대표코드", length = 5)
    private String representativeCode;

    @jakarta.persistence.Id
    @Column(name = "상세코드", length = 5)
    private String detailCode;

    @Column(name = "대표명칭", length = 100)
    private String representativeName;

    @Column(name = "상세명칭", length = 100)
    private String detailName;

    @Column(name = "구분1", length = 50)
    private String category1;

    @Column(name = "구분2", length = 50)
    private String category2;

    @Column(name = "구분3", length = 50)
    private String category3;

    @Column(name = "구분4", length = 50)
    private String category4;

    @Column(name = "구분5", length = 50)
    private String category5;

    @Column(name = "구분6", length = 50)
    private String category6;

    @Column(name = "GA사용구분", length = 10)
    private String gaUsageType;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "수정자", length = 20)
    private String modifier;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String representativeCode;
        private String detailCode;
    }
}