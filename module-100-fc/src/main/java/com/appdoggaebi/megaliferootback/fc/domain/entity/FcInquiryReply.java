package com.appdoggaebi.megaliferootback.fc.domain.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.Nationalized;

import java.time.LocalDateTime;

/**
 * FC 1:1 문의 답변 (테이블: FC_문의_답변).
 *
 * 한 문의에 답변 1개 (문의일련번호 UNIQUE).
 * fc-admin만 답변 작성/수정. 소프트 삭제.
 */
@Entity
@Table(name = "FC_문의_답변")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcInquiryReply {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "문의일련번호", nullable = false, unique = true)
    private Long inquiryId;

    @Nationalized
    @Column(name = "내용", nullable = false)
    private String content;

    @Column(name = "답변자코드", nullable = false, length = 10)
    private String replierEmployeeCode;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn;

    public static FcInquiryReply create(Long inquiryId, String content, String replierEmployeeCode) {
        FcInquiryReply r = new FcInquiryReply();
        r.inquiryId = inquiryId;
        r.content = content;
        r.replierEmployeeCode = replierEmployeeCode;
        LocalDateTime now = LocalDateTime.now();
        r.registeredAt = now;
        r.modifiedAt = now;
        r.deletedYn = "F";
        return r;
    }

    public void updateContent(String content) {
        this.content = content;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markDeleted() {
        this.deletedYn = "T";
        this.modifiedAt = LocalDateTime.now();
    }
}
