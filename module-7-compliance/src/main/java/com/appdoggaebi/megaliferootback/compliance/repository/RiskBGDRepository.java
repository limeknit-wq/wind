package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskBGD;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface RiskBGDRepository extends JpaRepository<RiskBGD, RiskBGD.Id> {

    List<RiskBGD> findByBaseMonth(String baseMonth);

    List<RiskBGD> findByRelatedEmployeeCode(String relatedEmployeeCode);

    List<RiskBGD> findByBaseMonthAndProgressStatus(String baseMonth, String progressStatus);
}
