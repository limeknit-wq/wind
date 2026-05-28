package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcEducationProgressUpdateRequest;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcEducationLessonProgress;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcEducationPurchaseItem;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcEducationService;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.RootCommonEducationClient;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.dto.RcEducationPage;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.dto.RcEducationProductDetail;
import com.appdoggaebi.megaliferootback.rcproxy.education.external.dto.RcEducationType;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

/**
 * FC 교육 REST.
 *
 * <p>카탈로그(types/list/get) 는 공용 rootcommon proxy. 본인 라이센스/진도는 megalife FC_교육구매/진도 자체 DB.
 */
@RestController
@RequestMapping("/api/v1/fc/education")
@RequiredArgsConstructor
public class FcEducationController {

    private final RootCommonEducationClient educationClient;
    private final FcEducationService educationService;

    // ── 카탈로그 (공용 proxy) ────────────────────────────────────

    @GetMapping("/types")
    public Map<String, Object> types() {
        List<RcEducationType> types = educationClient.listTypes();
        return FcApiResponse.ok(types);
    }

    @GetMapping
    public Map<String, Object> list(@RequestParam(name = "typeCode", required = false) String typeCode,
                                    @RequestParam(name = "tag", required = false) String tag,
                                    @RequestParam(name = "keyword", required = false) String keyword,
                                    @RequestParam(defaultValue = "0") int page,
                                    @RequestParam(defaultValue = "20") int size) {
        RcEducationPage p = educationClient.list(typeCode, tag, keyword, page, size);
        if (p == null) {
            return FcApiResponse.page(java.util.Collections.emptyList(), 0L, 1, 0);
        }
        return FcApiResponse.page(p.content(), p.totalElements(), p.totalPages(), p.number());
    }

    @GetMapping("/{id}")
    public Map<String, Object> get(@PathVariable Long id) {
        RcEducationProductDetail detail = educationClient.get(id);
        return FcApiResponse.ok(detail);
    }

    // ── 내 강의실 + 강별 진도 ───────────────────────────────────

    @GetMapping("/my-purchases")
    public Map<String, Object> myPurchases(@CurrentFcUser FcUserContext user) {
        List<FcEducationPurchaseItem> items = educationService.listMyPurchases(user.getNoEmp());
        return FcApiResponse.ok(items);
    }

    @GetMapping("/purchases/{purchaseId}/lessons")
    public Map<String, Object> lessons(@CurrentFcUser FcUserContext user,
                                       @PathVariable Long purchaseId) {
        List<FcEducationLessonProgress> items = educationService.listLessons(user.getNoEmp(), purchaseId);
        return FcApiResponse.ok(items);
    }

    @PatchMapping("/purchases/{purchaseId}/lessons/{lessonId}")
    public Map<String, Object> updateProgress(@CurrentFcUser FcUserContext user,
                                              @PathVariable Long purchaseId,
                                              @PathVariable Long lessonId,
                                              @RequestBody FcEducationProgressUpdateRequest req) {
        educationService.updateLessonProgress(user.getNoEmp(), purchaseId, lessonId,
                Boolean.TRUE.equals(req.completed()));
        return FcApiResponse.ok(null);
    }
}
