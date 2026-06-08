package com.appdoggaebi.megaliferootback.fc.service;

import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCustomerStatusRequest;
import com.appdoggaebi.megaliferootback.fc.domain.dto.FcCustomerWriteRequest;
import com.appdoggaebi.megaliferootback.fc.domain.entity.FcCustomer;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerDetail;
import com.appdoggaebi.megaliferootback.fc.domain.response.FcCustomerListItem;
import com.appdoggaebi.megaliferootback.fc.domain.response.AddressItem;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerContactQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcCustomerQdslRepository;
import com.appdoggaebi.megaliferootback.fc.repository.FcScheduleQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.Period;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.Set;

/**
 * 고객관리 서비스 (Phase 1: 고객 본체 CRUD).
 *
 * 보안 핵심: 모든 메서드에서 managerEmployeeCode(JWT noEmp)로 데이터 격리.
 * - 본인 소유 아닌 ID는 404로 은닉 (존재 자체 노출 X).
 *
 * Phase 2 예정: 접촉이력, 음성, AI 추천.
 */
@Service
@RequiredArgsConstructor
@Slf4j
public class FcCustomerService {

    private static final DateTimeFormatter DATETIME_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm");
    private static final DateTimeFormatter DATE_FMT = DateTimeFormatter.ofPattern("yyyy-MM-dd");

    private static final Set<String> ALLOWED_STATUSES = Set.of("대기", "진행", "계약", "취소");
    private static final Set<String> ALLOWED_GENDERS = Set.of("남성", "여성");

    /**
     * DB유형코드 → 표시명 매핑.
     * 사용자가 보기 편하도록 "DB" 접미 제거 (코드는 lowercase `환급금db` 그대로 유지).
     * 매칭 실패 시 폴백 코드: 기타db.
     */
    private static final Map<String, String> DB_TYPE_LABELS = Map.of(
            "환급금db", "환급금",
            "지문적성db", "지문적성",
            "메가케어db", "메가케어",
            "차금차금db", "차금차금",
            "다큐상조db", "다큐상조",
            "기타db", "기타"
    );

    private final FcCustomerQdslRepository customerRepository;
    private final FcCustomerContactQdslRepository contactRepository;
    private final FcScheduleQdslRepository scheduleRepository;
    private final AddressService addressService;
    private final com.appdoggaebi.megaliferootback.fc.common.AesEncoder aesEncoder;

    @Transactional(readOnly = true)
    public Page<FcCustomerListItem> listCustomers(String managerCode,
                                                  String progressStatus, String dbTypeCode,
                                                  String keyword, String tag, List<String> tags,
                                                  LocalDate registeredFrom, LocalDate registeredTo,
                                                  String sort,
                                                  Boolean favoriteOnly,
                                                  Pageable pageable) {
        Page<FcCustomer> page = customerRepository.search(
                managerCode, progressStatus, dbTypeCode, keyword, tag, tags,
                registeredFrom, registeredTo, sort, favoriteOnly, pageable);
        if (page.isEmpty()) {
            return page.map(c -> null);
        }

        // 페이지에 표시될 고객들의 최근 접촉일시를 배치 조회 (N+1 회피)
        List<Long> ids = page.getContent().stream().map(FcCustomer::getId).toList();
        Map<Long, LocalDateTime> recentMap = contactRepository.findLastContactedAtByCustomerIds(ids);
        // 오늘 일정 있는 고객 ID set — 그리드 "오늘 연락" 컬럼에 '일정' 뱃지 표시용
        Set<Long> withTodaySchedule = new java.util.HashSet<>(
                scheduleRepository.findCustomerIdsWithTodaySchedule(managerCode, LocalDate.now()));

        return page.map(c -> toListItem(c, recentMap, withTodaySchedule));
    }

    /** 즐겨찾기 토글. */
    @Transactional
    public boolean toggleFavorite(Long customerId, String managerCode, Boolean explicitValue) {
        FcCustomer c = requireOwned(customerId, managerCode);
        if (explicitValue == null) {
            c.toggleFavorite();
        } else {
            c.setFavorite(explicitValue);
        }
        return c.isFavorite();
    }

