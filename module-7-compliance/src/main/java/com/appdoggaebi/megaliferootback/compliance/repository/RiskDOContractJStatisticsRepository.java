package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskDOContractJStatistics;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskDOContractJStatisticsRepository extends JpaRepository<RiskDOContractJStatistics, RiskDOContractJStatistics.Id>, JpaSpecificationExecutor<RiskDOContractJStatistics> {

    List<RiskDOContractJStatistics> findByBaseMonth(String baseMonth);

    List<RiskDOContractJStatistics> findByBaseMonthAndCollectionEmployeeCode(String baseMonth, String collectionEmployeeCode);

    List<RiskDOContractJStatistics> findByBaseMonthAndProgressStatus(String baseMonth, String progressStatus);
}
