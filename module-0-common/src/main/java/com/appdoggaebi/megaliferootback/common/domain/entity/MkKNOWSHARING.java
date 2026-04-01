package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

@Entity
@Table(name = "MK_KNOWSHARING")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
public class MkKNOWSHARING {

    @Id
    @Column(name = "C_SEQ_NO")
    private Long cSeqNo;

    @Column(name = "C_CATEGORY", length = 2)
    private String cCategory;

    @Column(name = "C_TITLE", length = 200)
    private String cTitle;

    @Column(name = "C_CONTENTS", columnDefinition = "nvarchar(max)")
    private String cContents;

    @Column(name = "C_READ_CNT")
    private Long cReadCnt;

    @Column(name = "C_FILE_CNT")
    private Long cFileCnt;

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

    @Column(name = "C_REG_NM", length = 50)
    private String cRegNm;

}