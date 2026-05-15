package com.appdoggaebi.megaliferootback.auto.service;

import com.appdoggaebi.megaliferootback.auto.domain.dto.DtoAutoBGGJ;
import com.appdoggaebi.megaliferootback.auto.domain.entity.AutoBGGJ;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoBGGJ;
import com.appdoggaebi.megaliferootback.auto.domain.response.ResponseAutoBGGJPage;
import com.appdoggaebi.megaliferootback.auto.repository.AutoBGGJQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class AutoCompareService {

    private final AutoBGGJQdslRepository autoBGGJRepository;

    /**
     * 비교견적 목록 조회 (필터 조건 적용)
     */
    public List<AutoBGGJ> findCompareList(String vehicleNumber, String insuredName, String collectionEmployeeCode) {
        return autoBGGJRepository.search(vehicleNumber, insuredName, collectionEmployeeCode);
    }

    /**
     * 비교견적 전체 목록 조회
     */
    public List<AutoBGGJ> findAll() {
        return autoBGGJRepository.findAll();
    }

    /**
     * 비교견적 등록
     */
    @Transactional
    public AutoBGGJ registerCompare(AutoBGGJ autoBGGJ) {
        return autoBGGJRepository.save(autoBGGJ);
    }

    /**
     * 비교견적 목록 조회 (Response)
     */
    public ResponseAutoBGGJPage findCompareListResponse(String vehicleNumber, String insuredName, String collectionEmployeeCode) {
        ResponseAutoBGGJPage response = new ResponseAutoBGGJPage();
        try {
            List<AutoBGGJ> list = findCompareList(vehicleNumber, insuredName, collectionEmployeeCode);
            List<DtoAutoBGGJ> dtoList = list.stream().map(DtoAutoBGGJ::new).collect(Collectors.toList());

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
