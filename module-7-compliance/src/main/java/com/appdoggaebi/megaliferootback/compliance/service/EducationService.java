package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.common.service.OrgFilterService;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskEducationCourseCompletionStatus2Master;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskEducationCourseCompletionStatus2Detail;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto1_EducationCourse;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto1_EducationCompletion;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseEducationCourse;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseEducationCoursePage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseEducationCompletionPage;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskEducationCourseCompletionStatus2MasterRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.RiskEducationCourseCompletionStatus2DetailRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.*;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class EducationService {

    private final RiskEducationCourseCompletionStatus2MasterRepository masterRepository;
    private final RiskEducationCourseCompletionStatus2DetailRepository detailRepository;
    private final OrgFilterService orgFilterService;

    private static String normalizeDate(String date) {
        return date == null ? null : date.replace("-", "");
    }

    // --- Upper Grid: Course List (교육일정 리스트) — from 리스크_교육과정이수현황_마스터 ---

    public List<RiskEducationCourseCompletionStatus2Master> searchCourses(
            String startDate, String endDate, String educationCourseName) {
        String normStart = normalizeDate(startDate);
        String normEnd = normalizeDate(endDate);
        return masterRepository.findAll().stream()
                .filter(e -> {
                    if (normStart == null || normStart.isEmpty()) return true;
                    // Filter by registerDate (교육등록일) >= startDate
                    if (e.getRegisterDate() == null) return false;
                    String regDate = e.getRegisterDate().format(DateTimeFormatter.ofPattern("yyyyMMdd"));
                    return regDate.compareTo(normStart) >= 0;
                })
                .filter(e -> {
                    if (normEnd == null || normEnd.isEmpty()) return true;
                    if (e.getRegisterDate() == null) return false;
                    String regDate = e.getRegisterDate().format(DateTimeFormatter.ofPattern("yyyyMMdd"));
                    return regDate.compareTo(normEnd) <= 0;
                })
                .filter(e -> educationCourseName == null || educationCourseName.isEmpty()
                        || (e.getEducationCourseName() != null && e.getEducationCourseName().contains(educationCourseName)))
                .collect(Collectors.toList());
    }

    public ResponseEducationCoursePage searchCoursesResponse(
            String startDate, String endDate, String educationCourseName,
            int page, int size) {
        ResponseEducationCoursePage response = new ResponseEducationCoursePage();
        try {
            List<RiskEducationCourseCompletionStatus2Master> entities =
                    searchCourses(startDate, endDate, educationCourseName);

            // Deduplicate by masterSerialNumber (PK is composite but courses are unique by masterSerialNumber)
            Map<Integer, RiskEducationCourseCompletionStatus2Master> uniqueMap = new LinkedHashMap<>();
            for (RiskEducationCourseCompletionStatus2Master e : entities) {
                uniqueMap.putIfAbsent(e.getMasterSerialNumber(), e);
            }
            List<Dto1_EducationCourse> dtoList = uniqueMap.values().stream()
                    .map(Dto1_EducationCourse::new)
                    .collect(Collectors.toList());

            int totalElements = dtoList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(dtoList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    // --- Lower Grid: Branch Completion Details (사업단/지점 정보) — from 리스크_교육과정이수현황_상세 ---

    public List<RiskEducationCourseCompletionStatus2Detail> searchCompletions(
            String storeCode, String startDate, String endDate) {
        String normStart = normalizeDate(startDate);
        String normEnd = normalizeDate(endDate);

        // First get matching master IDs (by date filter)
        List<RiskEducationCourseCompletionStatus2Master> masters = searchCourses(startDate, endDate, null);
        Map<Integer, RiskEducationCourseCompletionStatus2Master> masterMap = new LinkedHashMap<>();
        for (RiskEducationCourseCompletionStatus2Master m : masters) {
            masterMap.putIfAbsent(m.getMasterSerialNumber(), m);
        }

        if (masterMap.isEmpty()) {
            return Collections.emptyList();
        }

        // Get all details for matching masters
        List<Integer> masterIds = new ArrayList<>(masterMap.keySet());
        List<RiskEducationCourseCompletionStatus2Detail> details = detailRepository.findByMasterSerialNumberIn(masterIds);

        // Filter by storeCode (org hierarchy)
        if (storeCode != null && !storeCode.isEmpty()) {
            Set<String> descendantStoreCodes = orgFilterService.findDescendantStoreCodes(storeCode);
            if (descendantStoreCodes != null && !descendantStoreCodes.isEmpty()) {
                details = details.stream()
                        .filter(d -> descendantStoreCodes.contains(d.getStoreCode()))
                        .collect(Collectors.toList());
            }
        }

        return details;
    }

    public ResponseEducationCompletionPage searchCompletionsResponse(
            String storeCode, String startDate, String endDate,
            int page, int size) {
        ResponseEducationCompletionPage response = new ResponseEducationCompletionPage();
        try {
            List<RiskEducationCourseCompletionStatus2Detail> details =
                    searchCompletions(storeCode, startDate, endDate);

            // Build master lookup for educationCourseName
            Set<Integer> masterIds = details.stream()
                    .map(RiskEducationCourseCompletionStatus2Detail::getMasterSerialNumber)
                    .collect(Collectors.toSet());
            Map<Integer, String> courseNameMap = new HashMap<>();
            for (Integer mid : masterIds) {
                List<RiskEducationCourseCompletionStatus2Master> ms = masterRepository.findByMasterSerialNumber(mid);
                if (!ms.isEmpty()) {
                    courseNameMap.put(mid, ms.get(0).getEducationCourseName());
                }
            }

            List<Dto1_EducationCompletion> dtoList = details.stream()
                    .map(d -> {
                        Dto1_EducationCompletion dto = new Dto1_EducationCompletion(d);
                        dto.setEducationCourseName(courseNameMap.getOrDefault(d.getMasterSerialNumber(), ""));
                        return dto;
                    })
                    .collect(Collectors.toList());

            int totalElements = dtoList.size();
            int totalPages = (int) Math.ceil((double) totalElements / size);
            int fromIndex = Math.min(page * size, totalElements);
            int toIndex = Math.min(fromIndex + size, totalElements);
            response.setMessage("success");
            response.setResult(true);
            response.setContent(dtoList.subList(fromIndex, toIndex));
            response.setTotalElements(totalElements);
            response.setTotalPages(totalPages);
            response.setSize(size);
            response.setCurrentPage(page);
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }

    public ResponseEducationCourse findCourseByIdResponse(Integer masterSerialNumber) {
        ResponseEducationCourse response = new ResponseEducationCourse();
        try {
            List<RiskEducationCourseCompletionStatus2Master> entities =
                    masterRepository.findByMasterSerialNumber(masterSerialNumber);
            if (!entities.isEmpty()) {
                response.setMessage("success");
                response.setResult(true);
                response.setContent(new Dto1_EducationCourse(entities.get(0)));
            } else {
                response.setMessage("not found");
                response.setResult(false);
            }
        } catch (Exception e) {
            response.setMessage("error: " + e.getMessage());
            response.setResult(false);
        }
        return response;
    }
}
