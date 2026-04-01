package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_EDUCATION_REQUEST")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsEDUCATIONREQUEST.Id.class)
public class IsEDUCATIONREQUEST {

    @jakarta.persistence.Id
    @Column(name = "SEQNO")
    private Long seqno;

    @jakarta.persistence.Id
    @Column(name = "EDU_IDX")
    private Long eduIdx;

    @Column(name = "NO_EMP", length = 10)
    private String noEmp;

    @Column(name = "NO_HP", length = 15)
    private String noHp;

    @Column(name = "DT_REQUEST", length = 8)
    private String dtRequest;

    @Column(name = "YN_APPLY", length = 1)
    private String ynApply;

    @Column(name = "YN_ATTEND", length = 1)
    private String ynAttend;

    @Column(name = "BIGO", length = 100)
    private String bigo;

    @Column(name = "NO_REGIST", length = 10)
    private String noRegist;

    @Column(name = "DT_REGIST")
    private LocalDateTime dtRegist;

    @Column(name = "NO_MODIFY", length = 10)
    private String noModify;

    @Column(name = "DT_MODIFY")
    private LocalDateTime dtModify;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long seqno;
        private Long eduIdx;
    }
}