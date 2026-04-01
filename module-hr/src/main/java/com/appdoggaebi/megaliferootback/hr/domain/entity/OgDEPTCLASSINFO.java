package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "OG_DEPTCLASSINFO")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class OgDEPTCLASSINFO {

    @Id
    @Column(name = "DT_REORG", length = 6)
    private String dtReorg;

    @Column(name = "NM_CONTENTS", length = 100)
    private String nmContents;

    @Column(name = "NM_REASON", length = 100)
    private String nmReason;

    @Column(name = "YN_USE", length = 1)
    private String ynUse;

    @Column(name = "YN_CLOSE", length = 1)
    private String ynClose;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}