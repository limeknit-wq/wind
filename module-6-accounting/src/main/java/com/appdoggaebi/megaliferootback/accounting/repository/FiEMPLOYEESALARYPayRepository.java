package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.FiEMPLOYEESALARYPay;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface FiEMPLOYEESALARYPayRepository
        extends JpaRepository<FiEMPLOYEESALARYPay, FiEMPLOYEESALARYPay.Id>,
                JpaSpecificationExecutor<FiEMPLOYEESALARYPay> {

    List<FiEMPLOYEESALARYPay> findByPayYymm(String payYymm);
}
