package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskJGReport03SContractStatus2SB;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RiskJGReport03Repository extends JpaRepository<RiskJGReport03SContractStatus2SB, RiskJGReport03SContractStatus2SB.Id>, JpaSpecificationExecutor<RiskJGReport03SContractStatus2SB> {}
