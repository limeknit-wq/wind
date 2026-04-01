package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "리스크_비가동")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RiskBGD.Id.class)
public class RiskBGD {

    @jakarta.persistence.Id
    @Column(name = "기준년월", length = 6)
    private String baseMonth;

    @jakarta.persistence.Id
    @Column(name = "관련사원코드", length = 10)
    private String relatedEmployeeCode;

    @Column(name = "비가동_3개월", length = 1)
    private String col3;

    @Column(name = "비가동_3개월결정", length = 2)
    private String col32;

    @Column(name = "비가동_3개월사유", length = 400)
    private String col33;

    @Column(name = "비가동_6개월", length = 1)
    private String col6;

    @Column(name = "비가동_6개월결정", length = 2)
    private String col62;

    @Column(name = "비가동_6개월의견", length = 400)
    private String col63;

    @Column(name = "진행상태", length = 10)
    private String progressStatus;

    @Column(name = "인사유의자여부", length = 10)
    private String Yn;

    @Column(name = "사유등록", length = 400)
    private String Registration;

    @Column(name = "가동건수_당월")
    private Integer Count_CurrentMonth;

    @Column(name = "가동건수_M1")
    private Integer Count_M1;

    @Column(name = "가동건수_M2")
    private Integer Count_M2;

    @Column(name = "가동건수_M3")
    private Integer Count_M3;

    @Column(name = "가동건수_M4")
    private Integer Count_M4;

    @Column(name = "가동건수_M5")
    private Integer Count_M5;

    @Column(name = "가동건수_M6")
    private Integer Count_M6;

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
        private String baseMonth;
        private String relatedEmployeeCode;
    }
}