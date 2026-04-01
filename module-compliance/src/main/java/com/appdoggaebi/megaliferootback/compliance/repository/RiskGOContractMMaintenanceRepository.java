package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGOContractMMaintenance;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskGOContractMMaintenanceRepository extends JpaRepository<RiskGOContractMMaintenance, RiskGOContractMMaintenance.Id> {

    List<RiskGOContractMMaintenance> findByBaseMonth(String baseMonth);

    List<RiskGOContractMMaintenance> findByRelatedEmployeeCode(String relatedEmployeeCode);

    List<RiskGOContractMMaintenance> findByBaseMonthAndProgressStatus(String baseMonth, String progressStatus);

    List<RiskGOContractMMaintenance> findByBaseMonthAndRelatedEmployeeCode(String baseMonth, String relatedEmployeeCode);
}
