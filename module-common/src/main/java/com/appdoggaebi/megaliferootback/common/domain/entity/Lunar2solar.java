package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "lunar2solar")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Lunar2solar {

    @Id
    @Column(name = "num")
    private Integer num;

    @Column(name = "lunar_date")
    private LocalDateTime lunarDate;

    @Column(name = "solar_date")
    private LocalDateTime solarDate;

    @Column(name = "yun")
    private Boolean yun;

    @Column(name = "ganji", columnDefinition = "char(5)")
    private String ganji;

}