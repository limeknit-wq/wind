package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.common.domain.response.GenericPageResponse;
import com.appdoggaebi.megaliferootback.compliance.repository.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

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

    /**
     * MegaNet 정기보고서는 기준년도(standardYear) + 기준분기(standard)로 필터링.
     * ds_input: 기준년도, 기준분기 (모든 보고서 공통)
     */
    public GenericPageResponse getReport(int reportNumber, String year, String quarter, int page, int size) {
        try {
            JpaSpecificationExecutor<?> repo = switch (reportNumber) {
                case 1 -> report01Repository;
                case 2 -> report02Repository;
                case 3 -> report03Repository;
                case 4 -> report04Repository;
                case 5 -> report05Repository;
                case 6 -> report06Repository;
                case 7 -> report07Repository;
                default -> throw new IllegalArgumentException("Invalid report number: " + reportNumber);
            };
            return executeWithSpec(repo, year, quarter, page, size);
        } catch (Exception e) {
            log.error("정기보고서 {} 조회 실패", reportNumber, e);
            return GenericPageResponse.error(e.getMessage());
        }
    }

    @SuppressWarnings({"unchecked", "rawtypes"})
    private GenericPageResponse executeWithSpec(JpaSpecificationExecutor repo,
            String year, String quarter, int page, int size) {
        Specification spec = Specification.where(null);
        if (year != null && !year.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("standardYear"), year));
        }
        if (quarter != null && !quarter.isEmpty()) {
            spec = spec.and((root, query, cb) -> cb.equal(root.get("standard"), quarter));
        }

        List<?> all = repo.findAll(spec);
        int totalElements = all.size();
        int totalPages = (int) Math.ceil((double) totalElements / size);
        int fromIndex = Math.min(page * size, totalElements);
        int toIndex = Math.min(fromIndex + size, totalElements);
        return GenericPageResponse.success(
                all.subList(fromIndex, toIndex),
                totalElements, totalPages, size, page);
    }
}
