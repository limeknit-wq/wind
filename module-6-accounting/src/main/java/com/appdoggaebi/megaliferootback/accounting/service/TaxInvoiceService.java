package com.appdoggaebi.megaliferootback.accounting.service;

import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_DeclarationJOGSSPO;
import com.appdoggaebi.megaliferootback.accounting.domain.dto.Dto1_DeclarationTaxGSS;
import com.appdoggaebi.megaliferootback.accounting.domain.entity.HJDeclarationTaxGSS;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseDeclarationGSSPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseDeclarationPaperPage;
import com.appdoggaebi.megaliferootback.accounting.domain.response.ResponseDeclarationTaxGSSPage;
import com.appdoggaebi.megaliferootback.accounting.repository.HJDeclarationJOGSSPOQdslRepository;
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
    private final HJDeclarationJOGSSPOQdslRepository paperQdslRepository;
    private final StoreMasterRepository storeMasterRepository;

    /**
     * 전자(세금)계산서 조회 — 확정신고_세금계산서 테이블
     * 본사/사업단 구분: 점포코드=0000000000이면 본사, 아니면 사업단
     */
    private List<HJDeclarationTaxGSS> findTaxInvoices(String confirmedMonth, String storeCode,
                                                       String startDate, String endDate, String uploadType) {
        return taxGssQdslRepository.findByConfirmedMonthWithDateRange(confirmedMonth, storeCode, startDate, endDate, uploadType);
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

    private ResponseDeclarationTaxGSSPage buildTaxInvoiceResponse(String confirmedMonth, String storeCode,
                                                                    String startDate, String endDate, String uploadType) {
        ResponseDeclarationTaxGSSPage response = new ResponseDeclarationTaxGSSPage();
        try {
            List<Dto1_DeclarationTaxGSS> dtos = findTaxInvoices(confirmedMonth, storeCode, startDate, endDate, uploadType)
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
            log.error("전자계산서 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    /**
     * 본사 업로드 조회 — 점포코드=0000000000인 데이터만
     */
    public ResponseDeclarationTaxGSSPage findTaxInvoiceHqResponse(String confirmedMonth, String storeCode, String startDate, String endDate) {
        return buildTaxInvoiceResponse(confirmedMonth, storeCode, startDate, endDate, "hq");
    }

    /**
     * 사업단 업로드 조회 — 점포코드≠0000000000인 데이터만
     */
    public ResponseDeclarationTaxGSSPage findTaxInvoiceBuResponse(String confirmedMonth, String storeCode, String startDate, String endDate) {
        return buildTaxInvoiceResponse(confirmedMonth, storeCode, startDate, endDate, "bu");
    }

    /**
     * 종이계산서(파일첨부) 조회 (Response) — 확정신고_종이계산서파일 테이블
     */
    public ResponseDeclarationPaperPage findTaxInvoicePaperResponse(String confirmedMonth, String storeCode, String startDate, String endDate) {
        ResponseDeclarationPaperPage response = new ResponseDeclarationPaperPage();
        try {
            List<Dto1_DeclarationJOGSSPO> dtos = paperQdslRepository
                    .findWithFilters(confirmedMonth, storeCode)
                    .stream().map(Dto1_DeclarationJOGSSPO::new).toList();
            // enrichment: storeCode → 사업단명
            Map<String, String> storeNameMap = storeMasterRepository.findAll().stream()
                    .collect(Collectors.toMap(StoreMaster::getStoreCode, StoreMaster::getStoreName, (a, b) -> a));
            for (Dto1_DeclarationJOGSSPO dto : dtos) {
                if (dto.getStoreCode() != null) {
                    dto.setBusinessUnitName(storeNameMap.getOrDefault(dto.getStoreCode(), ""));
                }
            }
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("종이계산서 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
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
        return buildTaxInvoiceResponse(confirmedMonth, storeCode, null, null, null);
    }
}
