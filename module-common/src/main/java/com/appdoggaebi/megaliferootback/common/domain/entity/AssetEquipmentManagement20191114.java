package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "자산비품관리_20191114")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AssetEquipmentManagement20191114.Id.class)
public class AssetEquipmentManagement20191114 {

    @jakarta.persistence.Id
    @Column(name = "구분", length = 255)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "구분상세", length = 255)
    private String categoryDetail;

    @jakarta.persistence.Id
    @Column(name = "항목", length = 255)
    private String item;

    @jakarta.persistence.Id
    @Column(name = "자산번호", length = 255)
    private String assetNumber;

    @jakarta.persistence.Id
    @Column(name = "구입년월", columnDefinition = "float")
    private Double 구입년월;

    @jakarta.persistence.Id
    @Column(name = "사용부서", length = 255)
    private String 사용부서;

    @jakarta.persistence.Id
    @Column(name = "사용사원코드", length = 255)
    private String 사용EmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "상태", length = 255)
    private String status;

    @jakarta.persistence.Id
    @Column(name = "비고", length = 255)
    private String remarks;

    @jakarta.persistence.Id
    @Column(name = "담당사원코드", length = 255)
    private String 담당EmployeeCode;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String category;
        private String categoryDetail;
        private String item;
        private String assetNumber;
        private Double 구입년월;
        private String 사용부서;
        private String 사용EmployeeCode;
        private String status;
        private String remarks;
        private String 담당EmployeeCode;
    }
}