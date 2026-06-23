package com.appdoggaebi.megaliferootback.contract.domain.entity;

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
@Table(name = "계약_자동차_MEMO_PLAN2")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(ContractAutoMEMOPLAN2.Id.class)
public class ContractAutoMEMOPLAN2 {

    @jakarta.persistence.Id
    @Column(name = "IDX")
    private Long idx;

    @jakarta.persistence.Id
    @Column(name = "CUID", length = 40)
    private String cuid;

    @Column(name = "INPUT_NAME", length = 30)
    private String inputName;

    @Column(name = "INPUT_ID", length = 10)
    private String inputId;

    @Column(name = "REGIDATE")
    private LocalDateTime regidate;

    @Column(name = "GUBUN", length = 2)
    private String gubun;

    @Column(name = "MEBR_CODE", length = 30)
    private String mebrCode;

    @Column(name = "MEMO", length = 1000)
    private String memo;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long idx;
        private String cuid;
    }
}