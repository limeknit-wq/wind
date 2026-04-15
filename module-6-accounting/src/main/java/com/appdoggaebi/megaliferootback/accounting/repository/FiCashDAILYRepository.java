package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiCashDAILY;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.List;

public interface FiCashDAILYRepository
        extends JpaRepository<FiCashDAILY, FiCashDAILY.Id>,
                JpaSpecificationExecutor<FiCashDAILY> {

    List<FiCashDAILY> findByDtEntryBetween(String startDate, String endDate);
}
