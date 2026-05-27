package com.appdoggaebi.megaliferootback.common.testEntity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 테스트용 미환수마스터 엔티티.
 * 원본: commission.domain.entity.UnrecoveredMaster
 * SP: P_수수료집계_사원_백분율방식 (DELETE+INSERT L304,L317)
 */
@Entity
@Table(name = "미환수마스터_TEST")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@IdClass(TestUnrecoveredMaster.PK.class)
public class TestUnrecoveredMaster {

    @Id
    @Column(name = "미환수일자", length = 10)
    private String unrecoveredDate;

    @Id
    @Column(name = "사원코드", length = 15)
    private String employeeCode;

    @Column(name = "본부코드", length = 10)
    private String headquartersCode;

    @Column(name = "전일금액")
    private Long previousDayAmount;

    @Column(name = "환수금액")
    private Long refundAmount;

    @Column(name = "당일금액")
    private Long currentDayAmount;

    @Column(name = "비고", length = 255)
    private String remarks;

    @Column(name = "등록자", length = 15)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class PK implements Serializable {
        private String unrecoveredDate;
        private String employeeCode;
    }
}
