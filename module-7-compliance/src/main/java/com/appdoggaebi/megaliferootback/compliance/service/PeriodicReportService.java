package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.compliance.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Slf4j
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class PeriodicReportService {

    private final RiskJGReport01Repository report01Repository;
    private final RiskJGReport02Repository report02Repository;
    private final RiskJGReport03Repository report03Repository;
    private final RiskJGReport04Repository report04Repository;
    private final RiskJGReport05Repository report05Repository;
    private final RiskJGReport06Repository report06Repository;
    private final RiskJGReport07Repository report07Repository;

    public GenericPageResponse getReport(int reportNumber, int page, int size) {
        try {
            PageRequest pageRequest = PageRequest.of(page, size);
            Page<?> result = switch (reportNumber) {
                case 1 -> report01Repository.findAll(pageRequest);
                case 2 -> report02Repository.findAll(pageRequest);
                case 3 -> report03Repository.findAll(pageRequest);
                case 4 -> report04Repository.findAll(pageRequest);
                case 5 -> report05Repository.findAll(pageRequest);
                case 6 -> report06Repository.findAll(pageRequest);
                case 7 -> report07Repository.findAll(pageRequest);
                default -> throw new IllegalArgumentException("Invalid report number: " + reportNumber);
            };
            return GenericPageResponse.success(
                    result.getContent(),
                    result.getTotalElements(),
                    result.getTotalPages(),
                    result.getSize(),
                    result.getNumber()
            );
        } catch (Exception e) {
            log.error("정기보고서 {} 조회 실패", reportNumber, e);
            return GenericPageResponse.error(e.getMessage());
        }
    }
}
