package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.time.LocalDateTime;

@Entity
@Table(name = "FAV4_INSURANCENM_PAYTYPE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Fav4INSURANCENMPAYTYPE {

    @Id
    @Column(name = "INSURANCENM", length = 100)
    private String insurancenm;

    @Column(name = "ISRCORPCD", length = 10)
    private String isrcorpcd;

    @Column(name = "BOJONG_CODE", length = 10)
    private String bojongCode;

    @Column(name = "CD_PAYTYPE", length = 10)
    private String cdPaytype;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}