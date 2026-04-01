package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskContractDGSGSCurrentMonth;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskContractDGSGSCurrentMonthRepository extends JpaRepository<RiskContractDGSGSCurrentMonth, RiskContractDGSGSCurrentMonth.Id> {

    List<RiskContractDGSGSCurrentMonth> findByBaseMonth(String baseMonth);

    List<RiskContractDGSGSCurrentMonth> findByRelatedEmployeeCode(String relatedEmployeeCode);

    List<RiskContractDGSGSCurrentMonth> findByBaseMonthAndRelatedEmployeeCode(String baseMonth, String relatedEmployeeCode);
}
