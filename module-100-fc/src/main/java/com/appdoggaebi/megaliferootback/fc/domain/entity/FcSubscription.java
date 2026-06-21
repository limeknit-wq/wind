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
 * FC 유료 플랜 구독.
 * 격리키: 담당자코드 = JWT noEmp. 본인 구독만 조회.
 *
 * <p>"Basic 이상" 활성 구독이 있어야 설계요청/보험청구/실적리포트 사용 가능
 * ({@code FcSubscriptionService#isActive}). 활성 판정 = 상태='활성' AND 만료일시 >= now.
 * 결제 성공 시 {@code activate()} 로 활성화하고, 만료일시는 결제주기에 따라 +1개월/+1년.
 */
@Entity
@Table(name = "FC_구독")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcSubscription {

    public static final String STATUS_ACTIVE = "활성";
    public static final String STATUS_EXPIRED = "만료";
    public static final String STATUS_CANCELED = "취소";

    public static final String CYCLE_MONTHLY = "월결제";
    public static final String CYCLE_YEARLY = "연결제";

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "담당자코드", nullable = false, length = 10)
    private String managerEmployeeCode;

    /** 'Basic' | 'Premium' */
    @Column(name = "플랜", nullable = false, length = 20)
    private String plan;

    /** '월결제' | '연결제' */
    @Nationalized
    @Column(name = "결제주기", nullable = false, length = 10)
    private String billingCycle;

    /** '활성' | '만료' | '취소' */
    @Nationalized
    @Column(name = "상태", nullable = false, length = 10)
    private String status;

    @Column(name = "시작일시", nullable = false)
    private LocalDateTime startedAt;

    @Column(name = "만료일시", nullable = false)
    private LocalDateTime expiresAt;

    @Column(name = "결제주문번호", length = 64)
    private String orderId;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    public static FcSubscription activate(String managerEmployeeCode, String plan, String billingCycle,
                                          LocalDateTime startedAt, LocalDateTime expiresAt, String orderId) {
        FcSubscription s = new FcSubscription();
        s.managerEmployeeCode = managerEmployeeCode;
        s.plan = plan;
        s.billingCycle = billingCycle;
        s.status = STATUS_ACTIVE;
        s.startedAt = startedAt;
        s.expiresAt = expiresAt;
        s.orderId = orderId;
        s.registeredAt = LocalDateTime.now();
        s.modifiedAt = s.registeredAt;
        return s;
    }

    /** 현재 시점 기준 활성 여부. */
    public boolean isActiveAt(LocalDateTime now) {
        return STATUS_ACTIVE.equals(status) && expiresAt != null && expiresAt.isAfter(now);
    }

    /** 업그레이드 — 만료일/주기 유지하고 플랜만 상향 (같은 주기 차액 일할 정산). */
    public void upgradeTo(String plan, String orderId) {
        this.plan = plan;
        if (orderId != null) this.orderId = orderId;
        this.modifiedAt = LocalDateTime.now();
    }

    /** 기간 갱신 — 주기 변경(월→연 등) 시 플랜·주기·기간을 새로 설정 (잔여 크레딧 차감 후). */
    public void renewTerm(String plan, String billingCycle, LocalDateTime startedAt,
                          LocalDateTime expiresAt, String orderId) {
        this.plan = plan;
        this.billingCycle = billingCycle;
        this.startedAt = startedAt;
        this.expiresAt = expiresAt;
        this.status = STATUS_ACTIVE;
        if (orderId != null) this.orderId = orderId;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markExpired() {
        this.status = STATUS_EXPIRED;
        this.modifiedAt = LocalDateTime.now();
    }

    public void markCanceled() {
        this.status = STATUS_CANCELED;
        this.modifiedAt = LocalDateTime.now();
    }
}
