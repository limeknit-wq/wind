package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "원수사별레포트구분")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OSSByRPTType.Id.class)
public class OSSByRPTType {

    @jakarta.persistence.Id
    @Column(name = "원수사코드", length = 10)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "항목구분코드", length = 10)
    private String itemCategoryCode;

    @Column(name = "항목구분명", length = 50)
    private String itemCategoryName;

    @Column(name = "정렬순서")
    private Integer SortOrder;

    @Column(name = "사용여부", length = 1)
    private String useYn;

    @Column(name = "등록자", length = 10)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 10)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String Code;
        private String itemCategoryCode;
    }
}