package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.ComplianceEducationCourseManagement;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.ComplianceEducationCourseCompletionJ;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto1_EducationCourse;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.Dto1_EducationCompletion;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseEducationCourse;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseEducationCoursePage;
import com.appdoggaebi.megaliferootback.compliance.domain.response.ResponseEducationCompletionPage;
import com.appdoggaebi.megaliferootback.compliance.repository.ComplianceEducationCourseManagementRepository;
import com.appdoggaebi.megaliferootback.compliance.repository.ComplianceEducationCourseCompletionJRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class EducationService {

    private final ComplianceEducationCourseManagementRepository courseManagementRepository;
    private final ComplianceEducationCourseCompletionJRepository courseCompletionRepository;

    private static String normalizeDate(String date) {
        return date == null ? null : date.replace("-", "");
    }

    // --- Course Management (교육과정관리) ---

    public List<ComplianceEducationCourseManagement> findAllCourses() {
        return courseManagementRepository.findAll();
    }

    public Optional<ComplianceEducationCourseManagement> findCourseById(Long serialNumber) {
        return courseManagementRepository.findById(serialNumber);
    }

    public List<ComplianceEducationCourseManagement> searchCourses(String educationType, String educationCourseName,
            String startDate, String endDate, String keyword) {
        String normStart = normalizeDate(startDate);
        String normEnd = normalizeDate(endDate);
        return courseManagementRepository.findAll().stream()
                .filter(e -> educationType == null || educationType.isEmpty()
                        || educationType.equals(e.getEducationType()))
                .filter(e -> educationCourseName == null || educationCourseName.isEmpty()
                        || (e.getEducationCourseName() != null && e.getEducationCourseName().contains(educationCourseName)))
                .filter(e -> normStart == null || normStart.isEmpty() || e.getEducation2() == null
                        || e.getEducation2().compareTo(normStart) >= 0)
                .filter(e -> normEnd == null || normEnd.isEmpty() || e.getEducation3() == null
                        || e.getEducation3().compareTo(normEnd) <= 0)
                .filter(e -> {
                    if (keyword == null || keyword.isEmpty()) return true;
                    String kw = keyword.toLowerCase();
                    return (e.getEducationCourseName() != null && e.getEducationCourseName().toLowerCase().contains(kw))
                            || (e.getEducation5() != null && e.getEducation5().toLowerCase().contains(kw))
                            || (e.getRemarks() != null && e.getRemarks().toLowerCase().contains(kw));
                })
                .collect(Collectors.toList());
    }

    public ResponseEducationCoursePage searchCoursesResponse(String educationType, String educationCourseName,
            String startDate, String endDate, String keyword, int page, int size) {
        ResponseEducationCoursePage response = new ResponseEducationCoursePage();
        try {
            List<ComplianceEducationCourseManagement> entities = searchCourses(educationType, educationCourseName, startDate, endDate, keyword);
            List<Dto1_EducationCourse> dtoList = entities.stream()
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

    public ResponseEducationCourse findCourseByIdResponse(Long serialNumber) {
        ResponseEducationCourse response = new ResponseEducationCourse();
        try {
            Optional<ComplianceEducationCourseManagement> entity = findCourseById(serialNumber);
            if (entity.isPresent()) {
                response.setMessage("success");
                response.setResult(true);
                response.setContent(new Dto1_EducationCourse(entity.get()));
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

    // --- Course Completion (교육과정이수현황) ---

    public List<ComplianceEducationCourseCompletionJ> findAllCompletions() {
        return courseCompletionRepository.findAll();
    }

    public List<ComplianceEducationCourseCompletionJ> searchCompletions(
            Long educationCourseSerialNumber, String employeeCode, String trainingCompletedYn, String keyword) {
        return courseCompletionRepository.findAll().stream()
                .filter(e -> educationCourseSerialNumber == null
                        || educationCourseSerialNumber.equals(e.getEducationCourseSerialNumber()))
                .filter(e -> employeeCode == null || employeeCode.isEmpty()
                        || employeeCode.equals(e.getEmployeeCode()))
                .filter(e -> trainingCompletedYn == null || trainingCompletedYn.isEmpty()
                        || trainingCompletedYn.equals(e.getTrainingCompletedYn()))
                .filter(e -> {
                    if (keyword == null || keyword.isEmpty()) return true;
                    String kw = keyword.toLowerCase();
                    return (e.getEmployeeCode() != null && e.getEmployeeCode().toLowerCase().contains(kw));
                })
                .collect(Collectors.toList());
    }

    public ResponseEducationCompletionPage searchCompletionsResponse(
            Long educationCourseSerialNumber, String employeeCode, String trainingCompletedYn,
            String keyword, int page, int size) {
        ResponseEducationCompletionPage response = new ResponseEducationCompletionPage();
        try {
            List<ComplianceEducationCourseCompletionJ> entities = searchCompletions(
                    educationCourseSerialNumber, employeeCode, trainingCompletedYn, keyword);
            List<Dto1_EducationCompletion> dtoList = entities.stream()
                    .map(Dto1_EducationCompletion::new)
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
}
