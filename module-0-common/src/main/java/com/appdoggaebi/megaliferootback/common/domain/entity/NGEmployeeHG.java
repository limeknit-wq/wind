package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "내근사원휴가")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(NGEmployeeHG.Id.class)
public class NGEmployeeHG {

    @jakarta.persistence.Id
    @Column(name = "본부", length = 255)
    private String headquartersCode;

    @jakarta.persistence.Id
    @Column(name = "소속지점", length = 255)
    private String 소속SubBranchCode;

    @jakarta.persistence.Id
    @Column(name = "성명", length = 255)
    private String 성Name;

    @jakarta.persistence.Id
    @Column(name = "사번", length = 255)
    private String 사번;

    @jakarta.persistence.Id
    @Column(name = "총연차일수", columnDefinition = "float")
    private Double 총연차일수;

    @jakarta.persistence.Id
    @Column(name = "연차사용일수", columnDefinition = "float")
    private Double 연차사용일수;

    @jakarta.persistence.Id
    @Column(name = "연차남은일수", columnDefinition = "float")
    private Double 연차남은일수;

    @jakarta.persistence.Id
    @Column(name = "총복리일수", columnDefinition = "float")
    private Double 총복리일수;

    @jakarta.persistence.Id
    @Column(name = "복리사용일수", columnDefinition = "float")
    private Double 복리사용일수;

    @jakarta.persistence.Id
    @Column(name = "복리남은일수", columnDefinition = "float")
    private Double 복리남은일수;

    @jakarta.persistence.Id
    @Column(name = "등록기준일자", columnDefinition = "float")
    private Double registrationBaseDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String headquartersCode;
        private String 소속SubBranchCode;
        private String 성Name;
        private String 사번;
        private Double 총연차일수;
        private Double 연차사용일수;
        private Double 연차남은일수;
        private Double 총복리일수;
        private Double 복리사용일수;
        private Double 복리남은일수;
        private Double registrationBaseDate;
    }
}