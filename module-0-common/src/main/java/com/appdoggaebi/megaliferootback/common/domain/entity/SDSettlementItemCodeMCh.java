package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "소득정산항목코드매칭")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(SDSettlementItemCodeMCh.Id.class)
public class SDSettlementItemCodeMCh {

    @jakarta.persistence.Id
    @Column(name = "원수사코드", length = 10)
    private String Code;

    @jakarta.persistence.Id
    @Column(name = "항목구분코드", length = 10)
    private String itemCategoryCode;

    @jakarta.persistence.Id
    @Column(name = "항목코드", length = 10)
    private String itemCode;

    @Column(name = "항목명", length = 50)
    private String itemName;

    @Column(name = "과거항목구분코드", length = 10)
    private String previousItemCategoryCode;

    @Column(name = "과거항목코드", length = 10)
    private String previousItemCode;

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
        private String itemCode;
    }
}