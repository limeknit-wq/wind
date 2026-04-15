package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskJGReport06JChR;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RiskJGReport06Repository extends JpaRepository<RiskJGReport06JChR, RiskJGReport06JChR.Id>, JpaSpecificationExecutor<RiskJGReport06JChR> {}
