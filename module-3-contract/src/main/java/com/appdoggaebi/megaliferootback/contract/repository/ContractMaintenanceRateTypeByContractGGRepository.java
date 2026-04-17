package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractMaintenanceRateTypeByContractGG;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ContractMaintenanceRateTypeByContractGGRepository
        extends JpaRepository<ContractMaintenanceRateTypeByContractGG, ContractMaintenanceRateTypeByContractGG.Id> {

    List<ContractMaintenanceRateTypeByContractGG> findByColUnnamed(String calculationMonth);
}
