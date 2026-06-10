package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.rcproxy.dbstore.external.RootCommonDbStoreClient;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * FC 프론트가 DB 스토어 잔여 카운트를 조회하는 엔드포인트.
 * 결제 진입/지역 변경 시 호출 — 품절 표시 / stepper max 설정에 사용.
 *
 * <p>실제 풀 조작(예약/구매/해제)은 {@code FcPaymentService} 의 결제 흐름 안에서만 발생.
 * 프론트가 직접 호출하지 않음.
 */
@RestController
@RequestMapping("/api/v1/fc/dbstore")
@RequiredArgsConstructor
public class FcDbStoreController {

    private final RootCommonDbStoreClient dbStoreClient;

    /**
     * 잔여 카운트.
     * @param productSlug charge/megacare/daiku/refund/fingerprint/hobby/military/business/lifecycle/civic/kids/finance
     * @param regionGroup ALL/SUDOGWON/CHUNGCHEONG/YEONGNAM/HONAM/GANGWON_JEJU (null/blank → 전국)
     */
    @GetMapping("/stock-count")
    public Map<String, Object> stockCount(@CurrentFcUser FcUserContext user,
                                          @RequestParam(name = "productSlug") String productSlug,
                                          @RequestParam(name = "regionGroup", required = false) String regionGroup) {
        String dbTypeCode = slugToDbTypeCode(productSlug);
        long count = dbStoreClient.stockCount(dbTypeCode, regionGroup);
        return FcApiResponse.ok(Map.of("count", count));
    }

    private static String slugToDbTypeCode(String slug) {
        return switch (slug == null ? "" : slug) {
            case "charge" -> "차금차금db";
            case "megacare" -> "메가케어db";
            case "daiku" -> "다큐상조db";
            case "refund" -> "환급금db";
            case "fingerprint" -> "지문적성db";
            case "hobby" -> "계절별취미db";
            case "military" -> "군인db";
            case "business" -> "사업자db";
            case "lifecycle" -> "생애주기db";
            case "civic" -> "시민보장db";
            case "kids" -> "어린이db";
            case "finance" -> "재무설계db";
            default -> "기타db";
        };
    }
}
