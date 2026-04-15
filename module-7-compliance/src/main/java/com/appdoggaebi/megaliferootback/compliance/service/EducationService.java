package com.appdoggaebi.megaliferootback.compliance.service;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.ComplianceEducationCourseManagement;
import com.appdoggaebi.megaliferootback.compliance.domain.entity.ComplianceEducationCourseCompletionJ;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoEducationCourse;
import com.appdoggaebi.megaliferootback.compliance.domain.dto.DtoEducationCompletion;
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

    // --- Course Management (교육과정관리) ---

    public List<ComplianceEducationCourseManagement> findAllCourses() {
        return courseManagementRepository.findAll();
    }

    public Optional<ComplianceEducationCourseManagement> findCourseById(Long serialNumber) {
        return courseManagementRepository.findById(serialNumber);
    }

    public List<ComplianceEducationCourseManagement> searchCourses(String educationType, String educationCourseName) {
        if (educationType != null) {
            return courseManagementRepository.findByEducationType(educationType);
        }
        if (educationCourseName != null) {
            return courseManagementRepository.findByEducationCourseName(educationCourseName);
        }
        return courseManagementRepository.findAll();
    }

    public ResponseEducationCoursePage searchCoursesResponse(String educationType, String educationCourseName, int page, int size) {
        ResponseEducationCoursePage response = new ResponseEducationCoursePage();
        try {
            List<ComplianceEducationCourseManagement> entities = searchCourses(educationType, educationCourseName);
            List<DtoEducationCourse> dtoList = entities.stream()
                    .map(DtoEducationCourse::new)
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
                response.setContent(new DtoEducationCourse(entity.get()));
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
            Long educationCourseSerialNumber, String employeeCode, String trainingCompletedYn) {
        if (educationCourseSerialNumber != null && employeeCode != null) {
            return courseCompletionRepository.findByEducationCourseSerialNumberAndEmployeeCode(
                    educationCourseSerialNumber, employeeCode);
        }
        if (educationCourseSerialNumber != null) {
            return courseCompletionRepository.findByEducationCourseSerialNumber(educationCourseSerialNumber);
        }
        if (employeeCode != null) {
            return courseCompletionRepository.findByEmployeeCode(employeeCode);
        }
        if (trainingCompletedYn != null) {
            return courseCompletionRepository.findByTrainingCompletedYn(trainingCompletedYn);
        }
        return courseCompletionRepository.findAll();
    }

    public ResponseEducationCompletionPage searchCompletionsResponse(
            Long educationCourseSerialNumber, String employeeCode, String trainingCompletedYn, int page, int size) {
        ResponseEducationCompletionPage response = new ResponseEducationCompletionPage();
        try {
            List<ComplianceEducationCourseCompletionJ> entities = searchCompletions(
                    educationCourseSerialNumber, employeeCode, trainingCompletedYn);
            List<DtoEducationCompletion> dtoList = entities.stream()
                    .map(DtoEducationCompletion::new)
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
