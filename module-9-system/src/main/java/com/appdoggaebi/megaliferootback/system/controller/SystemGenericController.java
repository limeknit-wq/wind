package com.appdoggaebi.megaliferootback.system.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyHRCODE;
import com.appdoggaebi.megaliferootback.system.repository.SyBusinessDBBManagementRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingStoreMasterQdslRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyHRCODERepository;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import java.util.*;
import java.util.stream.Collectors;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/system/generic")
@Slf4j
public class SystemGenericController {

    private final SyBusinessDBBManagementRepository buPasswordRepository;
    private final SyClosingStoreMasterQdslRepository closingStoreMasterRepository;
    private final SyHRCODERepository syHRCODERepository;
    private final ClosingDataCacheService closingDataCacheService;

    @GetMapping("/bu-password")
    public GenericPageResponse getBuPassword(
            @RequestParam(required = false) String storeCode) {
        if (storeCode != null && !storeCode.isEmpty()) {
            var list = buPasswordRepository.findByAffiliatedBusinessUnit(storeCode);
            return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
        }
        var list = buPasswordRepository.findAll();
        return GenericPageResponse.success(list, (long) list.size(), 1, list.size(), 0);
    }

    /**
     * SY_마감_점포마스터에서 최신 월도의 점포 목록을 반환.
     * 앱 시작 시 한 번 호출하여 조직 필터 트리를 구성하는 데 사용.
     */
    @GetMapping("/closing-stores/latest")
    public GenericPageResponse getLatestClosingStores() {
        String latestMonth = closingStoreMasterRepository.findLatestPerformanceMonth()
                .orElse(null);
        if (latestMonth == null) {
            return GenericPageResponse.success(Collections.emptyList(), 0L, 1, 0, 0);
        }
        var stores = closingStoreMasterRepository.search(latestMonth);
        var result = stores.stream().map(s -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("storeCode", s.getStoreCode());
            m.put("storeName", s.getStoreName());
            m.put("directStoreCode", s.getDirectStoreCode());
            m.put("useYn", s.getUseYn());
            m.put("storeLevel", s.getStore());
            m.put("businessUnitCode", s.getBusinessUnitCode());
            m.put("headquartersCode", s.getHeadquartersCode());
            m.put("subBranchCode", s.getSubBranchCode());
            m.put("teamCode", s.getTeamCode());
            m.put("performanceMonth", s.getPerformanceMonth());
            return m;
        }).collect(Collectors.toList());
        return GenericPageResponse.success(result, (long) result.size(), 1, result.size(), 0);
    }

    /**
     * 특정 월도 기준 마감 점포 목록 — 시점별 조직 드롭다운용
     * GET /api/v1/system/generic/closing-stores?performanceMonth=202201
     */
    @GetMapping("/closing-stores")
    public GenericPageResponse getClosingStoresByMonth(@RequestParam String performanceMonth) {
        var stores = closingStoreMasterRepository.search(performanceMonth);
        var result = stores.stream().map(s -> {
            Map<String, Object> m = new LinkedHashMap<>();
            m.put("storeCode", s.getStoreCode());
            m.put("storeName", s.getStoreName());
            m.put("directStoreCode", s.getDirectStoreCode());
            m.put("useYn", s.getUseYn());
            m.put("storeLevel", s.getStore());
            m.put("businessUnitCode", s.getBusinessUnitCode());
            m.put("headquartersCode", s.getHeadquartersCode());
            m.put("subBranchCode", s.getSubBranchCode());
            m.put("teamCode", s.getTeamCode());
            m.put("performanceMonth", s.getPerformanceMonth());
            return m;
        }).collect(Collectors.toList());
        return GenericPageResponse.success(result, (long) result.size(), 1, result.size(), 0);
    }

    /**
     * SY_HRCODE 코드 목록 조회
     * GET /api/v1/system/generic/hrcode?clCode=IS10
     * → [{ code: "F01", name: "FC" }, ...]
     */
    @GetMapping("/hrcode")
    public List<Map<String, String>> getHrCodes(@RequestParam String clCode) {
        List<SyHRCODE> codes = syHRCODERepository.findByClCodeIgnoreCaseAndCdCodeNot(clCode, "*");
        return codes.stream().map(c -> {
            Map<String, String> m = new LinkedHashMap<>();
            m.put("code", c.getCdCode() != null ? c.getCdCode().trim() : "");
            m.put("name", c.getNmCode() != null ? c.getNmCode().trim() : "");
            return m;
        }).collect(Collectors.toList());
    }

    /**
     * 사원 트리맵 — 캐시 기반, 점포코드별 사원 목록 전체 반환.
     * 프론트에서 한 번 로드하면 조직 클릭 시 로컬 필터링 (API 재호출 불필요).
     * GET /api/v1/system/generic/employees/tree-map
     */
    @GetMapping("/employees/tree-map")
    public Map<String, List<Map<String, String>>> getEmployeeTreeMap() {
        Map<String, SyClosingEmployeeMaster> empMap = closingDataCacheService.getEmployeeMap();
        Map<String, List<Map<String, String>>> result = new LinkedHashMap<>();

        for (SyClosingEmployeeMaster e : empMap.values()) {
            String storeCode = e.getDirectStoreCode();
            if (storeCode == null || storeCode.isBlank()) continue;

            Map<String, String> m = new LinkedHashMap<>();
            m.put("employeeCode", e.getEmployeeCode());
            m.put("employeeName", e.getEmployeeName());
            m.put("rankName", e.getPositionGradeName());
            m.put("resignedYn", e.getResignedYn());

            result.computeIfAbsent(storeCode, k -> new ArrayList<>()).add(m);
        }
        return result;
    }

    /**
     * 사원 자동완성 검색 — 캐시 기반, 최대 10건
     * GET /api/v1/system/generic/employees/suggest?term=김
     */
    @GetMapping("/employees/suggest")
    public List<Map<String, String>> suggestEmployees(@RequestParam String term,
                                                      @RequestParam(required = false) String businessUnit) {
        if (term == null || term.trim().length() < 2) return Collections.emptyList();
        String t = term.trim();
        // 사원코드는 M으로 시작하는 영숫자, 그 외(한글 등)는 이름 검색
        boolean isCode = t.charAt(0) <= 127 && Character.isLetter(t.charAt(0));
        // 사업단(회사) 필터 — 지정 시 상위 10건 자르기 전에 적용 (예: 메가라이프 전용 모드)
        String buFilter = (businessUnit != null && !businessUnit.isBlank()) ? businessUnit.trim() : null;

        Map<String, SyClosingEmployeeMaster> empMap = closingDataCacheService.getEmployeeMap();
        List<Map<String, String>> result = new ArrayList<>();
        for (SyClosingEmployeeMaster e : empMap.values()) {
            boolean match;
            if (isCode) {
                match = e.getEmployeeCode() != null && e.getEmployeeCode().toUpperCase().startsWith(t.toUpperCase());
            } else {
                match = e.getEmployeeName() != null && e.getEmployeeName().contains(t);
            }
            // 사업단 필터: 매칭된 건 중 해당 사업단 소속만 (10건 제한 이전에 적용)
            if (match && buFilter != null) {
                String bu = e.getBusinessUnitName();
                match = bu != null && bu.startsWith(buFilter);
            }
            if (match) {
                Map<String, String> m = new LinkedHashMap<>();
                m.put("employeeCode", e.getEmployeeCode());
                m.put("employeeName", e.getEmployeeName());
                StringBuilder org = new StringBuilder();
                if (e.getBusinessUnitName() != null && !e.getBusinessUnitName().isBlank()) org.append(e.getBusinessUnitName());
                if (e.getHeadquartersName() != null && !e.getHeadquartersName().isBlank()) { if (org.length() > 0) org.append(" "); org.append(e.getHeadquartersName()); }
                if (e.getSubBranchName() != null && !e.getSubBranchName().isBlank()) { if (org.length() > 0) org.append(" "); org.append(e.getSubBranchName()); }
                m.put("orgName", org.toString());
                result.add(m);
                if (result.size() >= 10) break;
            }
        }
        return result;
    }
}
