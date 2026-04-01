package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "OG_사원_직급변경이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(OgEmployeePositionChangeHistory.Id.class)
public class OgEmployeePositionChangeHistory {

    @jakarta.persistence.Id
    @Column(name = "일련번호")
    private Long serialNumber;

    @jakarta.persistence.Id
    @Column(name = "사원코드", length = 9)
    private String employeeCode;

    @jakarta.persistence.Id
    @Column(name = "시작일자", length = 10)
    private String startDate;

    @jakarta.persistence.Id
    @Column(name = "종료일자", length = 10)
    private String endDate;

    @jakarta.persistence.Id
    @Column(name = "등록사원코드", length = 10)
    private String registerEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @jakarta.persistence.Id
    @Column(name = "수정사원코드", length = 10)
    private String modifyEmployeeCode;

    @jakarta.persistence.Id
    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

    @Column(name = "재직구분", length = 10)
    private String employmentType;

    @Column(name = "변경구분", length = 50)
    private String changeType;

    @Column(name = "직급코드", length = 5)
    private String positionGradeCode;

    @Column(name = "비고", length = 100)
    private String remarks;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long serialNumber;
        private String employeeCode;
        private String startDate;
        private String endDate;
        private String registerEmployeeCode;
        private LocalDateTime registerDate;
        private String modifyEmployeeCode;
        private LocalDateTime modifyDate;
    }
}