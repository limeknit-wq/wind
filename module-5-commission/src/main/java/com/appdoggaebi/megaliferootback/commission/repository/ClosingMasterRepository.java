package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.ClosingMaster;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ClosingMasterRepository extends JpaRepository<ClosingMaster, ClosingMaster.Id> {

    List<ClosingMaster> findByClosingMonth(String closingMonth);

    List<ClosingMaster> findByHeadquartersCode(String headquartersCode);

    List<ClosingMaster> findByClosingMonthAndHeadquartersCode(String closingMonth, String headquartersCode);
}
