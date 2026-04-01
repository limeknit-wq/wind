package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "sy_테이블스펙")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SyTOBSP.Id.class)
public class SyTOBSP {

    @jakarta.persistence.Id
    @Column(name = "업무구분", length = 500)
    private String categoryAlt;

    @jakarta.persistence.Id
    @Column(name = "아이디")
    private Integer colUnnamed;

    @jakarta.persistence.Id
    @Column(name = "테이블명", length = 255)
    private String tableName;

    @jakarta.persistence.Id
    @Column(name = "구분", length = 255)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "비고", length = 4000)
    private String remarks;

    @jakarta.persistence.Id
    @Column(name = "순서")
    private Integer sortOrder;

    @jakarta.persistence.Id
    @Column(name = "사용여부", length = 1)
    private String useYn;

    @jakarta.persistence.Id
    @Column(name = "생성쿼리", columnDefinition = "nvarchar(max)")
    private String colUnnamed2;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String categoryAlt;
        private Integer colUnnamed;
        private String tableName;
        private String category;
        private String remarks;
        private Integer sortOrder;
        private String useYn;
        private String colUnnamed2;
    }
}