package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCartAddRequest;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCartUpdateRequest;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCart;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCartLineItem;
import com.appdoggaebi.megaliferootback.fc.repository.FcCartQdslRepository;
import com.appdoggaebi.megaliferootback.rcproxy.dbstore.external.RootCommonDbStoreClient;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.RootCommonEducationClient;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.dto.RcEducationProductDetail;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;

/**
 * FC 장바구니 서비스. 모든 메서드에서 본인(담당자코드 = noEmp) 격리 검증.
 *
 * <p>카트 라인은 (담당자, 상품유형, 상품키, 지역그룹) 4-튜플 UNIQUE. 추가 시 동일 조합이면 수량 합산.
 */
@Service
@RequiredArgsConstructor
public class FcCartService {

    private static final Logger log = LoggerFactory.getLogger(FcCartService.class);
    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss");

    private final FcCartQdslRepository cartRepository;
    private final RootCommonDbStoreClient dbStoreClient;
    private final RootCommonEducationClient educationClient;

    // ── 상품 슬러그 → DB유형코드 + 표시명 + 단가 (DB_PURCHASE 전용 메타) ──
    // EDU 등 다른 상품 카테고리가 들어오면 별도 매핑 필요. 현재 DB 한정.
    private record DbProductMeta(String dbTypeCode, String title, long unitPrice) {}
    private static final Map<String, DbProductMeta> DB_PRODUCTS = Map.of(
            "charge",       new DbProductMeta("차금차금db", "차금차금 DB", 15000L),
            "megacare",     new DbProductMeta("메가케어db", "메가케어 DB", 22000L),
            "daiku",        new DbProductMeta("다큐상조db", "다큐상조 DB", 18500L),
            "refund",       new DbProductMeta("환급금db",   "환급금 DB",   11000L),
            "fingerprint",  new DbProductMeta("지문적성db", "지문적성 DB", 13000L)
    );
    private static final Map<String, String> REGION_LABELS = Map.of(
            "ALL",          "지역 무관 (전국)",
            "SUDOGWON",     "수도권 (서울·경기·인천)",
            "CHUNGCHEONG",  "충청권",
            "YEONGNAM",     "영남권",
            "HONAM",        "호남권",
            "GANGWON_JEJU", "강원/제주"
    );

    // ── 조회 (라인별 잔여 카운트 동봉) ─────────────────────────────────

    @Transactional(readOnly = true)
    public List<FcCartLineItem> listMyCart(String employeeCode) {
        List<FcCart> rows = cartRepository.findAllByOwner(employeeCode);
        return rows.stream().map(this::toLineItem).toList();
    }

    private FcCartLineItem toLineItem(FcCart c) {
        Long stock = null;
        Long unitPrice = null;
        String title = c.getProductKey();
        String thumbnailUrl = null;
        Integer accessDays = null;

        if ("DB_PURCHASE".equals(c.getProductType())) {
            DbProductMeta meta = DB_PRODUCTS.get(c.getProductKey());
            if (meta != null) {
                title = meta.title();
                unitPrice = meta.unitPrice();
                try {
                    stock = dbStoreClient.stockCount(meta.dbTypeCode(), c.getRegionGroup());
                } catch (Exception e) {
                    log.warn("[Cart.stockCount] failed slug={} region={} : {}",
                            c.getProductKey(), c.getRegionGroup(), e.toString());
                    stock = null;
                }
            }
        } else if ("EDU_PURCHASE".equals(c.getProductType())) {
            // EDU 라인 — root-common 카탈로그에서 title/unitPrice/thumbnailUrl/accessDays enrichment.
            // 라이센스는 무한이라 stock 은 항상 null. 카탈로그 호출 실패 시 폴백(productKey 표시).
            try {
                Long productId = Long.parseLong(c.getProductKey());
                RcEducationProductDetail prod = educationClient.get(productId);
                if (prod != null) {
                    if (prod.title() != null && !prod.title().isBlank()) title = prod.title();
                    unitPrice = effectiveEduPrice(prod);
                    thumbnailUrl = prod.thumbnailUrl();
                    accessDays = prod.accessDays();
                }
            } catch (NumberFormatException nfe) {
                log.warn("[Cart.edu] productKey 가 숫자가 아님 id={} key={}", c.getId(), c.getProductKey());
            } catch (Exception e) {
                log.warn("[Cart.edu] 카탈로그 조회 실패 id={} productKey={} : {}",
                        c.getId(), c.getProductKey(), e.toString());
            }
        }
        return new FcCartLineItem(
                c.getId(),
                c.getProductType(),
                c.getProductKey(),
                title,
                c.getQuantity(),
                c.getRegionGroup(),
                REGION_LABELS.getOrDefault(c.getRegionGroup(), c.getRegionGroup()),
                unitPrice,
                stock,
                c.getOptionsJson(),
                DATETIME_FMT.format(c.getRegisteredAt()),
                thumbnailUrl,
                accessDays
        );
    }

