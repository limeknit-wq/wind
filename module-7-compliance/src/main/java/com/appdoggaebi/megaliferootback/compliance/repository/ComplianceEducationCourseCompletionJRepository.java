package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.ComplianceEducationCourseCompletionJ;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ComplianceEducationCourseCompletionJRepository extends JpaRepository<ComplianceEducationCourseCompletionJ, ComplianceEducationCourseCompletionJ.Id> {

    List<ComplianceEducationCourseCompletionJ> findByEducationCourseSerialNumber(Long educationCourseSerialNumber);

    List<ComplianceEducationCourseCompletionJ> findByEmployeeCode(String employeeCode);

    List<ComplianceEducationCourseCompletionJ> findByTrainingCompletedYn(String trainingCompletedYn);

    List<ComplianceEducationCourseCompletionJ> findByEducationCourseSerialNumberAndEmployeeCode(Long educationCourseSerialNumber, String employeeCode);
}
