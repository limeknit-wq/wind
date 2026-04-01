package com.appdoggaebi.megaliferootback.commission.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "FAV4_PREMIUM_ROWDATA_DELHIS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Fav4PREMIUMROWDATADELHIS {

    @Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "TABLE_NAME", length = 50)
    private String tableName;

    @Column(name = "ETC_REMARK", length = 100)
    private String etcRemark;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

}