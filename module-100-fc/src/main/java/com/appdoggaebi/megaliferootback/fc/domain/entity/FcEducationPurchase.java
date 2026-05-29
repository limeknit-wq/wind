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

import java.math.BigDecimal;
import java.time.LocalDateTime;

/**
 * FC 교육 구매 (라이센스). 사원당 같은 강 중복 구매 차단.
 *
 * <p>콘텐츠 자체(제목/강사/강 등)는 root-common rootcommon DB의 교육상품/교육강에 있고,
 * 본 엔티티는 educationProductId 만 참조한다 (cross-DB, FK 아님).
 * 콘텐츠 변경/삭제와 라이센스는 독립적으로 보존되도록 구매 시점 제목 스냅샷 저장.
 */
@Entity
@Table(name = "FC_교육구매")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcEducationPurchase {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "담당자코드", nullable = false, length = 10)
    private String managerEmployeeCode;

    /** root-common 교육상품.일련번호 (cross-DB, FK 아님). */
    @Column(name = "교육상품id", nullable = false)
    private Long educationProductId;

    @Nationalized
    @Column(name = "교육상품제목", nullable = false, length = 300)
    private String educationProductTitle;

    @Column(name = "구매가격", nullable = false)
    private Long purchasePrice;

    @Column(name = "구매일시", nullable = false)
    private LocalDateTime purchasedAt;

    @Column(name = "수강시작일", nullable = false)
    private LocalDateTime accessStartedAt;

    /** NULL = 무제한. */
    @Column(name = "수강종료일")
    private LocalDateTime accessEndsAt;

    @Column(name = "진도율", nullable = false, precision = 5, scale = 2)
    private BigDecimal progressPercent;

    @Column(name = "마지막학습일시")
    private LocalDateTime lastStudiedAt;

    /** 결제 record 와 연결 (단일/카트 둘 다). */
    @Column(name = "결제일련번호")
    private Long paymentId;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    public static FcEducationPurchase create(String managerEmployeeCode, Long productId,
                                             String productTitle, long price,
                                             Integer accessDays, Long paymentId) {
        FcEducationPurchase p = new FcEducationPurchase();
        p.managerEmployeeCode = managerEmployeeCode;
        p.educationProductId = productId;
        p.educationProductTitle = productTitle;
        p.purchasePrice = price;
        LocalDateTime now = LocalDateTime.now();
        p.purchasedAt = now;
        p.accessStartedAt = now;
        p.accessEndsAt = (accessDays == null || accessDays <= 0) ? null : now.plusDays(accessDays);
        p.progressPercent = BigDecimal.ZERO;
        p.paymentId = paymentId;
        p.registeredAt = now;
        p.modifiedAt = now;
        return p;
    }

    /**
     * 시간 가중 진도율. {@code lessonRatios} 는 각 강의 시청 비율(0~1). 비어있으면 0%.
     */
    public void recomputeProgress(java.util.List<Double> lessonRatios, int totalLessons) {
        if (totalLessons <= 0 || lessonRatios == null || lessonRatios.isEmpty()) {
            this.progressPercent = BigDecimal.ZERO;
        } else {
            double sum = 0.0;
            for (Double r : lessonRatios) sum += (r == null ? 0.0 : Math.max(0.0, Math.min(1.0, r)));
            this.progressPercent = BigDecimal.valueOf(sum * 100.0 / totalLessons)
                    .setScale(2, java.math.RoundingMode.HALF_UP);
        }
        this.lastStudiedAt = LocalDateTime.now();
        this.modifiedAt = this.lastStudiedAt;
    }

    public boolean isOwnedBy(String employeeCode) {
        return this.managerEmployeeCode != null && this.managerEmployeeCode.equals(employeeCode);
    }
}
