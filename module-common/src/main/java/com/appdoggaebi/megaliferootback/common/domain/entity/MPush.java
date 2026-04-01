package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "M_PUSH")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class MPush {

    @Id
    @Column(name = "ID")
    private Integer id;

    @Column(name = "talktype", length = 15)
    private String talktype;

    @Column(name = "contentid", length = 15)
    private String contentid;

    @Column(name = "talk_gid", length = 15)
    private String talkGid;

    @Column(name = "userid", length = 15)
    private String userid;

    @Column(name = "talkmsg", length = 500)
    private String talkmsg;

    @Column(name = "target_userid", length = 15)
    private String targetUserid;

    @Column(name = "AUDIT_DTM")
    private LocalDateTime auditDtm;

}