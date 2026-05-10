package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.UnrecoveredMaster;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface UnrecoveredMasterRepository extends JpaRepository<UnrecoveredMaster, UnrecoveredMaster.Id> {

    List<UnrecoveredMaster> findByUnrecoveredDate(String unrecoveredDate);

    List<UnrecoveredMaster> findByEmployeeCode(String employeeCode);

    List<UnrecoveredMaster> findByUnrecoveredDateAndEmployeeCode(String unrecoveredDate, String employeeCode);

    List<UnrecoveredMaster> findByHeadquartersCodeAndUnrecoveredDate(String headquartersCode, String unrecoveredDate);

    List<UnrecoveredMaster> findByEmployeeCodeAndUnrecoveredDateBetween(
            String employeeCode, String startDate, String endDate);

    List<UnrecoveredMaster> findByHeadquartersCodeAndUnrecoveredDateLessThanEqual(String headquartersCode, String unrecoveredDate);

    List<UnrecoveredMaster> findByUnrecoveredDateLessThanEqual(String unrecoveredDate);
}
