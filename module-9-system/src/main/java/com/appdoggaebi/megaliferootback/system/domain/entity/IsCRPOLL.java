package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "IS_CRPOLL")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class IsCRPOLL {

    @Id
    @Column(name = "POLLSEQ")
    private Long pollseq;

    @Column(name = "SUBJECT", length = 1000)
    private String subject;

    @Column(name = "FROM_DT", length = 8)
    private String fromDt;

    @Column(name = "TO_DT", length = 8)
    private String toDt;

    @Column(name = "USE_FLG", length = 1)
    private String useFlg;

    @Column(name = "DELYN", length = 1)
    private String delyn;

    @Column(name = "REMARK", length = 500)
    private String remark;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}