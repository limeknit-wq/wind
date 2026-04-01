package com.appdoggaebi.megaliferootback.common.service;

import com.appdoggaebi.megaliferootback.common.domain.dto.DtoCommonCode;
import com.appdoggaebi.megaliferootback.common.domain.entity.CommonCode;
import com.appdoggaebi.megaliferootback.common.domain.response.ResponseCommonCodePage;
import com.appdoggaebi.megaliferootback.common.repository.CommonCodeRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CommonCodeService {

    private final CommonCodeRepository commonCodeRepository;

    public ResponseCommonCodePage findAllResponse() {
        ResponseCommonCodePage response = new ResponseCommonCodePage();
        try {
            List<DtoCommonCode> dtos = commonCodeRepository.findAll()
                    .stream().map(DtoCommonCode::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("공용코드 전체 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    public ResponseCommonCodePage findByRepresentativeCodeResponse(String representativeCode) {
        ResponseCommonCodePage response = new ResponseCommonCodePage();
        try {
            List<DtoCommonCode> dtos = commonCodeRepository.findByRepresentativeCode(representativeCode)
                    .stream().map(DtoCommonCode::new).toList();
            response.setResult(true);
            response.setMessage("조회 성공");
            response.setContent(dtos);
            response.setTotalElements(dtos.size());
            response.setTotalPages(1);
            response.setSize(dtos.size());
            response.setCurrentPage(0);
        } catch (Exception e) {
            log.error("공용코드 대표코드 조회 실패", e);
            response.setResult(false);
            response.setMessage(e.getMessage());
        }
        return response;
    }

    public List<CommonCode> findAll() {
        return commonCodeRepository.findAll();
    }

    public List<CommonCode> findByRepresentativeCode(String representativeCode) {
        return commonCodeRepository.findByRepresentativeCode(representativeCode);
    }
}
