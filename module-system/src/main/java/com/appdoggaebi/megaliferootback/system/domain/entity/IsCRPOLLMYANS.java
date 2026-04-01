package com.appdoggaebi.megaliferootback.system.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "IS_CRPOLLMYANS")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(IsCRPOLLMYANS.Id.class)
public class IsCRPOLLMYANS {

    @jakarta.persistence.Id
    @Column(name = "POLLSEQ")
    private Long pollseq;

    @jakarta.persistence.Id
    @Column(name = "QUESTION_NO")
    private Integer questionNo;

    @jakarta.persistence.Id
    @Column(name = "USER_ID", length = 10)
    private String userId;

    @jakarta.persistence.Id
    @Column(name = "ANSWER_NO")
    private Integer answerNo;

    @Column(name = "SUBJEC_ANS", length = 2000)
    private String subjecAns;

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
        private String userId;
        private Integer answerNo;
    }
}