package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "MK_KNOWSHARING_COMMENT")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(MkKNOWSHARINGCOMMENT.Id.class)
public class MkKNOWSHARINGCOMMENT {

    @jakarta.persistence.Id
    @Column(name = "C_SEQ_NO")
    private Integer cSeqNo;

    @jakarta.persistence.Id
    @Column(name = "C_REL_SEQ_NO")
    private Long cRelSeqNo;

    @Column(name = "C_CONTENTS", columnDefinition = "nvarchar(max)")
    private String cContents;

    @Column(name = "C_YN_DEL", length = 1)
    private String cYnDel;

    @Column(name = "C_REG_USER_ID", length = 10)
    private String cRegUserId;

    @Column(name = "C_REG_DT")
    private LocalDateTime cRegDt;

    @Column(name = "C_MOD_USER_ID", length = 10)
    private String cModUserId;

    @Column(name = "C_MOD_DT")
    private LocalDateTime cModDt;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Integer cSeqNo;
        private Long cRelSeqNo;
    }
}