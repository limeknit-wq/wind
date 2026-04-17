package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskGSContract;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskGSContractRepository extends JpaRepository<RiskGSContract, RiskGSContract.Id>, JpaSpecificationExecutor<RiskGSContract> {

    List<RiskGSContract> findByBaseMonth(String baseMonth);

    List<RiskGSContract> findByEmployeeCode(String employeeCode);

    List<RiskGSContract> findByBaseMonthAndEmployeeCode(String baseMonth, String employeeCode);
}
