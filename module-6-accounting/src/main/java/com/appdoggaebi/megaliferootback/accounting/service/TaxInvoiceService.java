package com.appdoggaebi.megaliferootback.accounting.service;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_DeclarationTaxGSS;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationTaxGSS;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseDeclarationGSSPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseDeclarationTaxGSSPage;
import com.appdoggaebi.megaliferootback.accounting.repository.HJDeclarationTaxGSSQdslRepository;
import com.appdoggaebi.megaliferootback.hr.domain.entity.StoreMaster;
import com.appdoggaebi.megaliferootback.hr.repository.StoreMasterRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class TaxInvoiceService {

    private final HJDeclarationTaxGSSQdslRepository taxGssQdslRepository;
    private final StoreMasterRepository storeMasterRepository;

    /**
     * 전자(세금)계산서 조회 — 본사/사업단 업로드 모두 확정신고_세금계산서 테이블 사용
     * SAZ 검증: 82건, 컬럼 38개 (계산서구분, 세액 포함)
     */
    private List<HJDeclarationTaxGSS> findTaxInvoices(String confirmedMonth, String storeCode, String startDate, String endDate) {
        return taxGssQdslRepository.findByConfirmedMonthWithDateRange(confirmedMonth, storeCode, startDate, endDate);
    }

    /**
     * 사업단명 enrichment — 점포코드 → StoreMaster.storeName
     */
    private void enrichBusinessUnitName(List<Dto1_DeclarationTaxGSS> dtos) {
        Map<String, String> storeNameMap = storeMasterRepository.findAll().stream()
                .collect(Collectors.toMap(StoreMaster::getStoreCode, StoreMaster::getStoreName, (a, b) -> a));
        for (Dto1_DeclarationTaxGSS dto : dtos) {
            if (dto.getStoreCode() != null) {
                dto.setBusinessUnitName(storeNameMap.getOrDefault(dto.getStoreCode(), ""));
            }
        }
    }

    /**
     * 본사 업로드 조회 (Response) — HJDeclarationTaxGSS 기반
     */
    public ResponseDeclarationTaxGSSPage findTaxInvoiceHqResponse(String confirmedMonth, String storeCode, String startDate, String endDate) {
        ResponseDeclarationTaxGSSPage response = new ResponseDeclarationTaxGSSPage();
        try {
            List<Dto1_DeclarationTaxGSS> dtos = findTaxInvoices(confirmedMonth, storeCode, startDate, endDate)
                    .stream().map(Dto1_DeclarationTaxGSS::new).toList();
            enrichBusinessUnitName(dtos);
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("전자계산서 본사업로드 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 사업단 업로드 조회 (Response)
     */
    public ResponseDeclarationTaxGSSPage findTaxInvoiceBuResponse(String confirmedMonth, String storeCode, String startDate, String endDate) {
        return findTaxInvoiceHqResponse(confirmedMonth, storeCode, startDate, endDate);
    }

    /**
     * 종이계산서(파일첨부) 조회 (Response) — 별도 테이블 미확인, 빈 리스트
     */
    public ResponseDeclarationTaxGSSPage findTaxInvoicePaperResponse(String confirmedMonth, String storeCode, String startDate, String endDate) {
        ResponseDeclarationTaxGSSPage response = new ResponseDeclarationTaxGSSPage();
        response.setResult(true);
        response.setMessage("조회 성공");
        response.setContent(List.of());
        response.setTotalElements(0);
        return response;
    }

    // 하위호환
    public ResponseDeclarationGSSPage findDeclarationGSSResponse(String confirmedMonth, String storeCode) {
        ResponseDeclarationGSSPage response = new ResponseDeclarationGSSPage();
        response.setResult(true);
        response.setMessage("조회 성공");
        response.setContent(List.of());
        response.setTotalElements(0);
        return response;
    }

    public ResponseDeclarationTaxGSSPage findDeclarationTaxGSSResponse(String confirmedMonth, String storeCode, String category) {
        return findTaxInvoiceBuResponse(confirmedMonth, storeCode, null, null);
    }
}
