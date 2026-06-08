package com.appdoggaebi.megaliferootback.fc.controller;

import com.appdoggaebi.megaliferootback.fc.common.FcApiResponse;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCustomerCarrierUpsertRequest;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCustomerCredit4uUpsertRequest;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCustomerStatusRequest;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCustomerWriteRequest;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerAiRecommendation;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerDetail;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerExcelUploadResult;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerListItem;
import com.appdoggaebi.megaliferootback.fc.security.CurrentFcUser;
import com.appdoggaebi.megaliferootback.fc.security.FcUserContext;
import com.appdoggaebi.megaliferootback.fc.service.FcCustomerAiRecommendService;
import com.appdoggaebi.megaliferootback.fc.service.FcCustomerExcelService;
import com.appdoggaebi.megaliferootback.fc.service.FcCustomerService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.time.format.DateTimeFormatter;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;

/**
 * FC 고객관리 컨트롤러 (Phase 1: 본체 CRUD).
 *
 * 모든 엔드포인트는 JWT의 noEmp로 격리. 본인 소유 아닌 ID는 모두 404 반환 (존재 은닉).
 *
 * Phase 2 예정:
 * - /{id}/contacts (접촉이력)
 * - /{id}/voices, /{id}/voices/{voiceId}/analyze (음성·AI)
 * - /excel (업/다운로드)
 * - DB스토어 자동 등록 webhook/proxy
 */
@RestController
@RequestMapping("/api/v1/fc/customers")
@RequiredArgsConstructor
public class FcCustomerController {

    private final FcCustomerService customerService;
    private final FcCustomerExcelService excelService;
    private final FcCustomerAiRecommendService aiRecommendService;

