package com.appdoggaebi.megaliferootback.commission.repository;

import com.appdoggaebi.megaliferootback.commission.domain.entity.CommissionAccumulation;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface CommissionAccumulationRepository extends JpaRepository<CommissionAccumulation, CommissionAccumulation.Id> {

    List<CommissionAccumulation> findByEmployeeCode(String employeeCode);

    List<CommissionAccumulation> findByAccumulationDate(String accumulationDate);

    List<CommissionAccumulation> findByAccumulationDateAndEmployeeCode(String accumulationDate, String employeeCode);

    List<CommissionAccumulation> findByAccumulationDateAndAccumulationType(String accumulationDate, String accumulationType);

    List<CommissionAccumulation> findByEmployeeCodeAndAccumulationDateBetween(
            String employeeCode, String startDate, String endDate);

    List<CommissionAccumulation> findByHeadquartersCodeAndAccumulationDate(String headquartersCode, String accumulationDate);

    List<CommissionAccumulation> findByHeadquartersCodeAndAccumulationDateLessThanEqual(String headquartersCode, String accumulationDate);

    List<CommissionAccumulation> findByAccumulationDateLessThanEqual(String accumulationDate);
}