    /** 교육 단가 — 할인가 우선, 없으면 정가. null/0 이면 0 ({@link FcPaymentService#effectivePrice} 와 동일 규칙). */
    private static long effectiveEduPrice(RcEducationProductDetail prod) {
        if (prod == null) return 0L;
        if (prod.discountPrice() != null && prod.discountPrice() > 0) return prod.discountPrice();
        if (prod.originalPrice() != null) return prod.originalPrice();
        return 0L;
    }

    // ── 추가 (upsert — 동일 조합 합산) ─────────────────────────────────

    @Transactional
    public FcCartLineItem add(String employeeCode, FcCartAddRequest req) {
        validateAdd(req);
        String region = (req.regionGroup() == null || req.regionGroup().isBlank()) ? "ALL" : req.regionGroup();
        FcCart line = cartRepository.findByOwnerProduct(employeeCode, req.productType(), req.productKey(), region)
                .orElse(null);
        if (line != null) {
            line.addQuantity(req.quantity());
        } else {
            line = FcCart.create(employeeCode, req.productType(), req.productKey(),
                    req.quantity(), region, req.optionsJson());
            cartRepository.save(line);
        }
        log.info("[Cart.add] employee={} type={} key={} qty={} region={}",
                employeeCode, req.productType(), req.productKey(), req.quantity(), region);
        return toLineItem(line);
    }

    private void validateAdd(FcCartAddRequest req) {
        if (req.productType() == null || req.productType().isBlank())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "productType 필수");
        if (req.productKey() == null || req.productKey().isBlank())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "productKey 필수");
        if (req.quantity() == null || req.quantity() <= 0)
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "quantity 는 1 이상");
        // EDU 는 1로 강제 (확장 시점에 조정)
        if ("EDU_PURCHASE".equals(req.productType()) && req.quantity() != 1) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "교육·강의는 수량 1로만 담을 수 있습니다");
        }
    }

    // ── 수량 변경 ─────────────────────────────────────────────────────

    @Transactional
    public FcCartLineItem updateQuantity(String employeeCode, Long id, FcCartUpdateRequest req) {
        if (req.quantity() == null || req.quantity() <= 0)
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "quantity 는 1 이상");
        FcCart line = cartRepository.findById(id)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "카트 라인이 없습니다"));
        if (!line.isOwnedBy(employeeCode)) {
            throw new ResponseStatusException(HttpStatus.NOT_FOUND, "카트 라인이 없습니다"); // 격리: 존재 은닉
        }
        line.changeQuantity(req.quantity());
        return toLineItem(line);
    }

    // ── 삭제 ──────────────────────────────────────────────────────────

    @Transactional
    public void remove(String employeeCode, Long id) {
        FcCart line = cartRepository.findById(id).orElse(null);
        if (line == null || !line.isOwnedBy(employeeCode)) return; // 멱등 + 격리
        cartRepository.delete(line);
    }

    @Transactional
    public int removeMultiple(String employeeCode, List<Long> ids) {
        if (ids == null || ids.isEmpty()) return 0;
        long deleted = cartRepository.deleteByIdsForOwner(ids, employeeCode);
        return (int) deleted;
    }
}
