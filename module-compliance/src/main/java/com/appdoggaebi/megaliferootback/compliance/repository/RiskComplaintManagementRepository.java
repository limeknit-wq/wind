package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskComplaintManagement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskComplaintManagementRepository extends JpaRepository<RiskComplaintManagement, Integer> {

    List<RiskComplaintManagement> findByProgressStatus(String progressStatus);

    List<RiskComplaintManagement> findByComplaintCategory(String complaintCategory);

    List<RiskComplaintManagement> findByRelatedEmployeeCode(String relatedEmployeeCode);

    List<RiskComplaintManagement> findByProgressStatusAndComplaintCategory(String progressStatus, String complaintCategory);
}
