package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_CRPOLLSUB")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsCRPOLLSUB.Id.class)
public class IsCRPOLLSUB {

    @jakarta.persistence.Id
    @Column(name = "POLLSEQ")
    private Long pollseq;

    @jakarta.persistence.Id
    @Column(name = "QUESTION_NO")
    private Integer questionNo;

    @jakarta.persistence.Id
    @Column(name = "ANSWER_NO")
    private Integer answerNo;

    @Column(name = "QUESTION_DESC", length = 500)
    private String questionDesc;

    @Column(name = "IMAGEURL", length = 500)
    private String imageurl;

    @Column(name = "SCORE")
    private Integer score;

    @Column(name = "USE_FLG", length = 1)
    private String useFlg;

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
        private Long pollseq;
        private Integer questionNo;
        private Integer answerNo;
    }
}