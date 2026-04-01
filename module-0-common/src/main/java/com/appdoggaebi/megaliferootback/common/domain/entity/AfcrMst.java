package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "afcrMst")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class AfcrMst {

    @Id
    @Column(name = "afcrCd", length = 10)
    private String afcrCd;

    @Column(name = "afcrNm", length = 50)
    private String afcrNm;

    @Column(name = "agency_afcrCd", length = 10)
    private String agencyAfcrCd;

    @Column(name = "agency_afcrNm", length = 50)
    private String agencyAfcrNm;

    @Column(name = "rmk", length = 200)
    private String rmk;

    @Column(name = "sysdate")
    private LocalDateTime sysdate;

}