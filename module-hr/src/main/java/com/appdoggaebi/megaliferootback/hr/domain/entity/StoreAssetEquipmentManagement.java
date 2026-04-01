package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "점포_자산비품관리")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class StoreAssetEquipmentManagement {

    @Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "구분", length = 10)
    private String category;

    @Column(name = "구분상세", length = 10)
    private String categoryDetail;

    @Column(name = "구분상세2", length = 10)
    private String categoryDetail2;

    @Column(name = "항목", length = 10)
    private String item;

    @Column(name = "자산번호", length = 20)
    private String assetNumber;

    @Column(name = "구입년월", length = 10)
    private String colUnnamed;

    @Column(name = "사용부서", length = 20)
    private String colUnnamed2;

    @Column(name = "사용사원코드", length = 10)
    private String EmployeeCode;

    @Column(name = "상태", length = 10)
    private String status;

    @Column(name = "담당사원코드", length = 10)
    private String EmployeeCode2;

    @Column(name = "비고", length = 200)
    private String remarks;

    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}