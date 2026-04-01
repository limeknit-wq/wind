package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "리치사원매칭_이관")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(RichEmployeeMChOG.Id.class)
public class RichEmployeeMChOG {

    @jakarta.persistence.Id
    @Column(name = "사번", length = 20)
    private String colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "메가사번", length = 20)
    private String mega;

    @Column(name = "사원이름", length = 255)
    private String employee;

    @Column(name = "삭제여부", length = 20)
    private String deletedYn;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String colUnnamed;
        private String mega;
    }
}