package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "DB계약_접수상세")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(DBContractJSDetail.Id.class)
public class DBContractJSDetail {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Integer serialNumber;

    @jakarta.persistence.Id
    @Column(name = "DB접수일련번호")
    private Integer dBSerialNumber;

    @Column(name = "신청일자", length = 8)
    private String requestDate;

    @Column(name = "신청사원코드", length = 10)
    private String applicationEmployeeCode;

    @Column(name = "신청자명", length = 50)
    private String applicationName;

    @Column(name = "신청희망지역1", length = 100)
    private String application1;

    @Column(name = "신청희망지역2", length = 100)
    private String application2;

    @Column(name = "신청갯수")
    private Integer application;

    @Column(name = "배분상태", length = 2)
    private String Status;

    @Column(name = "분배갯수")
    private Integer colUnnamed;

    @Column(name = "단가")
    private Long colUnnamed2;

    @Column(name = "DB금액")
    private Long dBAmount;

    @Column(name = "선입금여부", length = 1)
    private String Yn;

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
        private Integer serialNumber;
        private Integer dBSerialNumber;
    }
}