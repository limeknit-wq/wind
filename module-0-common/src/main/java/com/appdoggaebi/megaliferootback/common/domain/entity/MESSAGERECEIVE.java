package com.appdoggaebi.megaliferootback.common.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;
import java.time.LocalDateTime;

@Entity
@Table(name = "MESSAGE_RECEIVE")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(MESSAGERECEIVE.Id.class)
public class MESSAGERECEIVE {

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
    @Column(name = "SEND_ID")
    private Long sendId;

    @jakarta.persistence.Id
    @Column(name = "SEND_NO_EMP", length = 50)
    private String sendNoEmp;

    @jakarta.persistence.Id
    @Column(name = "NO_EMP", length = 50)
    private String noEmp;

    @Column(name = "SEND_NM_KORNAME", length = 50)
    private String sendNmKorname;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private Long id;
        private String nmKorname;
        private String message;
        private LocalDateTime date;
        private Short isRead;
        private Long sendId;
        private String sendNoEmp;
        private String noEmp;
    }
}