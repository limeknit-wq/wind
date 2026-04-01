package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "MK_KNOWSHARING_POINT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(MkKNOWSHARINGPOINT.Id.class)
public class MkKNOWSHARINGPOINT {

    @jakarta.persistence.Id
    @Column(name = "C_REG_USER_ID", length = 10)
    private String cRegUserId;

    @jakarta.persistence.Id
    @Column(name = "C_REL_SEQ_NO")
    private Long cRelSeqNo;

    @Column(name = "C_VIEW_POINT")
    private Long cViewPoint;

    @Column(name = "C_REG_DT")
    private LocalDateTime cRegDt;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String cRegUserId;
        private Long cRelSeqNo;
    }
}