package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskEducationCourseCompletionStatus2Master;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskEducationCourseCompletionStatus2Detail;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto1_EducationCourse;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto1_EducationCompletion;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseEducationCourse;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseEducationCoursePage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseEducationCompletionPage;
import com.appdoggaebi.megaliferootback.compliance.repository.EducationQdslRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterQdslRepository;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterQdslRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingStoreMasterQdslRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class EducationService {

    private final EducationQdslRepository educationQdslRepository;
    private final StoreMasterQdslRepository storeMasterRepository;
    private final SyClosingStoreMasterQdslRepository syClosingStoreMasterRepository;
    private final SyClosingEmployeeMasterQdslRepository syClosingEmployeeMasterQdslRepository;

    private static String normalizeDate(String date) {
        return date == null ? null : date.replace("-", "");
    }

    // --- Upper Grid: Course List (교육일정 리스트) — from 리스크_교육과정이수현황_마스터 ---

    public List<RiskEducationCourseCompletionStatus2Master> searchCourses(
            String startDate, String endDate, String educationCourseName) {
        return educationQdslRepository.searchMasters(
                normalizeDate(startDate), normalizeDate(endDate), educationCourseName, null);
    }

    public ResponseEducationCoursePage searchCoursesResponse(
            String startDate, String endDate, String educationCourseName,
            int page, int size) {
        ResponseEducationCoursePage response = new ResponseEducationCoursePage();
        try {
            List<RiskEducationCourseCompletionStatus2Master> entities =
                    searchCourses(startDate, endDate, educationCourseName);

            // 마스터일련번호 기준 중복 제거 (교육유형/교육대상 PK 분리로 인한 중복)
            Map<Integer, RiskEducationCourseCompletionStatus2Master> uniqueMap = new LinkedHashMap<>();
            for (RiskEducationCourseCompletionStatus2Master e : entities) {
                uniqueMap.putIfAbsent(e.getMasterSerialNumber(), e);
            }

            // DTO 변환 — 완료현황은 DB에 저장된 MegaNet SP 값 사용
            List<Dto1_EducationCourse> dtoList = uniqueMap.values().stream()
                    .map(Dto1_EducationCourse::new)
                    .collect(Collectors.toList());

            int totalElements = dtoList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(dtoList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    // --- 하단 그리드: 교육과정 클릭 시 해당 과정의 지점별 이수현황 조회 ---

    public ResponseEducationCompletionPage searchCompletionsResponse(
            String storeCode, Integer educationCourseSerialNumber,
            String startDate, String endDate,
            int page, int size) {
        ResponseEducationCompletionPage response = new ResponseEducationCompletionPage();
        try {
            List<RiskEducationCourseCompletionStatus2Detail> details;
            Map<Integer, String> courseNameMap = new HashMap<>();
            Map<Integer, RiskEducationCourseCompletionStatus2Master> masterMap = new HashMap<>();

            // 1) 상세 데이터 조회: 특정 교육과정 or 날짜범위 내 전체 과정
            if (educationCourseSerialNumber != null) {
                details = educationQdslRepository.searchDetails(
                        Collections.singletonList(educationCourseSerialNumber));
                List<RiskEducationCourseCompletionStatus2Master> ms =
                        educationQdslRepository.searchMasters(null, null, null, educationCourseSerialNumber);
                if (!ms.isEmpty()) {
                    courseNameMap.put(educationCourseSerialNumber, ms.get(0).getEducationCourseName());
                    masterMap.put(educationCourseSerialNumber, ms.get(0));
                }
            } else {
                List<RiskEducationCourseCompletionStatus2Master> masters = searchCourses(startDate, endDate, null);
                for (RiskEducationCourseCompletionStatus2Master m : masters) {
                    masterMap.putIfAbsent(m.getMasterSerialNumber(), m);
                    courseNameMap.putIfAbsent(m.getMasterSerialNumber(), m.getEducationCourseName());
                }
                if (masterMap.isEmpty()) {
                    response.setMessage("success");
                    response.setResult(true);
                    response.setContent(Collections.emptyList());
                    response.setTotalElements(0);
                    response.setTotalPages(0);
                    response.setSize(size);
                    response.setCurrentPage(page);
                    return response;
                }
                List<Integer> masterIds = new ArrayList<>(masterMap.keySet());
                details = educationQdslRepository.searchDetails(masterIds);
            }

            // 2) perfMonth 도출 (조직필터 + 재적인원 양쪽에서 사용)
            String perfMonth = null;
            if (!masterMap.isEmpty()) {
                RiskEducationCourseCompletionStatus2Master anyMaster = masterMap.values().iterator().next();
                perfMonth = derivePerformanceMonth(anyMaster);
            }

            // 3) 조직 필터: 해당 perfMonth의 SY_마감_점포마스터 스냅샷 기준 BFS
            if (storeCode != null && !storeCode.isEmpty()) {
                String orgMonth = perfMonth != null ? perfMonth
                        : syClosingStoreMasterRepository.findLatestPerformanceMonth().orElse(null);
                if (orgMonth != null) {
                    Map<String, List<String>> tree = buildStoreTree(orgMonth);
                    Set<String> descendantStoreCodes = bfs(storeCode, tree);
                    details = details.stream()
                            .filter(d -> descendantStoreCodes.contains(d.getStoreCode()))
                            .collect(Collectors.toList());
                }
            }

            // 4) 지점명 enrichment: 점포코드 → 지점명/본부명/사업단명 변환
            Set<String> storeCodes = details.stream()
                    .map(RiskEducationCourseCompletionStatus2Detail::getStoreCode)
                    .filter(Objects::nonNull)
                    .collect(Collectors.toSet());
            Map<String, StoreMaster> storeMap = loadStoreHierarchy(storeCodes);

            // 5) 재적인원: 해당 perfMonth 마감 스냅샷 기준 DB GROUP BY COUNT
            Map<String, Long> headcountMap = calcHeadcountByStore(storeCodes, perfMonth);

            // 6) DTO 조립: 지점별로 재적인원, 수료인원, 이수율, 진행상태 세팅
            List<Dto1_EducationCompletion> dtoList = details.stream()
                    .map(d -> {
                        Dto1_EducationCompletion dto = new Dto1_EducationCompletion(d);
                        dto.setEducationCourseName(courseNameMap.getOrDefault(d.getMasterSerialNumber(), ""));

                        String sc = d.getStoreCode();
                        if (sc != null && storeMap.containsKey(sc)) {
                            StoreMaster store = storeMap.get(sc);
                            dto.setBranchName(store.getStoreName());
                            String parentCode = store.getDirectStoreCode();
                            if (parentCode != null && storeMap.containsKey(parentCode)) {
                                StoreMaster parent = storeMap.get(parentCode);
                                dto.setHqName(parent.getStoreName());
                                String grandParentCode = parent.getDirectStoreCode();
                                if (grandParentCode != null && storeMap.containsKey(grandParentCode)) {
                                    dto.setBuName(storeMap.get(grandParentCode).getStoreName());
                                }
                            }
                        }

                        long hc = headcountMap.getOrDefault(sc, 0L);
                        dto.setHeadcount(hc);

                        long completionCount = d.getEducation() != null ? d.getEducation() : 0L;
                        if (hc > 0) {
                            double rate = (double) completionCount / hc * 100;
                            dto.setEducationCompletionRate(String.format("%.1f", rate));
                        } else {
                            dto.setEducationCompletionRate("0.0");
                        }

                        if (completionCount > 0) {
                            dto.setProgressStatus("본사검토");
                        } else {
                            dto.setProgressStatus("교육중");
                        }

                        return dto;
                    })
                    .collect(Collectors.toList());

            // 7) 페이징
            int totalElements = dtoList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(dtoList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    public ResponseEducationCourse findCourseByIdResponse(Integer masterSerialNumber) {
        ResponseEducationCourse response = new ResponseEducationCourse();
        try {
            List<RiskEducationCourseCompletionStatus2Master> entities =
                    educationQdslRepository.searchMasters(null, null, null, masterSerialNumber);
            if (!entities.isEmpty()) {
                response.setMessage("success");
                response.setResult(true);
                response.setContent(new Dto1_EducationCourse(entities.get(0)));
            } else {
                response.setMessage("not found");
                response.setResult(false);
            }
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    // ---- Helper Methods ----

    /**
     * 마스터 등록일자에서 performanceMonth(YYYYMM) 도출.
     * MegaNet은 등록일자의 "전월" 마감 데이터를 사용한다.
     * (3월 등록 → 가장 최근 마감월도 = 2월)
     */
    private String derivePerformanceMonth(RiskEducationCourseCompletionStatus2Master master) {
        if (master.getRegisterDate() != null) {
            java.time.LocalDateTime dt = master.getRegisterDate().minusMonths(1);
            return String.format("%04d%02d", dt.getYear(), dt.getMonthValue());
        }
        // fallback: 교육시작일 - 1달
        String eduStart = master.getEducation2();
        if (eduStart != null && eduStart.length() >= 6) {
            try {
                int year = Integer.parseInt(eduStart.substring(0, 4));
                int month = Integer.parseInt(eduStart.substring(4, 6));
                month--;
                if (month < 1) { month = 12; year--; }
                return String.format("%04d%02d", year, month);
            } catch (NumberFormatException e) {
                return eduStart.substring(0, 6);
            }
        }
        return null;
    }

    /**
     * 점포코드별 재적인원 계산.
     * 해당 perfMonth의 SY_마감_점포마스터 BFS + SY_마감_사원마스터 DB GROUP BY COUNT.
     */
    private Map<String, Long> calcHeadcountByStore(Set<String> branchStoreCodes, String perfMonth) {
        Map<String, Long> result = new HashMap<>();
        if (branchStoreCodes == null || branchStoreCodes.isEmpty() || perfMonth == null) {
            return result;
        }

        // 1. 점포 트리 1회 로드 → 각 지점별 BFS (DB 조회 1번)
        Map<String, List<String>> parentToChildren = buildStoreTree(perfMonth);
        Map<String, Set<String>> branchDescendantsMap = new HashMap<>();
        Set<String> allDescendants = new HashSet<>();
        for (String branchCode : branchStoreCodes) {
            Set<String> descendants = bfs(branchCode, parentToChildren);
            branchDescendantsMap.put(branchCode, descendants);
            allDescendants.addAll(descendants);
        }

        // 2. DB GROUP BY COUNT — 엔티티 로드 없이 직상점포별 재직 사원수 집계
        Map<String, Long> empCountByDirectStore = new HashMap<>();
        List<String> descList = new ArrayList<>(allDescendants);
        for (int i = 0; i < descList.size(); i += 2000) {
            List<String> chunk = descList.subList(i, Math.min(i + 2000, descList.size()));
            empCountByDirectStore.putAll(
                    syClosingEmployeeMasterQdslRepository.countByDirectStore(perfMonth, chunk, true));
        }

        // 3. 지점별 사원수 합계
        for (Map.Entry<String, Set<String>> entry : branchDescendantsMap.entrySet()) {
            long total = 0;
            for (String desc : entry.getValue()) {
                total += empCountByDirectStore.getOrDefault(desc, 0L);
            }
            result.put(entry.getKey(), total);
        }

        return result;
    }

    /** SY_마감_점포마스터에서 해당 월도의 부모→자식 트리 구성 (1회 DB 조회) */
    private Map<String, List<String>> buildStoreTree(String perfMonth) {
        List<SyClosingStoreMaster> stores = syClosingStoreMasterRepository.search(perfMonth);
        Map<String, List<String>> parentToChildren = new HashMap<>();
        for (SyClosingStoreMaster s : stores) {
            String parent = s.getDirectStoreCode();
            if (parent != null && !parent.isEmpty()) {
                parentToChildren.computeIfAbsent(parent, k -> new ArrayList<>()).add(s.getStoreCode());
            }
        }
        return parentToChildren;
    }

    /** BFS로 하위 점포 코드 전체 탐색 (자기 자신 포함, DB 조회 없음) */
    private Set<String> bfs(String root, Map<String, List<String>> parentToChildren) {
        Set<String> visited = new LinkedHashSet<>();
        Queue<String> queue = new LinkedList<>();
        visited.add(root);
        queue.add(root);
        while (!queue.isEmpty()) {
            String current = queue.poll();
            List<String> children = parentToChildren.get(current);
            if (children != null) {
                for (String child : children) {
                    if (visited.add(child)) {
                        queue.add(child);
                    }
                }
            }
        }
        return visited;
    }

    /** StoreMaster 3레벨 로드 (지점 → 본부 → 사업단) */
    private Map<String, StoreMaster> loadStoreHierarchy(Set<String> storeCodes) {
        Map<String, StoreMaster> storeMap = new HashMap<>();
        if (storeCodes == null || storeCodes.isEmpty()) return storeMap;

        storeMasterRepository.findAllById(storeCodes).forEach(s -> storeMap.put(s.getStoreCode(), s));

        // 1레벨 상위
        Set<String> parentCodes = new HashSet<>();
        for (StoreMaster s : storeMap.values()) {
            if (s.getDirectStoreCode() != null && !s.getDirectStoreCode().isEmpty()
                    && !storeMap.containsKey(s.getDirectStoreCode())) {
                parentCodes.add(s.getDirectStoreCode());
            }
        }
        if (!parentCodes.isEmpty()) {
            storeMasterRepository.findAllById(parentCodes).forEach(s -> storeMap.put(s.getStoreCode(), s));
        }

        // 2레벨 상위
        Set<String> grandParentCodes = new HashSet<>();
        for (String pc : parentCodes) {
            StoreMaster ps = storeMap.get(pc);
            if (ps != null && ps.getDirectStoreCode() != null && !ps.getDirectStoreCode().isEmpty()
                    && !storeMap.containsKey(ps.getDirectStoreCode())) {
                grandParentCodes.add(ps.getDirectStoreCode());
            }
        }
        if (!grandParentCodes.isEmpty()) {
            storeMasterRepository.findAllById(grandParentCodes).forEach(s -> storeMap.put(s.getStoreCode(), s));
        }

        return storeMap;
    }
}
