package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskOChRate;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RiskOChRateRepository extends JpaRepository<RiskOChRate, RiskOChRate.Id>, JpaSpecificationExecutor<RiskOChRate> {}
