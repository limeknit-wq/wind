package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskJGReport04SContractStatus2SB;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RiskJGReport04Repository extends JpaRepository<RiskJGReport04SContractStatus2SB, RiskJGReport04SContractStatus2SB.Id>, JpaSpecificationExecutor<RiskJGReport04SContractStatus2SB> {}
