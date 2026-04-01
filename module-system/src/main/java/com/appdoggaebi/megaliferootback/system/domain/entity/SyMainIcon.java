package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_MAIN_ICON")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyMainIcon {

    @Id
    @Column(name = "SEQ")
    private Integer seq;

    @Column(name = "NM_ICON", length = 100)
    private String nmIcon;

    @Column(name = "CLASS_ICON", length = 100)
    private String classIcon;

    @Column(name = "YN_USE", length = 1)
    private String ynUse;

    @Column(name = "LINKGBN", length = 10)
    private String linkgbn;

    @Column(name = "LINKTYPE", length = 10)
    private String linktype;

    @Column(name = "URL", length = 200)
    private String url;

    @Column(name = "REMARK", length = 200)
    private String remark;

    @Column(name = "REGDATE")
    private LocalDateTime regdate;

}