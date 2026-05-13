package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGGSanctionRegistrationManagement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskGGSanctionRegistrationManagementRepository extends JpaRepository<RiskGGSanctionRegistrationManagement, Integer>, JpaSpecificationExecutor<RiskGGSanctionRegistrationManagement> {

    List<RiskGGSanctionRegistrationManagement> findByRelatedEmployeeCode(String relatedEmployeeCode);

    List<RiskGGSanctionRegistrationManagement> findBySanctionCategory(String sanctionCategory);

    List<RiskGGSanctionRegistrationManagement> findByReceptionDateBetween(String startDate, String endDate);
}
