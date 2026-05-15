package com.appdoggaebi.megaliferootback.system.controller;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.system.repository.SyBusinessDBBManagementRepository;
import com.appdoggaebi.megaliferootback.system.repository.SyClosingStoreMasterQdslRepository;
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
}
