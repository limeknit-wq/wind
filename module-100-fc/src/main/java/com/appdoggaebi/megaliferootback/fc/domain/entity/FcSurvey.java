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
 * FC AI 사전 설문지 — 한 row = 한 발송 = 한 응답.
 *
 * <p>흐름: FC 가 발송({@link #create}) → 상태 'S' → 고객이 공개 URL 에서 제출({@link #submit}) → 상태 'C'.
 * 7일 내 미제출은 스케줄러({@link #markExpired})가 'E' 로 일괄 처리.
 *
 * <p>격리키: {@link #managerEmployeeCode} (JWT noEmp). 본인이 발송한 row 만 조회/삭제 가능.
 * <p>매칭(불러오기): 담당자코드 + 고객명 + 휴대전화(숫자만) 정확 일치 + 상태='C' + 삭제='F'.
 */
@Entity
@Table(name = "FC_AI사전설문")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcSurvey {

    public static final String STATUS_SENT = "S";
    public static final String STATUS_COMPLETED = "C";
    public static final String STATUS_EXPIRED = "E";

    public static final String ALIMTALK_SENT = "SENT";
    public static final String ALIMTALK_FAILED = "FAILED";
    public static final String ALIMTALK_SMS_FALLBACK = "SMS_FALLBACK";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "담당자코드", nullable = false, length = 10)
    private String managerEmployeeCode;

    /** UUID v4 hex 32자 (대시 제거). 공개 URL 의 path 파라미터. */
    @Column(name = "토큰", nullable = false, length = 32, unique = true)
    private String token;

    @Nationalized
    @Column(name = "고객명", nullable = false, length = 50)
    private String customerName;

    /** 숫자만 (예: "01012345678"). */
    @Column(name = "휴대전화", nullable = false, length = 20)
    private String phone;

    /** YYYYMMDD 8자리, 옵셔널. */
    @Column(name = "생년월일", length = 10)
    private String birthDate;

    /** 'S'=sent / 'C'=completed / 'E'=expired */
    @Column(name = "상태", nullable = false, length = 1)
    private String status;

    @Column(name = "발송일시", nullable = false)
    private LocalDateTime sentAt;

    @Column(name = "만료일시", nullable = false)
    private LocalDateTime expiresAt;

    @Column(name = "완료일시")
    private LocalDateTime completedAt;

    @Nationalized
    @Column(name = "응답JSON", columnDefinition = "NVARCHAR(MAX)")
    private String responseJson;

    /** 'T'/'F' — ③ 개인정보 수집·이용 (필수 동의). 제출 시점 'T'. */
    @Column(name = "동의여부", nullable = false, length = 1)
    private String agreedYn;

    @Column(name = "알림톡요청ID", length = 100)
    private String alimtalkRequestId;

    @Column(name = "알림톡상태", length = 20)
    private String alimtalkStatus;

    @Nationalized
    @Column(name = "알림톡오류", length = 500)
    private String alimtalkError;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    @Column(name = "삭제여부", nullable = false, length = 1)
    private String deletedYn;

    public static FcSurvey create(String managerEmployeeCode, String token,
                                  String customerName, String phone, String birthDate,
                                  int expireDays) {
        LocalDateTime now = LocalDateTime.now();
        FcSurvey e = new FcSurvey();
        e.managerEmployeeCode = managerEmployeeCode;
        e.token = token;
        e.customerName = customerName;
        e.phone = phone;
        e.birthDate = (birthDate == null || birthDate.isBlank()) ? null : birthDate;
        e.status = STATUS_SENT;
        e.sentAt = now;
        e.expiresAt = now.plusDays(expireDays);
        e.agreedYn = "F";
        e.registeredAt = now;
        e.modifiedAt = now;
        e.deletedYn = "F";
        return e;
    }

    public void markAlimtalkSent(String requestId) {
        this.alimtalkRequestId = requestId;
        this.alimtalkStatus = ALIMTALK_SENT;
        this.alimtalkError = null;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markAlimtalkFailed(String reason, boolean smsFallback) {
        this.alimtalkStatus = smsFallback ? ALIMTALK_SMS_FALLBACK : ALIMTALK_FAILED;
        this.alimtalkError = truncate(reason, 500);
        this.modifiedAt = LocalDateTime.now();
    }

    /** 공개 제출 — 상태 'C' 로 전환 + 응답 JSON + 필수 동의. */
    public void submit(String responseJson, boolean agreedPrivacy) {
        this.responseJson = responseJson;
        this.agreedYn = agreedPrivacy ? "T" : "F";
        this.status = STATUS_COMPLETED;
        this.completedAt = LocalDateTime.now();
        this.modifiedAt = this.completedAt;
    }

    public void markExpired() {
        this.status = STATUS_EXPIRED;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markDeleted() {
        this.deletedYn = "T";
        this.modifiedAt = LocalDateTime.now();
    }

    public boolean isOwnedBy(String managerEmployeeCode) {
        return this.managerEmployeeCode != null && this.managerEmployeeCode.equals(managerEmployeeCode);
    }

    public boolean isCompleted() { return STATUS_COMPLETED.equals(this.status); }
    public boolean isExpired() { return STATUS_EXPIRED.equals(this.status); }
    public boolean isOverdue(LocalDateTime now) {
        return STATUS_SENT.equals(this.status) && this.expiresAt != null && this.expiresAt.isBefore(now);
    }

    private static String truncate(String s, int max) {
        if (s == null) return null;
        return s.length() <= max ? s : s.substring(0, max);
    }
}
