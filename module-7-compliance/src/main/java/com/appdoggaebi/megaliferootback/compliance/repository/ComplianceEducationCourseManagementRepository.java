package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.ComplianceEducationCourseManagement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ComplianceEducationCourseManagementRepository extends JpaRepository<ComplianceEducationCourseManagement, Long> {

    List<ComplianceEducationCourseManagement> findByEducationType(String educationType);

    List<ComplianceEducationCourseManagement> findByEducationCourseName(String educationCourseName);
}
