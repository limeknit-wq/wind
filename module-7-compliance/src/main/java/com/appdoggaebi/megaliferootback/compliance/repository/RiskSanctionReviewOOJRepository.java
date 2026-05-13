package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskSanctionReviewOOJ;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RiskSanctionReviewOOJRepository extends JpaRepository<RiskSanctionReviewOOJ, Integer>, JpaSpecificationExecutor<RiskSanctionReviewOOJ> {
}
