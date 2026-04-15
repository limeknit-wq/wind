package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskJGReport05SubBranchByPerformance2;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RiskJGReport05Repository extends JpaRepository<RiskJGReport05SubBranchByPerformance2, RiskJGReport05SubBranchByPerformance2.Id>, JpaSpecificationExecutor<RiskJGReport05SubBranchByPerformance2> {}
