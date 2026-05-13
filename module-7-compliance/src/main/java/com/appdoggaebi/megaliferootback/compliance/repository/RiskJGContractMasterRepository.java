package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskJGContractMaster;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskJGContractMasterRepository extends JpaRepository<RiskJGContractMaster, RiskJGContractMaster.Id>, JpaSpecificationExecutor<RiskJGContractMaster> {

    List<RiskJGContractMaster> findByBaseMonth(String baseMonth);

    List<RiskJGContractMaster> findByRecruitEmployeeCode(String recruitEmployeeCode);

    List<RiskJGContractMaster> findByBaseMonthAndRecruitEmployeeCode(String baseMonth, String recruitEmployeeCode);
}
