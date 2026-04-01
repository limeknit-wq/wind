package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "M_CALENDA")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class MCALENDA {

    @Id
    @Column(name = "ID")
    private Integer id;

    @Column(name = "USERID", length = 15)
    private String userid;

    @Column(name = "KINDS")
    private Integer kinds;

    @Column(name = "FULLDAY")
    private Integer fullday;

    @Column(name = "DATES")
    private LocalDateTime dates;

    @Column(name = "TITLE", length = 255)
    private String title;

    @Column(name = "CONTENTS", length = 4000)
    private String contents;

    @Column(name = "LOCATIONS", length = 255)
    private String locations;

    @Column(name = "TIMESTART", length = 5)
    private String timestart;

    @Column(name = "TIMESTOP", length = 5)
    private String timestop;

    @Column(name = "AUDIT_ID", length = 15)
    private String auditId;

    @Column(name = "AUDIT_DTM")
    private LocalDateTime auditDtm;

    @Column(name = "css", length = 50)
    private String css;

}