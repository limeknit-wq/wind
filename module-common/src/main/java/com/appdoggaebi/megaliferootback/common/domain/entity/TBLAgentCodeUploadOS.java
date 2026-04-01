package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "TBL_사용인코드업로드_옵션")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(TBLAgentCodeUploadOS.Id.class)
public class TBLAgentCodeUploadOS {

    @jakarta.persistence.Id
    @Column(name = "구분", length = 10)
    private String category;

    @jakarta.persistence.Id
    @Column(name = "보험사코드", length = 10)
    private String insuranceCompanyCode;

    @Column(name = "주민번호_13자리", length = 1)
    private String residentNumber_13;

    @Column(name = "주민번호_6자리", length = 1)
    private String residentNumber_6;

    @Column(name = "주민번호_7자리", length = 1)
    private String residentNumber_7;

    @Column(name = "이름정상여부", length = 1)
    private String Yn;

    @Column(name = "이름_기호옵션", length = 1)
    private String colUnnamed;

    @Column(name = "생년월일_6자리", length = 1)
    private String birthDate_6;

    @Column(name = "생년월일_7자리", length = 1)
    private String birthDate_7;

    @Column(name = "생년월일_8자리", length = 1)
    private String birthDate_8;

    @Column(name = "주민_앞두자리제외", length = 1)
    private String colUnnamed2;

    @Column(name = "등록자", length = 20)
    private String registrar;

    @Column(name = "시스템일자")
    private LocalDateTime systemDate;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String category;
        private String insuranceCompanyCode;
    }
}