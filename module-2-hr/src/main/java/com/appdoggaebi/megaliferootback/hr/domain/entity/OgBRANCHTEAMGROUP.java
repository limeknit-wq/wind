package com.appdoggaebi.megaliferootback.hr.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "OG_BRANCH_TEAMGROUP")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class OgBRANCHTEAMGROUP {

    @Id
    @Column(name = "BR_TEAMCODE", length = 10)
    private String brTeamcode;

    @Column(name = "BR_TEAMNAME", length = 50)
    private String brTeamname;

    @Column(name = "CD_BRANCH", length = 10)
    private String cdBranch;

    @Column(name = "YN_DIRECT", length = 1)
    private String ynDirect;

    @Column(name = "NO_SORT")
    private Integer noSort;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}