    /** 탭 카운트 (전체/즐겨찾기/대기/진행/계약/취소). 한 번에 모두 조회. */
    @Transactional(readOnly = true)
    public Map<String, Long> getStatusCounts(String managerCode) {
        Map<String, Long> m = new java.util.LinkedHashMap<>();
        m.put("전체", customerRepository.countByStatus(managerCode, null));
        m.put("즐겨찾기", customerRepository.countFavorites(managerCode));
        for (String s : ALLOWED_STATUSES_ORDERED) {
            m.put(s, customerRepository.countByStatus(managerCode, s));
        }
        return m;
    }

    private static final List<String> ALLOWED_STATUSES_ORDERED = List.of("대기", "진행", "계약", "취소");

    @Transactional(readOnly = true)
    public FcCustomerDetail getDetail(Long customerId, String managerCode) {
        FcCustomer c = requireOwned(customerId, managerCode);
        return toDetail(c);
    }

    @Transactional
    public Long create(String managerCode, FcCustomerWriteRequest req) {
        validateRequired(req);
        validateGender(req.gender());
        validateStatus(req.progressStatus(), true);

        List<String> tags = sanitizeTags(req.tags());
        String addressMain = trimOrNull(req.addressMain());
        String region = trimOrNull(req.region());
        // 프론트 주소검색 결과로 region 안 왔으면 addressMain에서 자동 추출
        if (region == null) region = extractRegionFromAddress(addressMain);

        FcCustomer customer = FcCustomer.createManual(
                managerCode,
                req.name().trim(),
                normalizePhone(req.phone()),
                req.birthDate(),
                req.gender(),
                trimOrNull(req.occupation()),
                trimOrNull(req.email()),
                region,
                addressMain,
                trimOrNull(req.addressDetail()),
                req.dbTypeCode().trim(),
                blankToNull(req.progressStatus()),
                req.consultAt(),
                tagAt(tags, 0), tagAt(tags, 1), tagAt(tags, 2),
                trimOrNull(req.memo()),
                blankToNull(req.calendarType()),
                clampHour(req.birthHour()),
                clampMinute(req.birthMinute())
        );
        applyGeocode(customer, addressMain, req.latitude(), req.longitude());
        customerRepository.save(customer);
        return customer.getId();
    }

    @Transactional
    public void update(Long customerId, String managerCode, FcCustomerWriteRequest req) {
        FcCustomer c = requireOwned(customerId, managerCode);
        validateRequired(req);
        validateGender(req.gender());
        validateStatus(req.progressStatus(), true);

        List<String> tags = sanitizeTags(req.tags());
        String addressMain = trimOrNull(req.addressMain());
        String region = trimOrNull(req.region());
        if (region == null) region = extractRegionFromAddress(addressMain);
        boolean addressChanged = !java.util.Objects.equals(c.getAddressMain(), addressMain);
        boolean coordsProvided = req.latitude() != null && req.longitude() != null;

        c.updateBasic(
                req.name().trim(),
                normalizePhone(req.phone()),
                req.birthDate(),
                req.gender(),
                trimOrNull(req.occupation()),
                trimOrNull(req.email()),
                region,
                addressMain,
                trimOrNull(req.addressDetail()),
                req.dbTypeCode().trim(),
                blankToNull(req.progressStatus()),
                req.consultAt(),
                tagAt(tags, 0), tagAt(tags, 1), tagAt(tags, 2),
                trimOrNull(req.memo()),
                blankToNull(req.calendarType()),
                clampHour(req.birthHour()),
                clampMinute(req.birthMinute())
        );
        // 좌표 전달됐으면 바로 적용 (프론트 주소검색 결과). 아니면 주소 변경 시에만 자체 geocode.
        if (coordsProvided) {
            applyGeocode(c, addressMain, req.latitude(), req.longitude());
        } else if (addressChanged) {
            applyGeocode(c, addressMain, null, null);
        }
    }

