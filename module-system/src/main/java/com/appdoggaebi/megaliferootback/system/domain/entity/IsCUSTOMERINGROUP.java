package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_CUSTOMERINGROUP")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsCUSTOMERINGROUP.Id.class)
public class IsCUSTOMERINGROUP {

    @jakarta.persistence.Id
    @Column(name = "SEQ_GROUP")
    private Integer seqGroup;

    @jakarta.persistence.Id
    @Column(name = "NO_CUSTOMER")
    private Long noCustomer;

    @jakarta.persistence.Id
    @Column(name = "DELEGATEMPNO", length = 10)
    private String delegatempno;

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
        private Integer seqGroup;
        private Long noCustomer;
        private String delegatempno;
    }
}