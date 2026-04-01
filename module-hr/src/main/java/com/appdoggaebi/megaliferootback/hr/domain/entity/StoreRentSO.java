package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "점포_임대료_쉐어")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(StoreRentSO.Id.class)
public class StoreRentSO {

    @jakarta.persistence.Id
    @Column(name = "쉐어_일련번호")
    private Integer SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "임대료_일련번호")
    private Integer rent_SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "쉐어점포코드", length = 10)
    private String StoreCode;

    @jakarta.persistence.Id
    @Column(name = "쉐어계약시작일", length = 8)
    private String Contract;

    @jakarta.persistence.Id
    @Column(name = "쉐어계약종료일", length = 8)
    private String Contract2;

    @Column(name = "담당자명", length = 50)
    private String managerName;

    @Column(name = "쉐어_공유코드", columnDefinition = "nchar(10)")
    private String Code;

    @Column(name = "담당연락처", length = 50)
    private String colUnnamed;

    @Column(name = "종료여부", length = 1)
    private String Yn;

    @Column(name = "종료일자", length = 8)
    private String endDate;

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
        private Integer SerialNumber;
        private Integer rent_SerialNumber;
        private String StoreCode;
        private String Contract;
        private String Contract2;
    }
}