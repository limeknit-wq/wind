package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.AccountingExternalBondSeizureManagement;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface AccountingExternalBondSeizureManagementRepository
        extends JpaRepository<AccountingExternalBondSeizureManagement, AccountingExternalBondSeizureManagement.Id>,
                JpaSpecificationExecutor<AccountingExternalBondSeizureManagement> {

    List<AccountingExternalBondSeizureManagement> findByBaseMonth(String baseMonth);

    List<AccountingExternalBondSeizureManagement> findByEmployeeCode(String employeeCode);

    List<AccountingExternalBondSeizureManagement> findByBaseMonthAndEmployeeCode(String baseMonth, String employeeCode);

    List<AccountingExternalBondSeizureManagement> findBySeizureStatus(String seizureStatus);
}
