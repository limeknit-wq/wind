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
@Table(name = "FAV5_ACCFINISH_STATUS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class Fav5ACCFINISHSTATUS {

    @Id
    @Column(name = "ACCYYMM", length = 6)
    private String accyymm;

    @Column(name = "DT_SCHEDULE", length = 8)
    private String dtSchedule;

    @Column(name = "YN_STATUS", length = 1)
    private String ynStatus;

    @Column(name = "ACC_SCHEDULE", length = 8)
    private String accSchedule;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

}