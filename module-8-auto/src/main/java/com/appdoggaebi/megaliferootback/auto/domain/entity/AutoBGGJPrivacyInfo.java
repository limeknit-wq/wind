package com.appdoggaebi.megaliferootback.auto.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "자동차비교견적_개인정보")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(AutoBGGJPrivacyInfo.Id.class)
public class AutoBGGJPrivacyInfo {

    @jakarta.persistence.Id
    @Column(name = "차량번호", length = 20)
    private String vehicleNumber;

    @jakarta.persistence.Id
    @Column(name = "비교견적일자", length = 10)
    private String DateValue;

    @jakarta.persistence.Id
    @Column(name = "비교견적번호", length = 5)
    private String Number;

    @Column(name = "주민번호$$", columnDefinition = "varbinary(130)")
    private byte[] residentNumberEncrypted;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String vehicleNumber;
        private String DateValue;
        private String Number;
    }
}