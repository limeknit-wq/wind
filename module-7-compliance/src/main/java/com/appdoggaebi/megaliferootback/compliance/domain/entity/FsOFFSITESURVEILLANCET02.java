package com.appdoggaebi.megaliferootback.compliance.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "FS_OFFSITE_SURVEILLANCE_T02")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(FsOFFSITESURVEILLANCET02.Id.class)
public class FsOFFSITESURVEILLANCET02 {

    @jakarta.persistence.Id
    @Column(name = "년도", length = 4)
    private String year;

    @jakarta.persistence.Id
    @Column(name = "분기", length = 1)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "점포코드", length = 10)
    private String storeCode;

    @Column(name = "개설월", length = 6)
    private String colUnnamed2;

    @Column(name = "점포구분", length = 10)
    private String storeType;

    @Column(name = "개설차월")
    private Integer colUnnamed3;

    @Column(name = "등록설계사수1")
    private Long registration1;

    @Column(name = "등록설계사수2")
    private Long registration2;

    @Column(name = "등록설계사수3")
    private Long registration3;

    @Column(name = "등록설계사수계")
    private Long registration;

    @Column(name = "직전3개월비가동설계사수1")
    private Long col31;

    @Column(name = "직전3개월비가동설계사수2")
    private Long col32;

    @Column(name = "직전3개월비가동설계사수3")
    private Long col33;

    @Column(name = "직전3개월비가동설계사수계")
    private Long col3;

    @Column(name = "설계사비가동율", precision = 10, scale = 4)
    private BigDecimal Rate;

    @Column(name = "전월말기준비가동설계사수1")
    private Long previousMonthStandard1;

    @Column(name = "전월말기준비가동설계사수2")
    private Long previousMonthStandard2;

    @Column(name = "전월말기준비가동설계사수3")
    private Long previousMonthStandard3;

    @Column(name = "전월말기준비가동설계사수계")
    private Long previousMonthStandard;

    @Column(name = "가동전환설계사수1")
    private Long col1;

    @Column(name = "가동전환설계사수2")
    private Long col2;

    @Column(name = "가동전환설계사수3")
    private Long col34;

    @Column(name = "가동전환설계사수계")
    private Long colUnnamed4;

    @Column(name = "비가동설계사전환율", precision = 10, scale = 4)
    private BigDecimal Rate2;

    @Column(name = "전년동월등록설계사수1")
    private Long registration1Alt;

    @Column(name = "전년동월등록설계사수2")
    private Long registration2Alt;

    @Column(name = "전년동월등록설계사수3")
    private Long registration3Alt;

    @Column(name = "전년동월등록설계사수계")
    private Long registrationAlt;

    @Column(name = "등록유지설계사수1")
    private Long registrationMaintenance1;

    @Column(name = "등록유지설계사수2")
    private Long registrationMaintenance2;

    @Column(name = "등록유지설계사수3")
    private Long registrationMaintenance3;

    @Column(name = "등록유지설계사수계")
    private Long registrationMaintenance;

    @Column(name = "13회차설계사등록유지율", precision = 10, scale = 4)
    private BigDecimal col13InstallmentRegistrationMaintenanceRate;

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
        private String storeCode;
    }
}