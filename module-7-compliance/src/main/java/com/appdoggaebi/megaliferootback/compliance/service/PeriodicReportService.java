package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.compliance.repository.PeriodicReportQdslRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class PeriodicReportService {

    private final PeriodicReportQdslRepository periodicReportQdslRepository;

    public GenericPageResponse getReport(int reportNumber, String year, String quarter, int page, int size) {
        try {
            List<?> all = periodicReportQdslRepository.searchReport(reportNumber, year, quarter);
            int totalElements = all.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            return GenericPageResponse.success(
                    all.subList(fromIndex, toIndex),
                    totalElements, totalPages, size, page);
        } catch (Exception e) {
            log.error("정기보고서 {} 조회 실패", reportNumber, e);
            return GenericPageResponse.error(e.getMessage());
        }
    }
}
