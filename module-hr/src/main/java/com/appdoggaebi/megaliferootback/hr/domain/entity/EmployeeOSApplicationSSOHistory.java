package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "사원_입사신청서_승인이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(EmployeeOSApplicationSSOHistory.Id.class)
public class EmployeeOSApplicationSSOHistory {

    @jakarta.persistence.Id
    @Column(name = "입사신청서_일련번호")
    private Long Application_SerialNumber;

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @Column(name = "승인상태", length = 3)
    private String Status;

    @Column(name = "미결사유", length = 200)
    private String colUnnamed;

    @Column(name = "처리사원코드", length = 10)
    private String processingEmployeeCode;

    @Column(name = "처리일자", length = 8)
    private String processDate;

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
        private Long Application_SerialNumber;
        private Long serialNumber;
    }
}