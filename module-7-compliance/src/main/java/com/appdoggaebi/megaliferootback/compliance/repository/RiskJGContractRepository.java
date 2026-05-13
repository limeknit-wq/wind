package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskJGContract;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskJGContractRepository extends JpaRepository<RiskJGContract, RiskJGContract.Id>, JpaSpecificationExecutor<RiskJGContract> {

    List<RiskJGContract> findByBaseMonth(String baseMonth);

    List<RiskJGContract> findByRecruitEmployeeCode(String recruitEmployeeCode);

    List<RiskJGContract> findByBaseMonthAndRecruitEmployeeCode(String baseMonth, String recruitEmployeeCode);
}
