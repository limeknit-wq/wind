package com.appdoggaebi.megaliferootback.compliance.repository;

import com.appdoggaebi.megaliferootback.compliance.domain.entity.RiskHJJGHistory;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

@Repository
public interface RiskHJJGHistoryRepository extends JpaRepository<RiskHJJGHistory, String>, JpaSpecificationExecutor<RiskHJJGHistory> {}
