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
 * 팩스 전송 이력. 전체 청구 내역 페이지의 데이터 소스.
 *
 * 격리: 담당자코드 = JWT noEmp.
 * 상태 흐름: 대기 → 전송중 → (성공 | 실패)
 * 외부전송ID = 팩스 API(팝빌) receiptNum — 폴링 또는 webhook 으로 최종 상태 갱신.
 *
 * 수신팩스번호 / 수신처는 전송 시점 스냅샷 — FC_보험사번호 가 나중에 변경돼도 이력은 보존.
 */
@Entity
@Table(name = "FC_팩스전송이력")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcFaxClaim {

    public enum Status { 대기, 전송중, 성공, 실패 }

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "담당자코드", nullable = false, length = 10)
    private String managerEmployeeCode;

    @Nationalized
    @Column(name = "수신처", nullable = false, length = 100)
    private String recipient;

    @Column(name = "수신팩스번호", nullable = false, length = 20)
    private String faxNumber;

    /** 발신팩스번호 — 전송 시 사용한 본인 소유 발신번호. null 허용 (구 데이터 호환) */
    @Column(name = "발신팩스번호", length = 20)
    private String senderNumber;

    @Nationalized
    @Column(name = "고객명", nullable = false, length = 50)
    private String customerName;

    /** FC_고객 FK — 자동완성 선택 시. 자유 입력은 null */
    @Column(name = "고객일련번호")
    private Long customerId;

    @Nationalized
    @Column(name = "전송상태", nullable = false, length = 10)
    private String statusKor;

    @Column(name = "외부전송ID", length = 100)
    private String externalId;

    @Column(name = "페이지수")
    private Integer pageCount;

    @Nationalized
    @Column(name = "실패사유")
    private String failureReason;

    @Column(name = "병합PDF경로", length = 1000)
    private String mergedPdfPath;

    @Column(name = "병합PDF크기")
    private Long mergedPdfSize;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "완료일시")
    private LocalDateTime completedAt;

    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn;

    public static FcFaxClaim create(String managerEmployeeCode,
                                     String recipient, String faxNumber, String senderNumber,
                                     String customerName, Long customerId) {
        FcFaxClaim e = new FcFaxClaim();
        e.managerEmployeeCode = managerEmployeeCode;
        e.recipient = recipient;
        e.faxNumber = faxNumber;
        e.senderNumber = senderNumber;
        e.customerName = customerName;
        e.customerId = customerId;
        e.statusKor = Status.대기.name();
        e.registeredAt = LocalDateTime.now();
        e.deletedYn = "F";
        return e;
    }

    public void markSending(String externalId) {
        this.statusKor = Status.전송중.name();
        this.externalId = externalId;
    }

    public void markSuccess(Integer pageCount) {
        this.statusKor = Status.성공.name();
        this.pageCount = pageCount;
        this.completedAt = LocalDateTime.now();
    }

    public void markFailed(String reason) {
        this.statusKor = Status.실패.name();
        this.failureReason = reason;
        this.completedAt = LocalDateTime.now();
    }

    public void attachMergedPdf(String s3Key, long size) {
        this.mergedPdfPath = s3Key;
        this.mergedPdfSize = size;
    }

    public void markDeleted() {
        this.deletedYn = "T";
    }
}
