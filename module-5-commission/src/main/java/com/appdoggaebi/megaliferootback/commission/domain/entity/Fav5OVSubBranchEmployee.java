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
@Table(name = "FAV5_OV_지점사원")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(Fav5OVSubBranchEmployee.Id.class)
public class Fav5OVSubBranchEmployee {

    @jakarta.persistence.Id
    @Column(name = "지점", length = 10)
    private String subBranchCode;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 20)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "시작년월", length = 10)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "종료년월", length = 10)
    private String colUnnamed2;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 20)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String subBranchCode;
        private String employeeCode;
        private String colUnnamed;
        private String colUnnamed2;
    }
}