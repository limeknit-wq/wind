package com.appdoggaebi.megaliferootback.contract.repository;

import com.appdoggaebi.megaliferootback.contract.domain.entity.ContractDOTUploadStatus2;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface ContractDOTUploadStatus2Repository
        extends JpaRepository<ContractDOTUploadStatus2, String> {

    List<ContractDOTUploadStatus2> findAllByOrderByModifyDateDesc();
}
