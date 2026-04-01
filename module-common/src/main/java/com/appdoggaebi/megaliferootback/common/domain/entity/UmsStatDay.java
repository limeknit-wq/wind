package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "ums_stat_day")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(UmsStatDay.Id.class)
public class UmsStatDay {

    @jakarta.persistence.Id
    @Column(name = "DEVICE", length = 10)
    private String device;

    @jakarta.persistence.Id
    @Column(name = "SUCCNT")
    private Integer succnt;

    @jakarta.persistence.Id
    @Column(name = "SUCSKT")
    private Integer sucskt;

    @jakarta.persistence.Id
    @Column(name = "SUCKTF")
    private Integer sucktf;

    @jakarta.persistence.Id
    @Column(name = "SUCLGT")
    private Integer suclgt;

    @jakarta.persistence.Id
    @Column(name = "FAILCNT")
    private Integer failcnt;

    @Column(name = "CINFO", length = 32)
    private String cinfo;

    @Column(name = "YYYYMMDD", length = 8)
    private String yyyymmdd;

    @Column(name = "HH", length = 2)
    private String hh;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String device;
        private Integer succnt;
        private Integer sucskt;
        private Integer sucktf;
        private Integer suclgt;
        private Integer failcnt;
    }
}