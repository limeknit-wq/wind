package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "SY_AUTO_EXEC_PROC_HIS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class SyAutoExecProcHis {

    @Id
    @Column(name = "SEQNO")
    private Long seqno;

    @Column(name = "DT_WORK", length = 8)
    private String dtWork;

    @Column(name = "PROC_NAME", length = 50)
    private String procName;

    @Column(name = "PARAM_NAME", length = 200)
    private String paramName;

    @Column(name = "STS_WORK", length = 10)
    private String stsWork;

    @Column(name = "GROUP_NO")
    private Long groupNo;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

}