package com.appdoggaebi.megaliferootback.auto.service;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoBGGJ;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoBGGJ;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoBGGJ;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoBGGJPage;
import com.appdoggaebi.megaliferootback.auto.repository.AutoBGGJQdslRepository;
import com.appdoggaebi.megaliferootback.system.service.ClosingDataCacheService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.util.List;
import java.util.Set;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AutoCompareService {

    private final AutoBGGJQdslRepository autoBGGJRepository;
    private final ClosingDataCacheService closingDataCacheService;

    /**
     * 비교견적 목록 조회 (Response) - 날짜/조직/보험종목 필터 포함
     *
     * MegaNet SP(P_자동차_비교견적_현황조회) 로직 재현:
     * - INNER JOIN 사원마스터V ON 수금사원코드=사원코드
     * - INNER JOIN F_ORG_TopDown(점포코드) ON 직상점포코드=점포코드
     * → 조직계층 BFS + 퇴직 포함 (마감사원마스터 기준, 점포마스터와 구조 동일)
     */
    public ResponseAutoBGGJPage findCompareListResponse(
            String storeCode, String dateFrom, String dateTo,
            String vehicleNumber, String insuredName, String collectionEmployeeCode,
            String insuranceType) {

        ResponseAutoBGGJPage response = new ResponseAutoBGGJPage();
        try {
            long t0 = System.currentTimeMillis();

            // 조직 필터: 마감점포 BFS → 소속사원 (퇴직 포함, MegaNet SP와 동일)
            storeCode = closingDataCacheService.resolveStoreCode(storeCode); // 메가라이프 전용 모드 안전망
            Set<String> empCodes = StringUtils.hasText(storeCode)
                    ? closingDataCacheService.getOrgEmployeeCodes(storeCode, true)
                    : null;
            long t1 = System.currentTimeMillis();
            log.info("[비교견적] 1단계 조직필터(empCodes): {}ms, 사원수={}", t1 - t0, empCodes != null ? empCodes.size() : "null");

            List<AutoBGGJ> list = autoBGGJRepository.search(
                    vehicleNumber, insuredName, collectionEmployeeCode,
                    dateFrom, dateTo, empCodes, insuranceType);
            long t2 = System.currentTimeMillis();
            log.info("[비교견적] 2단계 DB조회: {}ms, 결과={}건", t2 - t1, list.size());

            List<DtoAutoBGGJ> dtoList = list.stream().map(entity -> {
                DtoAutoBGGJ dto = new DtoAutoBGGJ(entity);
                enrichDto(dto, entity);
                return dto;
            }).collect(Collectors.toList());
            long t3 = System.currentTimeMillis();
            log.info("[비교견적] 3단계 DTO변환+enrichment: {}ms, {}건", t3 - t2, dtoList.size());
            log.info("[비교견적] 전체 소요: {}ms", t3 - t0);

            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtoList);
            response.setTotalElements(dtoList.size());
            response.setTotalPages(1);
            response.setSize(dtoList.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("비교견적 목록 조회 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("조회 실패: " + e.getMessage());
            response.setContent(List.of());
            response.setTotalElements(0);
            response.setTotalPages(0);
            response.setSize(0);
            response.setCurrentPage(0);
        }
        return response;
    }

    /**
     * DTO enrichment: 수금사원명, 설계사원코드/명, 조직명 채우기
     */
    private void enrichDto(DtoAutoBGGJ dto, AutoBGGJ entity) {
        // 수금사원명
        String collEmpCode = entity.getCollectionEmployeeCode();
        if (StringUtils.hasText(collEmpCode)) {
            dto.setCollectionEmployeeName(closingDataCacheService.getEmployeeName(collEmpCode));
            // 조직 정보 (수금사원 기준)
            ClosingDataCacheService.OrgInfo orgInfo = closingDataCacheService.getOrgInfo(collEmpCode);
            if (orgInfo != null) {
                dto.setBusinessUnitName(orgInfo.businessUnitName());
                dto.setHeadquartersName(orgInfo.headquartersName());
                dto.setBranchName(orgInfo.subBranchName());
                dto.setCenterName(orgInfo.centerName());
                dto.setTeamName(orgInfo.teamName());
            }
        }
        // 설계사원코드 (DB: "담당" 컬럼 → colUnnamed13)
        String designCode = entity.getColUnnamed13();
        if (StringUtils.hasText(designCode)) {
            dto.setDesignEmployeeCode(designCode);
            dto.setDesignEmployeeName(closingDataCacheService.getEmployeeName(designCode));
        }
    }

    /**
     * 비교견적 등록 (Response)
     */
    @Transactional
    public ResponseAutoBGGJ registerCompareResponse(AutoBGGJ autoBGGJ) {
        ResponseAutoBGGJ response = new ResponseAutoBGGJ();
        try {
            AutoBGGJ saved = autoBGGJRepository.save(autoBGGJ);
            response.setResult(true);
            response.setMessage("등록 성공");
            response.setContent(new DtoAutoBGGJ(saved));
        } catch (Exception e) {
            log.error("비교견적 등록 실패: {}", e.getMessage(), e);
            response.setResult(false);
            response.setMessage("등록 실패: " + e.getMessage());
            response.setContent(null);
        }
        return response;
    }
}
