package com.appdoggaebi.megaliferootback.accounting.repository;

import com.appdoggaebi.megaliferootback.accounting.domain.entity.BrDIVIEDPAYCLOSE;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface BrDIVIEDPAYCLOSERepository extends JpaRepository<BrDIVIEDPAYCLOSE, String> {

    Optional<BrDIVIEDPAYCLOSE> findByPayYymm(String payYymm);
}