    @Transactional
    public void changeStatus(Long customerId, String managerCode, FcCustomerStatusRequest req) {
        if (req == null || req.progressStatus() == null) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "진행상태가 필요합니다");
        }
        validateStatus(req.progressStatus(), false);
        FcCustomer c = requireOwned(customerId, managerCode);
        c.changeStatus(req.progressStatus());
    }

    @Transactional
    public void softDelete(Long customerId, String managerCode) {
        FcCustomer c = requireOwned(customerId, managerCode);
        c.markDeleted();
    }

    /**
     * 좌표 부여.
     * 우선순위:
     *  1) 호출자가 직접 lat/lng를 전달한 경우 → 그대로 사용 (프론트 주소검색 결과 등)
     *  2) addressMain만 있고 lat/lng 없는 경우 → AddressService.geocode 자체 호출 (엑셀 업로드 등)
     *  3) 주소 비어있으면 lat/lng=null
     * 실패/None 시 entity 측에서 주소·상세주소·위도·경도 모두 null로 wipe (applyGeocode 동작).
     */
    void applyGeocode(FcCustomer customer, String addressMain, BigDecimal lat, BigDecimal lng) {
        if (lat != null && lng != null) {
            customer.applyGeocode(scale7(lat), scale7(lng));
            return;
        }
        if (addressMain == null || addressMain.isBlank()) {
            customer.applyGeocode(null, null);
            return;
        }
        try {
            AddressItem item = addressService.geocode(addressMain);
            if (item != null && item.getLat() != null && item.getLng() != null) {
                customer.applyGeocode(
                        scale7(BigDecimal.valueOf(item.getLat())),
                        scale7(BigDecimal.valueOf(item.getLng())));
            } else {
                customer.applyGeocode(null, null);
            }
        } catch (Exception e) {
            log.warn("geocode 실패 (customerId={}, address={}): {}",
                    customer.getId(), addressMain, e.getMessage());
            customer.applyGeocode(null, null);
        }
    }

    private static BigDecimal scale7(BigDecimal v) {
        return v.setScale(7, RoundingMode.HALF_UP);
    }

    /**
     * roadAddr/주소 문자열에서 시·도 + 시·군·구 자동 추출 (지역 필터·검색용).
     * 예: "서울 강남구 테헤란로 152" → "서울 강남구"
     *     "전라북도 익산시 ..."     → "전라북도 익산시"
     *     "경기 성남시 분당구 ..."  → "경기 성남시"
     * 첫 단어 + 두 번째 단어. 단어 부족 시 null.
     */
    static String extractRegionFromAddress(String address) {
        if (address == null || address.isBlank()) return null;
        String[] parts = address.trim().split("\\s+");
        if (parts.length < 2) return null;
        return parts[0] + " " + parts[1];
    }

    // ───────── 내부 ─────────

    private FcCustomer requireOwned(Long id, String managerCode) {
        return customerRepository.findOwnedById(id, managerCode)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "고객을 찾을 수 없습니다"));
    }

    private void validateRequired(FcCustomerWriteRequest req) {
        if (req == null) throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "요청 본문이 비어있습니다");
        if (req.name() == null || req.name().isBlank())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "이름을 입력해주세요");
        if (req.phone() == null || req.phone().isBlank())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "휴대전화를 입력해주세요");
        if (req.birthDate() == null)
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "생년월일을 선택해주세요");
        if (req.dbTypeCode() == null || req.dbTypeCode().isBlank())
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "DB유형을 선택해주세요");
    }

    private void validateGender(String gender) {
        if (gender == null) return;
        if (!ALLOWED_GENDERS.contains(gender)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "유효하지 않은 성별");
        }
    }

    private void validateStatus(String status, boolean allowNull) {
        if (status == null || status.isBlank()) {
            if (allowNull) return;
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "진행상태가 필요합니다");
        }
        if (!ALLOWED_STATUSES.contains(status)) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "유효하지 않은 진행상태");
        }
    }

    private static List<String> sanitizeTags(List<String> raw) {
        if (raw == null) return List.of();
        List<String> out = new ArrayList<>();
        for (String t : raw) {
            if (t == null) continue;
            String trimmed = t.trim();
            if (trimmed.isEmpty()) continue;
            if (out.contains(trimmed)) continue;
            out.add(trimmed);
            if (out.size() == 3) break;
        }
        return out;
    }

    private static String tagAt(List<String> tags, int idx) {
        return idx < tags.size() ? tags.get(idx) : null;
    }

    private static String trimOrNull(String s) {
        if (s == null) return null;
        String t = s.trim();
        return t.isEmpty() ? null : t;
    }

    private static String blankToNull(String s) {
        return (s == null || s.isBlank()) ? null : s;
    }

    /** '01012345678' / '010 1234 5678' / '010-1234-5678' 모두 '010-1234-5678' 로 정규화. */
    private static String normalizePhone(String phone) {
        if (phone == null) return null;
        String digits = phone.replaceAll("\\D", "");
        if (digits.length() == 11 && digits.startsWith("010")) {
            return digits.substring(0, 3) + "-" + digits.substring(3, 7) + "-" + digits.substring(7);
        }
        if (digits.length() == 10) {
            return digits.substring(0, 3) + "-" + digits.substring(3, 6) + "-" + digits.substring(6);
        }
        return phone.trim();
    }

    private FcCustomerListItem toListItem(FcCustomer c, Map<Long, LocalDateTime> recentContactMap,
                                          Set<Long> customersWithTodaySchedule) {
        LocalDateTime recent = recentContactMap == null ? null : recentContactMap.get(c.getId());
        return new FcCustomerListItem(
                c.getId(),
                c.getName(),
                ageOf(c.getBirthDate()),
                c.getBirthDate() == null ? null : c.getBirthDate().toString(),
                genderDisplay(c.getGender()),
                collectTags(c),
                DATETIME_FMT.format(c.getRegisteredAt()),
                c.getPhone(),
                c.getRegion(),
                joinAddress(c.getAddressMain(), c.getAddressDetail()),
                c.getDbTypeCode(),
                DB_TYPE_LABELS.getOrDefault(c.getDbTypeCode(), c.getDbTypeCode()),
                c.getProgressStatus(),
                todayContactDisplay(c, customersWithTodaySchedule),
                recent == null ? null : DATETIME_FMT.format(recent),
                isTodayRecommendationStale(c),
                c.isFavorite()
        );
    }

    private FcCustomerDetail toDetail(FcCustomer c) {
        return new FcCustomerDetail(
                c.getId(),
                c.getSourceType(),
                c.getDbStoreItemId(),
                c.getCampaignName(),
                c.getName(),
                ageOf(c.getBirthDate()),
                genderDisplay(c.getGender()),
                c.getPhone(),
                c.getBirthDate() == null ? null : DATE_FMT.format(c.getBirthDate()),
                c.getOccupation(),
                c.getEmail(),
                c.getRegion(),
                c.getAddressMain(),
                c.getAddressDetail(),
                c.getDbTypeCode(),
                DB_TYPE_LABELS.getOrDefault(c.getDbTypeCode(), c.getDbTypeCode()),
                c.getProgressStatus(),
                c.getConsultAt() == null ? null : DATETIME_FMT.format(c.getConsultAt()),
                collectTags(c),
                c.getMemo(),
                todayContactDisplay(c, null),
                c.getTodayAction(),
                isTodayRecommendationStale(c),
                c.isFavorite(),
                c.getCalendarType(),
                c.getBirthHour(),
                c.getBirthMinute(),
                c.getMobileCarrier(),
                safeDecrypt(c.getCredit4uIdEnc()),
                safeDecrypt(c.getCredit4uPasswordEnc()),
                c.getCredit4uAuthMethod(),
                DATETIME_FMT.format(c.getRegisteredAt()),
                DATETIME_FMT.format(c.getModifiedAt())
        );
    }

    /** AES 복호화 실패해도 호출자 영향 없도록 null 반환 (예: 키 변경 등 비정상 상황). */
    private String safeDecrypt(String enc) {
        if (enc == null || enc.isBlank()) return null;
        try {
            return aesEncoder.decrypt(enc);
        } catch (Exception e) {
            log.warn("[safeDecrypt] AES 복호화 실패 — null 반환: {}", e.getMessage());
            return null;
        }
    }

    private static Integer clampHour(Integer h) {
        if (h == null) return null;
        return (h >= 0 && h <= 23) ? h : null;
    }

    private static Integer clampMinute(Integer m) {
        if (m == null) return null;
        return (m >= 0 && m <= 59) ? m : null;
    }

    /**
     * Stale 판정:
     *  1) 오늘추천계산일자 != 오늘 또는 null → stale
     *  2) 캐시는 오늘이지만 fail-cache 마커(FAIL_ACTION_MSG)이고 수정일시가 FAIL_CACHE_TTL 이전 → stale (재시도 허용)
     */
    static boolean isTodayRecommendationStale(FcCustomer c) {
        LocalDate d = c.getTodayRecommendedComputedDate();
        if (d == null || !d.equals(LocalDate.now())) return true;
        if (FcCustomerAiRecommendService.FAIL_ACTION_MSG.equals(c.getTodayAction())) {
            LocalDateTime modified = c.getModifiedAt();
            return modified == null ||
                    modified.isBefore(LocalDateTime.now().minus(FcCustomerAiRecommendService.FAIL_CACHE_TTL));
        }
        return false;
    }

    private static List<String> collectTags(FcCustomer c) {
        List<String> tags = new ArrayList<>(3);
        if (c.getTag1() != null) tags.add(c.getTag1());
        if (c.getTag2() != null) tags.add(c.getTag2());
        if (c.getTag3() != null) tags.add(c.getTag3());
        return tags;
    }

    private static Integer ageOf(LocalDate birth) {
        if (birth == null) return null;
        return Period.between(birth, LocalDate.now()).getYears();
    }

    private static String genderDisplay(String g) {
        return (g == null) ? "모름" : g;
    }

    /** 주소 합본 — 기본주소 + 상세주소만. region 폴백 없음(주소 컬럼은 정확한 주소만 표시). */
    private static String joinAddress(String main, String detail) {
        if ((main == null || main.isBlank()) && (detail == null || detail.isBlank())) {
            return "";
        }
        StringBuilder sb = new StringBuilder();
        if (main != null && !main.isBlank()) sb.append(main);
        if (detail != null && !detail.isBlank()) {
            if (sb.length() > 0) sb.append(' ');
            sb.append(detail);
        }
        return sb.toString();
    }

    /**
     * "오늘 연락" 컬럼 표시값.
     * 우선순위: 오늘 일정 있음 → '일정' / AI 추천 / 없으면 '-'.
     * @param customersWithTodaySchedule 오늘 일정 있는 고객 ID set (list 호출 시만 전달; detail 등은 null)
     */
    private static String todayContactDisplay(FcCustomer c, Set<Long> customersWithTodaySchedule) {
        if (customersWithTodaySchedule != null && customersWithTodaySchedule.contains(c.getId())) {
            return "일정";
        }
        String today = c.getTodayRecommendedContact();
        if (today == null || today.isBlank()) return "-";
        return today;
    }

    private static final Set<String> ALLOWED_CARRIERS = Set.of("SKT", "KT", "LG U+", "알뜰폰");

    /**
     * 이름+휴대전화(다중 시 birthDate 추가) 로 본인 소유 고객 1건 찾기.
     * 통신사/크레딧포유 upsert 양쪽에서 공유.
     * @return 매칭 정확히 1건이면 그 FcCustomer, 그 외(0건/다중/잘못된 입력) null
     */
    private FcCustomer findExactOwnedMatch(String managerEmployeeCode,
                                            String name, String phone, LocalDate birthDate,
                                            String logTag) {
        if (managerEmployeeCode == null || managerEmployeeCode.isBlank()) return null;
        if (name == null || name.isBlank()) return null;
        if (phone == null || phone.isBlank()) return null;
        String phoneDigits = phone.replaceAll("\\D", "");
        if (phoneDigits.isEmpty()) return null;

        List<FcCustomer> matches = customerRepository.findOwnedByNameAndPhone(
                managerEmployeeCode, name.trim(), phoneDigits, null);
        if (matches.isEmpty()) {
            log.debug("[{}] no match (manager={}, name={}, phone=***)", logTag, managerEmployeeCode, name);
            return null;
        }
        if (matches.size() > 1) {
            if (birthDate == null) {
                log.info("[{}] multi-match, no birthDate to disambiguate — skip", logTag);
                return null;
            }
            matches = customerRepository.findOwnedByNameAndPhone(
                    managerEmployeeCode, name.trim(), phoneDigits, birthDate);
            if (matches.size() != 1) {
                log.info("[{}] multi-match even with birthDate ({} rows) — skip", logTag, matches.size());
                return null;
            }
        }
        return matches.get(0);
    }

    /**
     * 통신사 upsert — 보고서 출력에서 CODEF 본인인증에 사용한 통신사를 고객 DB에 저장.
     * 매칭은 {@link #findExactOwnedMatch} 규칙 사용.
     */
    @Transactional
    public boolean upsertMobileCarrier(String managerEmployeeCode,
                                       String name, String phone,
                                       LocalDate birthDate, String mobileCarrier) {
        if (mobileCarrier == null || !ALLOWED_CARRIERS.contains(mobileCarrier)) {
            log.warn("[upsertCarrier] invalid carrier ignored: {}", mobileCarrier);
            return false;
        }
        FcCustomer c = findExactOwnedMatch(managerEmployeeCode, name, phone, birthDate, "upsertCarrier");
        if (c == null) return false;
        c.updateMobileCarrier(mobileCarrier);
        customerRepository.save(c);
        log.info("[upsertCarrier] updated id={} carrier={}", c.getId(), mobileCarrier);
        return true;
    }

    private static final Set<String> ALLOWED_AUTH_METHODS = Set.of("SMS", "PASS");

    /**
     * 크레딧포유 ID/비번/인증방식 upsert — 보험계약 인증 성공 직후 저장.
     * 평문으로 받은 ID/비번은 AES 암호화한 뒤 DB 저장. 인증방식은 'SMS'/'PASS' 라벨 평문.
     */
    @Transactional
    public boolean upsertCredit4uCredentials(String managerEmployeeCode,
                                              String name, String phone,
                                              LocalDate birthDate,
                                              String credit4uId, String credit4uPassword,
                                              String credit4uAuthMethod) {
        if (credit4uId == null || credit4uId.isBlank()) return false;
        if (credit4uPassword == null || credit4uPassword.isBlank()) return false;
        FcCustomer c = findExactOwnedMatch(managerEmployeeCode, name, phone, birthDate, "upsertCredit4u");
        if (c == null) return false;
        String idEnc = aesEncoder.encrypt(credit4uId);
        String pwEnc = aesEncoder.encrypt(credit4uPassword);
        // 인증방식은 정확한 라벨만 저장 — 잘못된 값이면 null 저장 (덮어쓰기)
        String authMethod = (credit4uAuthMethod != null && ALLOWED_AUTH_METHODS.contains(credit4uAuthMethod))
                ? credit4uAuthMethod : null;
        c.updateCredit4uCredentials(idEnc, pwEnc, authMethod);
        customerRepository.save(c);
        log.info("[upsertCredit4u] updated id={} authMethod={}", c.getId(), authMethod);
        return true;
    }
}
