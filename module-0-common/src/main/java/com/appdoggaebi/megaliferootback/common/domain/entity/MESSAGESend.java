package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "MESSAGE_SEND")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(MESSAGESend.Id.class)
public class MESSAGESend {

    @jakarta.persistence.Id
    @Column(name = "ID")
    private Long id;

    @jakarta.persistence.Id
    @Column(name = "NM_KORNAME", length = 50)
    private String nmKorname;

    @jakarta.persistence.Id
    @Column(name = "MESSAGE", columnDefinition = "text")
    private String message;

    @jakarta.persistence.Id
    @Column(name = "DATE")
    private LocalDateTime date;

    @jakarta.persistence.Id
    @Column(name = "IS_READ")
    private Short isRead;

    @jakarta.persistence.Id
    @Column(name = "RECEIVE_NO_EMP", length = 50)
    private String receiveNoEmp;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 50)
    private String noEmp;

    @Column(name = "RECEIVE_KORNAME", length = 50)
    private String receiveKorname;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long id;
        private String nmKorname;
        private String message;
        private LocalDateTime date;
        private Short isRead;
        private String receiveNoEmp;
        private String noEmp;
    }
}