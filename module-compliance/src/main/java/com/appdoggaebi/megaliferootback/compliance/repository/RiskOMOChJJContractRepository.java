package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskOMOChJJContract;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskOMOChJJContractRepository extends JpaRepository<RiskOMOChJJContract, RiskOMOChJJContract.Id> {

    List<RiskOMOChJJContract> findByPerformanceMonth(String performanceMonth);

    List<RiskOMOChJJContract> findByEmployeeCode(String employeeCode);

    List<RiskOMOChJJContract> findByPerformanceMonthAndCategory(String performanceMonth, String category);
}
