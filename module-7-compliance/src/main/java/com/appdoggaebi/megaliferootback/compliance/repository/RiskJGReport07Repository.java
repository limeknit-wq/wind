package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskJGReport07GDR;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RiskJGReport07Repository extends JpaRepository<RiskJGReport07GDR, RiskJGReport07GDR.Id>, JpaSpecificationExecutor<RiskJGReport07GDR> {}
