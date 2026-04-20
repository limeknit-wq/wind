package com.appdoggaebi.megaliferootback.contract.controller;

import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingEmployeeMaster;
import com.appdoggaebi.megaliferootback.system.domain.entity.SyClosingStoreMaster;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingEmployeeMasterRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingStoreMasterRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

import java.util.*;

@RestController
@RequiredArgsConstructor
@RequestMapping("/api/v1/diag")
public class DiagController {

    private final SyClosingStoreMasterRepository storeRepo;
    private final SyClosingEmployeeMasterRepository empRepo;
    private final jakarta.persistence.EntityManager em;

    @GetMapping("/check-column")
    public Map<String, Object> checkColumn(@RequestParam String table, @RequestParam String column) {
        Map<String, Object> result = new LinkedHashMap<>();
        try {
            @SuppressWarnings("unchecked")
            List<Object[]> cols = em.createNativeQuery(
                    "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_NAME = ?1 AND COLUMN_NAME = ?2")
                    .setParameter(1, table)
                    .setParameter(2, column)
                    .getResultList();
            result.put("exists", !cols.isEmpty());
            result.put("table", table);
            result.put("column", column);
        } catch (Exception e) {
            result.put("error", e.getMessage());
        }
        return result;
    }

    @GetMapping("/closing-snapshot")
    public Map<String, Object> diagnoseClosingSnapshot(
            @RequestParam String storeCode,
            @RequestParam String performanceMonth,
            @RequestParam(required = false) String checkEmployeeCodes) {

        Map<String, Object> result = new LinkedHashMap<>();

        // 1. 마감 점포 스냅샷
        List<SyClosingStoreMaster> closingStores = storeRepo.findByPerformanceMonth(performanceMonth);
        result.put("totalClosingStores", closingStores.size());

        // useYn 분포
        Map<String, Integer> useYnDist = new LinkedHashMap<>();
        for (SyClosingStoreMaster s : closingStores) {
            String yn = s.getUseYn() == null ? "null" : s.getUseYn();
            useYnDist.merge(yn, 1, Integer::sum);
        }
        result.put("storeUseYnDistribution", useYnDist);

        // 2. BFS (useYn != 'F')
        Map<String, String> storeToParent = new HashMap<>();
        for (SyClosingStoreMaster s : closingStores) {
            if (!"F".equals(s.getUseYn())) {
                storeToParent.put(s.getStoreCode(), s.getDirectStoreCode());
            }
        }
        result.put("storesAfterUseYnFilter", storeToParent.size());

        Set<String> descendants = new HashSet<>();
        Deque<String> queue = new ArrayDeque<>();
        queue.add(storeCode);
        while (!queue.isEmpty()) {
            String cur = queue.poll();
            if (!descendants.add(cur)) continue;
            for (Map.Entry<String, String> entry : storeToParent.entrySet()) {
                if (cur.equals(entry.getValue()) && !descendants.contains(entry.getKey())) {
                    queue.add(entry.getKey());
                }
            }
        }
        result.put("descendantStoreCount", descendants.size());

        // 3. 마감 사원 스냅샷
        List<SyClosingEmployeeMaster> employees =
                empRepo.findByPerformanceMonthAndDirectStoreCodeIn(performanceMonth, descendants);
        result.put("totalEmployeesInDescendants", employees.size());

        // resignedYn 분포
        Map<String, Integer> resignedDist = new LinkedHashMap<>();
        for (SyClosingEmployeeMaster e : employees) {
            String yn = e.getResignedYn() == null ? "null" : e.getResignedYn();
            resignedDist.merge(yn, 1, Integer::sum);
        }
        result.put("resignedYnDistribution", resignedDist);

        // 퇴직제외 후 사원수
        long afterFilter = employees.stream()
                .filter(e -> !"Y".equals(e.getResignedYn()) && !"T".equals(e.getResignedYn()))
                .count();
        result.put("employeesAfterResignedFilter", afterFilter);

        // 4. 특정 사원코드 체크
        if (checkEmployeeCodes != null && !checkEmployeeCodes.isEmpty()) {
            String[] codes = checkEmployeeCodes.split(",");
            List<Map<String, Object>> checkResults = new ArrayList<>();
            for (String code : codes) {
                code = code.trim();
                Map<String, Object> empInfo = new LinkedHashMap<>();
                empInfo.put("employeeCode", code);

                // 마감 사원마스터에서 해당 사원 검색
                boolean foundInSnapshot = false;
                for (SyClosingEmployeeMaster e : employees) {
                    if (code.equals(e.getEmployeeCode())) {
                        foundInSnapshot = true;
                        empInfo.put("directStoreCode", e.getDirectStoreCode());
                        empInfo.put("businessUnitCode", e.getBusinessUnitCode());
                        empInfo.put("businessUnitName", e.getBusinessUnitName());
                        empInfo.put("resignedYn", e.getResignedYn());
                        empInfo.put("employeeName", e.getEmployeeName());
                        empInfo.put("inDescendants", descendants.contains(e.getDirectStoreCode()));
                        break;
                    }
                }
                empInfo.put("foundInDescendantEmployees", foundInSnapshot);

                // 전체 마감 사원에서 검색 (BFS 범위 밖에 있는 경우)
                if (!foundInSnapshot) {
                    List<SyClosingEmployeeMaster> allForMonth = empRepo.findByPerformanceMonthAndEmployeeCodeIn(
                            performanceMonth, List.of(code));
                    if (!allForMonth.isEmpty()) {
                        SyClosingEmployeeMaster e = allForMonth.get(0);
                        empInfo.put("existsInClosingMasterButNotInBFS", true);
                        empInfo.put("actualDirectStoreCode", e.getDirectStoreCode());
                        empInfo.put("actualBusinessUnitCode", e.getBusinessUnitCode());
                        empInfo.put("actualBusinessUnitName", e.getBusinessUnitName());
                        empInfo.put("actualResignedYn", e.getResignedYn());
                        empInfo.put("storeInDescendants", descendants.contains(e.getDirectStoreCode()));
                    } else {
                        empInfo.put("existsInClosingMaster", false);
                    }
                }
                checkResults.add(empInfo);
            }
            result.put("employeeChecks", checkResults);
        }

        return result;
    }
}
