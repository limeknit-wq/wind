package com.appdoggaebi.megaliferootback.board.domain.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "BO_SCORE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class BoSCORE {

    @Id
    @Column(name = "POINTIDX")
    private Long pointidx;

    @Column(name = "TABLENAME", length = 50)
    private String tablename;

    @Column(name = "IDX")
    private Long idx;

    @Column(name = "POINT")
    private Integer point;

    @Column(name = "NO_EMP", length = 50)
    private String noEmp;

}