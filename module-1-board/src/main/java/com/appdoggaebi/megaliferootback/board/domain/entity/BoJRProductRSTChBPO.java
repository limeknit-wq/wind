package com.appdoggaebi.megaliferootback.board.domain.entity;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "BO_주력상품리스트_첨부파일")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor
@Builder
@IdClass(BoJRProductRSTChBPO.Id.class)
public class BoJRProductRSTChBPO {

    @jakarta.persistence.Id
    @Column(name = "상품분류코드", length = 10)
    private String productClassificationCode;

    @jakarta.persistence.Id
    @Column(name = "파일증가번호")
    private Long Number;

    @Column(name = "첨부파일명", length = 100)
    private String attachmentFileName;

    @Column(name = "첨부파일사이즈")
    private Integer colUnnamed;

    @Column(name = "첨부파일내용", columnDefinition = "varbinary(max)")
    private byte[] Content;

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class Id implements Serializable {
        private String productClassificationCode;
        private Long Number;
    }
}