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
 * FC 장바구니 라인 (테이블: FC_장바구니).
 *
 * <p>격리 키: 담당자코드 = JWT noEmp — 본인 카트만 조회/수정.
 *
 * <p>UNIQUE 조합: (담당자코드, 상품유형, 상품키, 지역그룹) — 동일 조합이면 수량 합산(upsert).
 * 같은 상품 + 같은 지역이면 한 라인에 누적, 다른 지역은 별도 라인.
 *
 * <p>확장성: 새 상품 카테고리는 {@code 상품유형} + {@code 상품키} 조합만 추가. EDU 등 추가 옵션이 생기면 {@code 옵션JSON} 활용.
 */
@Entity
@Table(name = "FC_장바구니")
@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
public class FcCart {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "일련번호")
    private Long id;

    @Column(name = "담당자코드", nullable = false, length = 10)
    private String managerEmployeeCode;

    /** DB_PURCHASE / EDU_PURCHASE / ... */
    @Nationalized
    @Column(name = "상품유형", nullable = false, length = 20)
    private String productType;

    /** DB: slug(charge/megacare/daiku/refund/fingerprint), EDU: 강의 식별자 */
    @Nationalized
    @Column(name = "상품키", nullable = false, length = 100)
    private String productKey;

    @Column(name = "수량", nullable = false)
    private Integer quantity;

    /** ALL / SUDOGWON / CHUNGCHEONG / YEONGNAM / HONAM / GANGWON_JEJU. EDU 등 지역 무관 상품은 'ALL'. */
    @Nationalized
    @Column(name = "지역그룹", nullable = false, length = 20)
    private String regionGroup;

    /** 향후 옵션(강의 자료집 포함/쿠폰 등) 자유 메타. JSON. */
    @Nationalized
    @Column(name = "옵션JSON", columnDefinition = "NVARCHAR(MAX)")
    private String optionsJson;

    @Column(name = "등록일시", nullable = false)
    private LocalDateTime registeredAt;

    @Column(name = "수정일시", nullable = false)
    private LocalDateTime modifiedAt;

    public static FcCart create(String managerEmployeeCode, String productType,
                                String productKey, int quantity, String regionGroup,
                                String optionsJson) {
        FcCart c = new FcCart();
        c.managerEmployeeCode = managerEmployeeCode;
        c.productType = productType;
        c.productKey = productKey;
        c.quantity = quantity;
        c.regionGroup = (regionGroup == null || regionGroup.isBlank()) ? "ALL" : regionGroup;
        c.optionsJson = optionsJson;
        LocalDateTime now = LocalDateTime.now();
        c.registeredAt = now;
        c.modifiedAt = now;
        return c;
    }

    /** 같은 상품 + 같은 지역 라인에 수량 합산 (upsert). */
    public void addQuantity(int delta) {
        if (delta <= 0) return;
        this.quantity = (this.quantity == null ? 0 : this.quantity) + delta;
        this.modifiedAt = LocalDateTime.now();
    }

    /** 수량 직접 변경. */
    public void changeQuantity(int newQuantity) {
        if (newQuantity <= 0) {
            throw new IllegalArgumentException("수량은 1 이상이어야 합니다.");
        }
        this.quantity = newQuantity;
        this.modifiedAt = LocalDateTime.now();
    }

    public boolean isOwnedBy(String employeeCode) {
        return this.managerEmployeeCode != null && this.managerEmployeeCode.equals(employeeCode);
    }
}
