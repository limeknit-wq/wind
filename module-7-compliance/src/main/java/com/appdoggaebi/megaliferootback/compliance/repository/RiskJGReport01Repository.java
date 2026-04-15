package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskJGReport01DRJStatus2;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RiskJGReport01Repository extends JpaRepository<RiskJGReport01DRJStatus2, RiskJGReport01DRJStatus2.Id>, JpaSpecificationExecutor<RiskJGReport01DRJStatus2> {}
