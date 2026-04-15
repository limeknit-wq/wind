package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskJGReport02CommissionStatus2;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RiskJGReport02Repository extends JpaRepository<RiskJGReport02CommissionStatus2, RiskJGReport02CommissionStatus2.Id>, JpaSpecificationExecutor<RiskJGReport02CommissionStatus2> {}
