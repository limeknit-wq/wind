package com.appdoggaebi.megaliferootback.auto.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "자동차비교견적_개인정보파기")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class AutoBGGJPrivacyInfoPG {

    @Id
    @Column(name = "SEQ")
    private Long seq;

    @Column(name = "개인정보사용_시작일자", length = 10)
    private String privacyInfo_StartDate;

    @Column(name = "개인정보사용_종료일자", length = 10)
    private String privacyInfo_EndDate;

    @Column(name = "파기일자", length = 10)
    private String DateValue;

    @Column(name = "파기건수")
    private Long Count;

    @Column(name = "비고", length = 300)
    private String remarks;

    @Column(name = "등록자", length = 50)
    private String registrar;

    @Column(name = "등록일자")
    private LocalDateTime registerDate;

    @Column(name = "수정자", length = 50)
    private String modifier;

    @Column(name = "수정일자")
    private LocalDateTime modifyDate;

}