    /**
     * 고객 목록.
     *
     * GET /api/v1/fc/customers
     *   ?progressStatus=전체|대기|진행|계약|취소
     *   &dbTypeCode=환급금db|...
     *   &keyword=이름or전화 부분일치
     *   &tag=가망 (태그1/2/3 중 하나 일치)
     *   &sort=등록일순|이름순|최근 접촉일순
     *   &page=0&size=10
     */
    @GetMapping
    public ResponseEntity<?> list(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam(required = false) String progressStatus,
            @RequestParam(required = false) String dbTypeCode,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String tag,
            /** CSV — 여러 태그 OR. 예: tags=가망,VIP */
            @RequestParam(required = false) String tags,
            /** 등록일 범위 시작 yyyy-MM-dd (해당일 00:00 포함). */
            @RequestParam(required = false) @org.springframework.format.annotation.DateTimeFormat(iso = org.springframework.format.annotation.DateTimeFormat.ISO.DATE) java.time.LocalDate registeredFrom,
            /** 등록일 범위 끝 yyyy-MM-dd (해당일 23:59 포함). */
            @RequestParam(required = false) @org.springframework.format.annotation.DateTimeFormat(iso = org.springframework.format.annotation.DateTimeFormat.ISO.DATE) java.time.LocalDate registeredTo,
            @RequestParam(required = false) String sort,
            @RequestParam(required = false) Boolean favoriteOnly,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "10") int size
    ) {
        Pageable pageable = PageRequest.of(page, size);
        List<String> tagsList = (tags == null || tags.isBlank())
                ? null
                : java.util.Arrays.stream(tags.split("[,;]"))
                        .map(String::trim).filter(s -> !s.isEmpty()).toList();
        Page<FcCustomerListItem> result = customerService.listCustomers(
                fcUser.getNoEmp(), progressStatus, dbTypeCode, keyword, tag, tagsList,
                registeredFrom, registeredTo, sort, favoriteOnly, pageable);
        Map<String, Object> body = FcApiResponse.page(result);
        body.put("statusCounts", customerService.getStatusCounts(fcUser.getNoEmp()));
        return ResponseEntity.ok(body);
    }

    /**
     * AI 추천 batch.
     * body: { customerIds: [3, 5, 99], force?: boolean }
     *   - force=false (기본): stale인 고객만 호출
     *   - force=true: 무조건 재호출 (새로고침 버튼·접촉이력 변경 트리거용)
     * 응답: [{ id, recommendedContact, todayAction }]
     */
    @PostMapping("/ai-recommend")
    public ResponseEntity<?> recommendAi(
            @CurrentFcUser FcUserContext fcUser,
            @RequestBody Map<String, Object> body
    ) {
        @SuppressWarnings("unchecked")
        List<Number> rawIds = (List<Number>) body.getOrDefault("customerIds", List.of());
        List<Long> ids = rawIds.stream().map(Number::longValue).toList();
        boolean force = Boolean.TRUE.equals(body.get("force"));
        List<FcCustomerAiRecommendation> result =
                aiRecommendService.recommendBatch(fcUser.getNoEmp(), ids, force);
        return ResponseEntity.ok(FcApiResponse.ok(result));
    }

    /** 즐겨찾기 토글. body 없으면 toggle, body에 {favorite:true/false}면 명시 설정. */
    @PatchMapping("/{id}/favorite")
    public ResponseEntity<?> toggleFavorite(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id,
            @RequestBody(required = false) Map<String, Boolean> body
    ) {
        Boolean explicit = body == null ? null : body.get("favorite");
        boolean now = customerService.toggleFavorite(id, fcUser.getNoEmp(), explicit);
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("favorite", now)));
    }

    /** 고객 상세. 본인 소유 아니면 404. */
    @GetMapping("/{id}")
    public ResponseEntity<?> detail(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        FcCustomerDetail detail = customerService.getDetail(id, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(detail));
    }

    /** 고객 신규 등록 (수동). */
    @PostMapping
    public ResponseEntity<?> create(
            @CurrentFcUser FcUserContext fcUser,
            @RequestBody FcCustomerWriteRequest req
    ) {
        Long id = customerService.create(fcUser.getNoEmp(), req);
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("id", id)));
    }

    /** 고객 기본정보 + 태그 + 메모 일괄 수정. */
    @PutMapping("/{id}")
    public ResponseEntity<?> update(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id,
            @RequestBody FcCustomerWriteRequest req
    ) {
        customerService.update(id, fcUser.getNoEmp(), req);
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }

    /**
     * 통신사 upsert — 보고서 출력에서 CODEF 본인인증 성공 시 통신사 정보를 고객 DB에 저장.
     * 매칭 규칙은 {@link FcCustomerService#upsertMobileCarrier} 참조.
     * 응답: 매칭/갱신 성공 여부만 반환 (실패해도 200 — fire-and-forget).
     */
    @PostMapping("/upsert-carrier")
    public ResponseEntity<?> upsertCarrier(
            @CurrentFcUser FcUserContext fcUser,
            @RequestBody FcCustomerCarrierUpsertRequest req
    ) {
        java.time.LocalDate birth = null;
        if (req.birthDate() != null && !req.birthDate().isBlank()) {
            try { birth = java.time.LocalDate.parse(req.birthDate()); } catch (Exception ignored) {}
        }
        boolean updated = customerService.upsertMobileCarrier(
                fcUser.getNoEmp(), req.name(), req.phone(), birth, req.mobileCarrier()
        );
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("updated", updated)));
    }

    /**
     * 크레딧포유 자격증명 upsert — 보험계약 인증 성공(CF-00000) 시 호출.
     * 평문 ID/비번을 받아 AES-256-GCM 으로 암호화 후 저장.
     * fire-and-forget — 매칭 실패해도 200.
     */
    @PostMapping("/upsert-credit4u")
    public ResponseEntity<?> upsertCredit4u(
            @CurrentFcUser FcUserContext fcUser,
            @RequestBody FcCustomerCredit4uUpsertRequest req
    ) {
        java.time.LocalDate birth = null;
        if (req.birthDate() != null && !req.birthDate().isBlank()) {
            try { birth = java.time.LocalDate.parse(req.birthDate()); } catch (Exception ignored) {}
        }
        boolean updated = customerService.upsertCredit4uCredentials(
                fcUser.getNoEmp(), req.name(), req.phone(), birth,
                req.credit4uId(), req.credit4uPassword(), req.credit4uAuthMethod()
        );
        return ResponseEntity.ok(FcApiResponse.ok(Map.of("updated", updated)));
    }

    /** 진행상태만 부분 변경. */
    @PatchMapping("/{id}/status")
    public ResponseEntity<?> changeStatus(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id,
            @RequestBody FcCustomerStatusRequest req
    ) {
        customerService.changeStatus(id, fcUser.getNoEmp(), req);
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }

    /** 소프트 삭제. */
    @DeleteMapping("/{id}")
    public ResponseEntity<?> delete(
            @CurrentFcUser FcUserContext fcUser,
            @PathVariable Long id
    ) {
        customerService.softDelete(id, fcUser.getNoEmp());
        return ResponseEntity.ok(FcApiResponse.ok(null));
    }

    // ─────────── 엑셀 (다운로드 / 양식 / 업로드) ───────────

    private static final DateTimeFormatter FILE_TS_FMT = DateTimeFormatter.ofPattern("yyyyMMdd_HHmm");

    /**
     * 현재 필터 결과 엑셀 다운로드.
     * 응답: xlsx 바이너리 (Content-Disposition: attachment). 래퍼 없음.
     */
    @GetMapping("/excel")
    public ResponseEntity<byte[]> downloadExcel(
            @CurrentFcUser FcUserContext fcUser,
            @RequestParam(required = false) String progressStatus,
            @RequestParam(required = false) String dbTypeCode,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String tag,
            @RequestParam(required = false) String sort
    ) {
        byte[] bytes = excelService.downloadFiltered(fcUser.getNoEmp(),
                progressStatus, dbTypeCode, keyword, tag, sort);
        return xlsxResponse("고객목록_" + FILE_TS_FMT.format(LocalDateTime.now()) + ".xlsx", bytes);
    }

    /** 빈 양식 다운로드 (헤더만). */
    @GetMapping("/excel/template")
    public ResponseEntity<byte[]> downloadTemplate(
            @SuppressWarnings("unused") @CurrentFcUser FcUserContext fcUser
    ) {
        byte[] bytes = excelService.downloadTemplate();
        return xlsxResponse("고객등록_양식.xlsx", bytes);
    }

    /** 엑셀 업로드 (일괄 등록). 실패 행 skip + 결과 리포트. */
    @PostMapping(value = "/excel", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<?> uploadExcel(
            @CurrentFcUser FcUserContext fcUser,
            @RequestPart("file") MultipartFile file
    ) {
        FcCustomerExcelUploadResult result = excelService.upload(fcUser.getNoEmp(), file);
        return ResponseEntity.ok(FcApiResponse.ok(result));
    }

    private static ResponseEntity<byte[]> xlsxResponse(String fileName, byte[] bytes) {
        String encoded = URLEncoder.encode(fileName, StandardCharsets.UTF_8).replace("+", "%20");
        return ResponseEntity.ok()
                .contentType(MediaType.parseMediaType(
                        "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"))
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename*=UTF-8''" + encoded)
                .body(bytes);
    }
}
